import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mqtt_provider.dart';
import '../services/mqtt_service.dart';
import '../utils/constants.dart';

class ConnectionStatusBar extends StatelessWidget {
  const ConnectionStatusBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MqttProvider>(
      builder: (context, mqttProvider, child) {
        final state = mqttProvider.connectionState;

        Color backgroundColor;
        IconData icon;
        String text = mqttProvider.connectionStatusText;

        switch (state) {
          case MqttConnectionState.connected:
            backgroundColor = AppConstants.successColor;
            icon = Icons.cloud_done;
            break;
          case MqttConnectionState.connecting:
            backgroundColor = AppConstants.warningColor;
            icon = Icons.cloud_sync;
            break;
          case MqttConnectionState.disconnected:
            backgroundColor = Colors.grey;
            icon = Icons.cloud_off;
            break;
          case MqttConnectionState.error:
            backgroundColor = AppConstants.errorColor;
            icon = Icons.cloud_off;
            break;
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingMedium,
            vertical: AppConstants.paddingSmall,
          ),
          decoration: BoxDecoration(
            color: backgroundColor.withOpacity(0.2),
            border: Border(
              bottom: BorderSide(color: backgroundColor, width: 2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: backgroundColor),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: backgroundColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              if (state == MqttConnectionState.connecting)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(backgroundColor),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
