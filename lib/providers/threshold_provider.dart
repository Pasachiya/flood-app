import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert_threshold.dart';
import '../models/sensor_data.dart';
import '../utils/constants.dart';

class ThresholdProvider with ChangeNotifier {
  Map<SensorType, AlertThreshold> _thresholds = {};
  bool _isLoaded = false;

  Map<SensorType, AlertThreshold> get thresholds => _thresholds;
  bool get isLoaded => _isLoaded;

  ThresholdProvider() {
    _loadThresholds();
  }

  Future<void> _loadThresholds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(AppConstants.thresholdsKey);

      if (savedData != null) {
        final decoded = jsonDecode(savedData) as Map<String, dynamic>;
        _thresholds = decoded.map(
          (key, value) => MapEntry(
            SensorType.values.firstWhere((e) => e.toString() == key),
            AlertThreshold.fromJson(value),
          ),
        );
      } else {
        _thresholds = AlertThreshold.getDefaults();
      }
    } catch (e) {
      print('Error loading thresholds: $e');
      _thresholds = AlertThreshold.getDefaults();
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveThresholds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _thresholds
            .map((key, value) => MapEntry(key.toString(), value.toJson())),
      );
      await prefs.setString(AppConstants.thresholdsKey, encoded);
    } catch (e) {
      print('Error saving thresholds: $e');
    }
  }

  Future<void> updateThreshold(AlertThreshold threshold) async {
    _thresholds[threshold.sensorType] = threshold;
    await _saveThresholds();
    notifyListeners();
  }

  AlertThreshold? getThreshold(SensorType sensorType) {
    return _thresholds[sensorType];
  }

  bool isInWarningZone(SensorType sensorType, double value) {
    final threshold = _thresholds[sensorType];
    return threshold?.isInWarningZone(value) ?? false;
  }

  Future<void> resetToDefaults() async {
    _thresholds = AlertThreshold.getDefaults();
    await _saveThresholds();
    notifyListeners();
  }
}
