import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';
import '../models/sensor_reading.dart';
import '../services/mqtt_service.dart';
import '../services/api_service.dart';

class SensorDataProvider with ChangeNotifier {
  final MqttService _mqttService;
  final ApiService _apiService = ApiService();

  Map<SensorType, SensorData> _sensorData = {};
  bool _isLoadingHistorical = false;
  String? _error;

  Map<SensorType, SensorData> get sensorData => _sensorData;
  bool get isLoadingHistorical => _isLoadingHistorical;
  String? get error => _error;

  StreamSubscription? _mqttSubscription;

  SensorDataProvider(this._mqttService) {
    _initializeSensorData();
    _subscribeMqtt();
  }

  void _initializeSensorData() {
    for (var type in SensorType.values) {
      _sensorData[type] = SensorData(type: type, lastUpdated: DateTime.now());
    }
  }

  void _subscribeMqtt() {
    _mqttSubscription = _mqttService.dataStream.listen((data) {
      data.forEach((sensorType, value) {
        final currentData = _sensorData[sensorType];
        if (currentData != null) {
          _sensorData[sensorType] = currentData.copyWith(
            currentValue: value,
            lastUpdated: DateTime.now(),
          );
        }
      });
      notifyListeners();
    });
  }

  Future<void> loadHistoricalData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _isLoadingHistorical = true;
    _error = null;
    notifyListeners();

    try {
      final historicalData = await _apiService.fetchHistoricalData(
        startDate: startDate,
        endDate: endDate,
      );

      historicalData.forEach((sensorType, readings) {
        final currentData = _sensorData[sensorType];
        if (currentData != null) {
          _sensorData[sensorType] = currentData.copyWith(
            historicalData: readings,
          );
        }
      });

      _error = null;
    } catch (e) {
      _error = 'Failed to load historical data: $e';
      print(_error);
    } finally {
      _isLoadingHistorical = false;
      notifyListeners();
    }
  }

  Future<void> loadSensorHistoricalData(
    SensorType sensorType, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      print(
          'Loading historical data for $sensorType from ${startDate?.toString() ?? "start"} to ${endDate?.toString() ?? "now"}');

      final readings = await _apiService.fetchSensorData(
        sensorType,
        startDate: startDate,
        endDate: endDate,
      );

      print('Received ${readings.length} readings for $sensorType');

      final currentData = _sensorData[sensorType];
      if (currentData != null) {
        _sensorData[sensorType] = currentData.copyWith(
          historicalData: readings,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error loading sensor historical data for $sensorType: $e');
      // Don't throw - just log the error and continue with empty data
    }
  }

  SensorData? getSensorData(SensorType type) {
    return _sensorData[type];
  }

  double? getCurrentValue(SensorType type) {
    return _sensorData[type]?.currentValue;
  }

  List<SensorReading> getHistoricalData(SensorType type) {
    return _sensorData[type]?.historicalData ?? [];
  }

  @override
  void dispose() {
    _mqttSubscription?.cancel();
    super.dispose();
  }
}
