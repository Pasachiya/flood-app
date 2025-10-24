import 'package:flutter/foundation.dart';
import '../services/mqtt_service.dart';

class MqttProvider with ChangeNotifier {
  final MqttService _mqttService = MqttService();
  MqttConnectionState _connectionState = MqttConnectionState.disconnected;

  MqttService get mqttService => _mqttService;
  MqttConnectionState get connectionState => _connectionState;

  bool get isConnected => _connectionState == MqttConnectionState.connected;
  bool get isConnecting => _connectionState == MqttConnectionState.connecting;
  bool get isDisconnected =>
      _connectionState == MqttConnectionState.disconnected;
  bool get hasError => _connectionState == MqttConnectionState.error;

  MqttProvider() {
    _mqttService.connectionStream.listen((state) {
      _connectionState = state;
      notifyListeners();
    });
  }

  Future<void> connect() async {
    await _mqttService.connect();
  }

  void disconnect() {
    _mqttService.disconnect();
  }

  String get connectionStatusText {
    switch (_connectionState) {
      case MqttConnectionState.connected:
        return 'Connected';
      case MqttConnectionState.connecting:
        return 'Connecting...';
      case MqttConnectionState.disconnected:
        return 'Disconnected';
      case MqttConnectionState.error:
        return 'Connection Error';
    }
  }

  @override
  void dispose() {
    _mqttService.dispose();
    super.dispose();
  }
}
