import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor_data.dart';
import '../models/alert_threshold.dart';
import '../providers/threshold_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppConstants.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Alert Thresholds',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Configure alert thresholds for each sensor',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            _ThresholdCard(sensorType: SensorType.waterLevel),
            const SizedBox(height: 16),
            _ThresholdCard(sensorType: SensorType.temperature),
            const SizedBox(height: 16),
            _ThresholdCard(sensorType: SensorType.humidity),
            const SizedBox(height: 16),
            _ThresholdCard(sensorType: SensorType.soilMoisture),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  _showResetDialog(context);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Reset to Defaults'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppConstants.surfaceColor,
          title: const Text(
            'Reset Thresholds',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to reset all thresholds to default values?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<ThresholdProvider>().resetToDefaults();
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Thresholds reset to defaults'),
                    backgroundColor: AppConstants.successColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.errorColor,
              ),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
}

class _ThresholdCard extends StatefulWidget {
  final SensorType sensorType;

  const _ThresholdCard({required this.sensorType});

  @override
  State<_ThresholdCard> createState() => _ThresholdCardState();
}

class _ThresholdCardState extends State<_ThresholdCard> {
  late TextEditingController _minController;
  late TextEditingController _maxController;

  @override
  void initState() {
    super.initState();
    _minController = TextEditingController();
    _maxController = TextEditingController();
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  Color _getColor() {
    switch (widget.sensorType) {
      case SensorType.waterLevel:
        return AppConstants.waterLevelColor;
      case SensorType.temperature:
        return AppConstants.temperatureColor;
      case SensorType.humidity:
        return AppConstants.humidityColor;
      case SensorType.soilMoisture:
        return AppConstants.soilMoistureColor;
    }
  }

  String _getLabel() {
    switch (widget.sensorType) {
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

  String _getUnit() {
    switch (widget.sensorType) {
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

  IconData _getIcon() {
    switch (widget.sensorType) {
      case SensorType.waterLevel:
        return Icons.water;
      case SensorType.temperature:
        return Icons.thermostat;
      case SensorType.humidity:
        return Icons.water_drop;
      case SensorType.soilMoisture:
        return Icons.grass;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThresholdProvider>(
      builder: (context, provider, child) {
        final threshold = provider.getThreshold(widget.sensorType);
        if (threshold == null) return const SizedBox();

        _minController.text = threshold.minValue?.toString() ?? '';
        _maxController.text = threshold.maxValue?.toString() ?? '';

        return Container(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _getColor().withOpacity(0.2),
                _getColor().withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            border: Border.all(color: _getColor().withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _getColor().withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_getIcon(), color: _getColor(), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _getLabel(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: threshold.enabled,
                    onChanged: (value) {
                      provider.updateThreshold(
                        threshold.copyWith(enabled: value),
                      );
                    },
                    activeColor: _getColor(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Minimum ${_getUnit()}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _minController,
                          enabled: threshold.enabled,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppConstants.backgroundColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          onChanged: (value) {
                            final doubleValue = double.tryParse(value);
                            if (doubleValue != null) {
                              provider.updateThreshold(
                                threshold.copyWith(minValue: doubleValue),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Maximum ${_getUnit()}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _maxController,
                          enabled: threshold.enabled,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppConstants.backgroundColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          onChanged: (value) {
                            final doubleValue = double.tryParse(value);
                            if (doubleValue != null) {
                              provider.updateThreshold(
                                threshold.copyWith(maxValue: doubleValue),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
