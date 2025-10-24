import 'dart:async';
import 'dart:convert';
import 'dart:io' show SecurityContext;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt;
import '../config/env_config.dart';
import '../config/mqtt_config.dart';
import '../models/sensor_data.dart';

enum MqttConnectionState { connected, disconnected, connecting, error }

class MqttService {
  late MqttClient _client;
  final StreamController<Map<SensorType, double>> _dataController =
      StreamController<Map<SensorType, double>>.broadcast();
  final StreamController<MqttConnectionState> _connectionController =
      StreamController<MqttConnectionState>.broadcast();

  Stream<Map<SensorType, double>> get dataStream => _dataController.stream;
  Stream<MqttConnectionState> get connectionStream =>
      _connectionController.stream;

  MqttConnectionState _connectionState = MqttConnectionState.disconnected;
  MqttConnectionState get connectionState => _connectionState;

  final List<Map<String, dynamic>> _queuedMessages = [];
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;

  Future<void> connect() async {
    try {
      _updateConnectionState(MqttConnectionState.connecting);

      // Generate unique client ID to avoid conflicts
      final uniqueClientId =
          '${EnvConfig.mqttClientId}-${DateTime.now().millisecondsSinceEpoch}';

      if (kIsWeb) {
        final uri = Uri.parse(EnvConfig.mqttBrokerUrl);
        final scheme = uri.scheme;
        final host = uri.host;
        final port = uri.hasPort ? uri.port : (scheme == 'wss' ? 443 : 80);
        final path = (uri.path.isEmpty ? '/mqtt' : uri.path);

        final wsBase = '$scheme://$host$path';
        print('=== MQTT Web Connection Debug ===');
        print('Base URL: $wsBase');
        print('Port: $port');
        print('Client ID: $uniqueClientId');
        print('Username: ${EnvConfig.mqttUsername}');

        _client = MqttBrowserClient.withPort(wsBase, uniqueClientId, port);
        // Try without websocketProtocols - some brokers don't like it
        // (_client as MqttBrowserClient).websocketProtocols = ['mqtt'];
      } else {
        // Parse broker URL for native
        final uri = Uri.parse(EnvConfig.mqttBrokerUrl);
        final host = uri.host;
        final port = uri.port;
        final scheme = uri.scheme;
        final isSecure = scheme == 'mqtts';
        _client = MqttServerClient.withPort(host, uniqueClientId, port);

        if (isSecure) {
          (_client as MqttServerClient).secure = true;
          (_client as MqttServerClient).securityContext =
              SecurityContext.defaultContext;
        }
      }

      _client.logging(on: true); // Enable logging temporarily
      _client.keepAlivePeriod = 20;
      _client.connectTimeoutPeriod = 15000; // Increase timeout to 15s
      _client.autoReconnect =
          false; // Disable auto-reconnect for initial connection
      _client.onDisconnected = _onDisconnected;

      _client.setProtocolV311();

      // Handle authentication - skip if username/password are empty (public broker)
      final hasAuth = EnvConfig.mqttUsername.isNotEmpty &&
          EnvConfig.mqttPassword.isNotEmpty;

      _client.connectionMessage = hasAuth
          ? MqttConnectMessage()
              .withClientIdentifier(uniqueClientId)
              .authenticateAs(EnvConfig.mqttUsername, EnvConfig.mqttPassword)
              .startClean()
              .keepAliveFor(20)
          : MqttConnectMessage()
              .withClientIdentifier(uniqueClientId)
              .startClean()
              .keepAliveFor(20);

      print('Attempting MQTT connection...');
      await _client.connect();

      // Fix: Use mqtt.MqttConnectionState instead of local enum
      if (_client.connectionStatus?.state ==
          mqtt.MqttConnectionState.connected) {
        print('✅ MQTT Connected successfully');
        _client.autoReconnect = true; // Re-enable auto-reconnect
        _client.onAutoReconnect = _onAutoReconnect;
        _client.onAutoReconnected = _onAutoReconnected;
        _updateConnectionState(MqttConnectionState.connected);
        _reconnectAttempts = 0;
        _subscribeToTopics();
        _processQueuedMessages();
      } else {
        print('❌ Connection failed');
        print('State: ${_client.connectionStatus?.state}');
        print('Return Code: ${_client.connectionStatus?.returnCode}');
        _updateConnectionState(MqttConnectionState.error);
        _scheduleReconnect();
      }
    } catch (e) {
      print('❌ MQTT Connection Error: $e');
      _updateConnectionState(MqttConnectionState.error);
      _scheduleReconnect();
    }
  }

  void _subscribeToTopics() {
    final topics = [
      EnvConfig.mqttTopicWaterLevel,
      EnvConfig.mqttTopicTemperature,
      EnvConfig.mqttTopicHumidity,
      EnvConfig.mqttTopicSoilMoisture,
    ];

    for (var topic in topics) {
      _client.subscribe(topic, MqttQos.atLeastOnce);
    }

    _client.updates!.listen(_onMessage);
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (var message in messages) {
      final topic = message.topic;
      final payload = MqttPublishPayload.bytesToStringAsString(
        (message.payload as MqttPublishMessage).payload.message,
      );

      try {
        final data = jsonDecode(payload);
        final value = (data['value'] as num).toDouble();

        SensorType? sensorType;
        if (topic == EnvConfig.mqttTopicWaterLevel) {
          sensorType = SensorType.waterLevel;
        } else if (topic == EnvConfig.mqttTopicTemperature) {
          sensorType = SensorType.temperature;
        } else if (topic == EnvConfig.mqttTopicHumidity) {
          sensorType = SensorType.humidity;
        } else if (topic == EnvConfig.mqttTopicSoilMoisture) {
          sensorType = SensorType.soilMoisture;
        }

        if (sensorType != null) {
          _dataController.add({sensorType: value});
        }
      } catch (e) {
        print('Error parsing MQTT message: $e');
      }
    }
  }

  void _onDisconnected() {
    print('MQTT Disconnected');
    _updateConnectionState(MqttConnectionState.disconnected);
    _scheduleReconnect();
  }

  void _onAutoReconnect() {
    print('MQTT Auto Reconnecting...');
    _updateConnectionState(MqttConnectionState.connecting);
  }

  void _onAutoReconnected() {
    print('MQTT Auto Reconnected');
    _updateConnectionState(MqttConnectionState.connected);
    _reconnectAttempts = 0;
    _processQueuedMessages();
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= MqttConfig.maxReconnectAttempts) {
      print('Max reconnect attempts reached');
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(
      Duration(seconds: MqttConfig.autoReconnectInterval),
      () {
        _reconnectAttempts++;
        print('Reconnect attempt $_reconnectAttempts');
        connect();
      },
    );
  }

  void queueMessage(String topic, Map<String, dynamic> message) {
    _queuedMessages.add({'topic': topic, 'message': message});
  }

  void _processQueuedMessages() {
    if (_queuedMessages.isEmpty) return;

    print('Processing ${_queuedMessages.length} queued messages');
    for (var item in _queuedMessages) {
      publish(item['topic'], item['message']);
    }
    _queuedMessages.clear();
  }

  void publish(String topic, Map<String, dynamic> message) {
    if (_connectionState != MqttConnectionState.connected) {
      queueMessage(topic, message);
      return;
    }

    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(message));
    _client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  void _updateConnectionState(MqttConnectionState state) {
    _connectionState = state;
    _connectionController.add(state);
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _client.disconnect();
  }

  void dispose() {
    _reconnectTimer?.cancel();
    _dataController.close();
    _connectionController.close();
    _client.disconnect();
  }
}
