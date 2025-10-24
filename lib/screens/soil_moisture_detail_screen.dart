import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor_data.dart';
import '../providers/sensor_data_provider.dart';
import '../providers/threshold_provider.dart';
import '../widgets/date_filter_widget.dart';
import '../widgets/chart_widget.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class SoilMoistureDetailScreen extends StatefulWidget {
  const SoilMoistureDetailScreen({Key? key}) : super(key: key);

  @override
  State<SoilMoistureDetailScreen> createState() =>
      _SoilMoistureDetailScreenState();
}

class _SoilMoistureDetailScreenState extends State<SoilMoistureDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final provider = context.read<SensorDataProvider>();
    final startDate = Helpers.getStartOfDay(DateTime.now());
    final endDate = DateTime.now();
    provider.loadSensorHistoricalData(
      SensorType.soilMoisture,
      startDate: startDate,
      endDate: endDate,
    );
  }

  void _onFilterChanged(DateTime startDate, DateTime endDate) {
    context.read<SensorDataProvider>().loadSensorHistoricalData(
      SensorType.soilMoisture,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Soil Moisture'),
        backgroundColor: AppConstants.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCurrentValueCard(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historical Data',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                DateFilterWidget(onFilterChanged: _onFilterChanged),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<SensorDataProvider>(
              builder: (context, provider, child) {
                final historicalData = provider.getHistoricalData(
                  SensorType.soilMoisture,
                );
                return ChartWidget(
                  data: historicalData,
                  title: 'Soil Moisture Over Time',
                  color: AppConstants.soilMoistureColor,
                  unit: '%',
                );
              },
            ),
            const SizedBox(height: 24),
            _buildThresholdSettings(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentValueCard() {
    return Consumer2<SensorDataProvider, ThresholdProvider>(
      builder: (context, sensorProvider, thresholdProvider, child) {
        final sensorData = sensorProvider.getSensorData(
          SensorType.soilMoisture,
        );
        final value = sensorData?.currentValue;
        final isWarning =
            value != null &&
            thresholdProvider.isInWarningZone(SensorType.soilMoisture, value);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppConstants.soilMoistureColor.withOpacity(0.3),
                AppConstants.soilMoistureColor.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            border: Border.all(
              color:
                  isWarning
                      ? AppConstants.errorColor
                      : AppConstants.soilMoistureColor.withOpacity(0.3),
              width: isWarning ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.grass,
                    color: AppConstants.soilMoistureColor,
                    size: 48,
                  ),
                  if (isWarning) ...[
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.warning,
                      color: AppConstants.errorColor,
                      size: 32,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (value != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value.toStringAsFixed(1),
                      style: TextStyle(
                        color:
                            isWarning ? AppConstants.errorColor : Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '%',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  '-- %',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 8),
              if (sensorData != null)
                Text(
                  'Last updated ${Helpers.getRelativeTime(sensorData.lastUpdated)}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              if (isWarning) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.errorColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Warning: Value outside threshold range',
                    style: TextStyle(
                      color: AppConstants.errorColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildThresholdSettings() {
    return Consumer<ThresholdProvider>(
      builder: (context, provider, child) {
        final threshold = provider.getThreshold(SensorType.soilMoisture);
        if (threshold == null) return const SizedBox();

        return Container(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          decoration: BoxDecoration(
            color: AppConstants.surfaceColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alert Thresholds',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Minimum',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${threshold.minValue?.toStringAsFixed(1) ?? '--'} %',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Maximum',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${threshold.maxValue?.toStringAsFixed(1) ?? '--'} %',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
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
