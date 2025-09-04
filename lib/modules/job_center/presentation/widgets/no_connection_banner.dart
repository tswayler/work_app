// lib/widgets/no_connection_banner.dart

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NoConnectionBanner extends StatelessWidget {
  final bool isRetrying;
  final bool isRestored;
  final VoidCallback? onRetry;

  const NoConnectionBanner({
    super.key,
    required this.isRetrying,
    required this.isRestored,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isOnline = isRestored;
    final backgroundColor = isOnline ? Colors.green[600] : Colors.red[600];

    return Material(
      elevation: 4,
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          child: Row(
            children: [
              Icon(
                isOnline ? LucideIcons.wifi : LucideIcons.wifiOff,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isOnline ? 'Connection Restored' : 'No Internet Connection',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              if (!isOnline)
                TextButton(
                  onPressed: isRetrying ? null : onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                    child: isRetrying
                        ? const SizedBox(
                      key: ValueKey('spinner'),
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : const Text(
                      'Retry',
                      key: ValueKey('retry'),
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
