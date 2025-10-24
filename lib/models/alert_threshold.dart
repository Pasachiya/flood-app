// Alert threshold model
import 'sensor_data.dart';

class AlertThreshold {
  final SensorType sensorType;
  final double? minValue;
  final double? maxValue;
  final bool enabled;

  AlertThreshold({
    required this.sensorType,
    this.minValue,
    this.maxValue,
    this.enabled = true,
  });

  bool isInWarningZone(double value) {
    if (!enabled) return false;

    if (minValue != null && value < minValue!) return true;
    if (maxValue != null && value > maxValue!) return true;

    return false;
  }

  AlertThreshold copyWith({
    SensorType? sensorType,
    double? minValue,
    double? maxValue,
    bool? enabled,
  }) {
    return AlertThreshold(
      sensorType: sensorType ?? this.sensorType,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sensorType': sensorType.toString(),
      'minValue': minValue,
      'maxValue': maxValue,
      'enabled': enabled,
    };
  }

  factory AlertThreshold.fromJson(Map<String, dynamic> json) {
    return AlertThreshold(
      sensorType: SensorType.values.firstWhere(
        (e) => e.toString() == json['sensorType'],
      ),
      minValue: json['minValue']?.toDouble(),
      maxValue: json['maxValue']?.toDouble(),
      enabled: json['enabled'] ?? true,
    );
  }

  // Default thresholds
  static Map<SensorType, AlertThreshold> getDefaults() {
    return {
      SensorType.waterLevel: AlertThreshold(
        sensorType: SensorType.waterLevel,
        minValue: 0,
        maxValue: 500,
      ),
      SensorType.temperature: AlertThreshold(
        sensorType: SensorType.temperature,
        minValue: 10,
        maxValue: 50,
      ),
      SensorType.humidity: AlertThreshold(
        sensorType: SensorType.humidity,
        minValue: 0,
        maxValue: 100,
      ),
      SensorType.soilMoisture: AlertThreshold(
        sensorType: SensorType.soilMoisture,
        minValue: 0,
        maxValue: 100,
      ),
    };
  }
}
