import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  // MQTT Configuration
  static String get mqttBrokerUrl => dotenv.env['MQTT_BROKER_URL'] ?? '';
  static String get mqttClientId => dotenv.env['MQTT_CLIENT_ID'] ?? '';
  static String get mqttUsername => dotenv.env['MQTT_USERNAME'] ?? '';
  static String get mqttPassword => dotenv.env['MQTT_PASSWORD'] ?? '';

  // MQTT Topics
  static String get mqttTopicTemperature =>
      dotenv.env['MQTT_TOPIC_TEMPERATURE'] ?? '';
  static String get mqttTopicHumidity =>
      dotenv.env['MQTT_TOPIC_HUMIDITY'] ?? '';
  static String get mqttTopicSoilMoisture =>
      dotenv.env['MQTT_TOPIC_SOIL_MOISTURE'] ?? '';
  static String get mqttTopicWaterLevel =>
      dotenv.env['MQTT_TOPIC_WATER_LEVEL'] ?? '';

  // Backend API
  static String get backendApiUrl => dotenv.env['BACKEND_API_URL'] ?? '';

  static Future<void> load() async {
    await dotenv.load(fileName: "assets/.env");
  }
}
