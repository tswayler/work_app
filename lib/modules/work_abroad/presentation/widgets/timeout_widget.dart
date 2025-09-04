import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class TimeoutWidget extends StatelessWidget {
  final VoidCallback onRetry;
  const TimeoutWidget({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lottie.asset('assets/animations/timeout.json', height: 160),
          const Icon(Icons.wifi_off, size: 100, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Request timed out.\nCheck your internet connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () async {
              EasyLoading.show(status: 'Retrying...');
              await Future.delayed(const Duration(milliseconds: 300));
              onRetry();
              EasyLoading.dismiss();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
