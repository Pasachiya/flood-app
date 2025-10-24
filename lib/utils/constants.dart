import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color backgroundColor = Color(0xFF121212);
  static const Color surfaceColor = Color(0xFF1E1E1E);
  static const Color errorColor = Color(0xFFCF6679);
  static const Color warningColor = Color(0xFFFFB74D);
  static const Color successColor = Color(0xFF81C784);

  // Sensor Colors
  static const Color waterLevelColor = Color(0xFF2196F3);
  static const Color temperatureColor = Color(0xFFFF5722);
  static const Color humidityColor = Color(0xFF4CAF50);
  static const Color soilMoistureColor = Color(0xFF795548);

  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  // Card Size
  static const double cardHeight = 180.0;
  static const double cardWidth = 160.0;

  // Storage Keys
  static const String thresholdsKey = 'alert_thresholds';
  static const String queuedMessagesKey = 'queued_messages';
}
