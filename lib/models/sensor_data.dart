import 'sensor_reading.dart';

enum SensorType { waterLevel, temperature, humidity, soilMoisture }

class SensorData {
  final SensorType type;
  final double? currentValue;
  final List<SensorReading> historicalData;
  final DateTime lastUpdated;

  SensorData({
    required this.type,
    this.currentValue,
    this.historicalData = const [],
    required this.lastUpdated,
  });

  SensorData copyWith({
    SensorType? type,
    double? currentValue,
    List<SensorReading>? historicalData,
    DateTime? lastUpdated,
  }) {
    return SensorData(
      type: type ?? this.type,
      currentValue: currentValue ?? this.currentValue,
      historicalData: historicalData ?? this.historicalData,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  String get unit {
    switch (type) {
      case SensorType.waterLevel:
        return 'cm';
      case SensorType.temperature:
        return '°C';
      case SensorType.humidity:
        return '%';
      case SensorType.soilMoisture:
        return '%';
    }
  }

  String get label {
    switch (type) {
      case SensorType.waterLevel:
        return 'Water Level';
      case SensorType.temperature:
        return 'Temperature';
      case SensorType.humidity:
        return 'Humidity';
      case SensorType.soilMoisture:
        return 'Soil Moisture';
    }
  }
}
