class SensorReading {
  final DateTime timestamp;
  final double value;

  SensorReading({required this.timestamp, required this.value});

  factory SensorReading.fromJson(Map<String, dynamic> json) {
    return SensorReading(
      timestamp:
          json['timestamp'] is String
              ? DateTime.parse(json['timestamp'])
              : DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'timestamp': timestamp.toIso8601String(), 'value': value};
  }
}
