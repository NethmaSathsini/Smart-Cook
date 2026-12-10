import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/sync_controller.dart';

import '../../controllers/connectivity_controller.dart';

class NetworkStatusBanner extends StatelessWidget {
  final ConnectivityController controller;
  const NetworkStatusBanner({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncController?>();
    final String message;
    final IconData icon;
    final Color color;
    if (sync?.hasError == true) {
      message = sync!.errorMessage!;
      icon = Icons.warning_amber;
      color = const Color(0xFF9A5800);
    } else if (sync?.hasPendingWrites == true) {
      message = 'Changes awaiting server confirmation';
      icon = Icons.sync;
      color = const Color(0xFF455A64);
    } else if (controller.isChecking) {
      message = 'Checking network...';
      icon = Icons.sync;
      color = const Color(0xFF455A64);
    } else if (controller.hasError) {
      message = 'Network status unavailable';
      icon = Icons.warning_amber;
      color = const Color(0xFF795548);
    } else if (controller.isOffline) {
      message = 'Offline mode - cached data may be available';
      icon = Icons.wifi_off;
      color = const Color(0xFF9A5800);
    } else {
      message = 'Network available';
      icon = Icons.wifi;
      color = const Color(0xFF2E7D32);
    }
    return Material(
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            if (sync?.hasError == true)
              IconButton(
                onPressed: sync!.clearError,
                tooltip: 'Dismiss sync error',
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            if (controller.hasError)
              IconButton(
                onPressed: controller.checkConnection,
                tooltip: 'Retry network check',
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}
