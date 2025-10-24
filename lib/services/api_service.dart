import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/env_config.dart';
import '../models/sensor_reading.dart';
import '../models/sensor_data.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.backendApiUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    // Add interceptor for debugging
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('API Request: ${options.method} ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('API Response: ${response.statusCode}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print('API Error: ${error.message}');
        return handler.next(error);
      },
    ));
  }

  Future<Map<SensorType, List<SensorReading>>> fetchHistoricalData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) {
        queryParams['startDate'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toIso8601String();
      }

      final response = await _dio.get(
        '/api/data/sensors',
        queryParameters: queryParams,
      );

      // Check if response is HTML (error page)
      if (response.headers.value('content-type')?.contains('text/html') ??
          false) {
        print(
            'Error: API returned HTML instead of JSON. Backend may not be running.');
        return {};
      }

      // Check response status
      if (response.statusCode != 200) {
        print('Error: API returned status code ${response.statusCode}');
        return {};
      }

      // Validate response data
      if (response.data == null) {
        print('Error: API returned null data');
        return {};
      }

      // Check if response.data is a Map
      if (response.data is! Map) {
        print('Error: API returned non-Map data: ${response.data.runtimeType}');
        return {};
      }

      final Map<String, dynamic> data = response.data as Map<String, dynamic>;
      final Map<SensorType, List<SensorReading>> result = {};

      // Helper function to parse nested JSON string
      Map<String, dynamic>? parseValue(dynamic sensorData) {
        if (sensorData == null) return null;
        final valueStr = sensorData['value'] as String?;
        if (valueStr == null) return null;
        return jsonDecode(valueStr) as Map<String, dynamic>;
      }

      // Parse temperature data
      if (data['temperature'] != null) {
        final parsed = parseValue(data['temperature']);
        if (parsed != null) {
          result[SensorType.temperature] = [SensorReading.fromJson(parsed)];
        }
      }

      // Parse humidity data
      if (data['humidity'] != null) {
        final parsed = parseValue(data['humidity']);
        if (parsed != null) {
          result[SensorType.humidity] = [SensorReading.fromJson(parsed)];
        }
      }

      // Parse soil moisture data
      if (data['soil_moisture'] != null) {
        final parsed = parseValue(data['soil_moisture']);
        if (parsed != null) {
          result[SensorType.soilMoisture] = [SensorReading.fromJson(parsed)];
        }
      }

      // Parse water level data
      if (data['water_level'] != null) {
        final parsed = parseValue(data['water_level']);
        if (parsed != null) {
          result[SensorType.waterLevel] = [SensorReading.fromJson(parsed)];
        }
      }

      return result;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        print('Error: Connection timeout. Is the backend server running?');
      } else if (e.type == DioExceptionType.connectionError) {
        print('Error: Cannot connect to backend at ${EnvConfig.backendApiUrl}');
      } else {
        print('Error fetching historical data: ${e.message}');
      }
      return {};
    } catch (e) {
      print('Error fetching historical data: $e');
      return {};
    }
  }

  Future<List<SensorReading>> fetchSensorData(
    SensorType sensorType, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final allData = await fetchHistoricalData(
        startDate: startDate,
        endDate: endDate,
      );
      return allData[sensorType] ?? [];
    } catch (e) {
      print('Error fetching sensor data: $e');
      return [];
    }
  }
}
