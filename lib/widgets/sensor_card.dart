import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor_data.dart';
import '../providers/sensor_data_provider.dart';
import '../providers/threshold_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class SensorCard extends StatelessWidget {
  final SensorType sensorType;
  final VoidCallback onTap;

  const SensorCard({Key? key, required this.sensorType, required this.onTap})
    : super(key: key);

  Color _getColor() {
    switch (sensorType) {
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

  IconData _getIcon() {
    switch (sensorType) {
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
    return Consumer2<SensorDataProvider, ThresholdProvider>(
      builder: (context, sensorProvider, thresholdProvider, child) {
        final sensorData = sensorProvider.getSensorData(sensorType);
        final value = sensorData?.currentValue;
        final isWarning =
            value != null &&
            thresholdProvider.isInWarningZone(sensorType, value);

        final color = _getColor();

        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: AppConstants.cardWidth,
            height: AppConstants.cardHeight,
            margin: const EdgeInsets.only(right: AppConstants.paddingMedium),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              border: Border.all(
                color:
                    isWarning
                        ? AppConstants.errorColor
                        : color.withOpacity(0.3),
                width: isWarning ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMedium,
                          ),
                        ),
                        child: Icon(_getIcon(), color: color, size: 28),
                      ),
                      if (isWarning)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppConstants.errorColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.warning,
                            color: AppConstants.errorColor,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    sensorData?.label ?? '',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (value != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          value.toStringAsFixed(1),
                          style: TextStyle(
                            color:
                                isWarning
                                    ? AppConstants.errorColor
                                    : Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            sensorData?.unit ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      '-- ${sensorData?.unit ?? ''}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  const SizedBox(height: 4),
                  if (sensorData != null)
                    Text(
                      Helpers.getRelativeTime(sensorData.lastUpdated),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
