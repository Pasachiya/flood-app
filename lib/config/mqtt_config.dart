class MqttConfig {
  static const int keepAlivePeriod = 60;
  static const int reconnectDelay = 5; // seconds
  static const int maxReconnectAttempts = 10;
  static const int autoReconnectInterval = 5; // seconds
  static const int dataUpdateInterval = 3; // seconds
}
