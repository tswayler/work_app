// lib/providers/connectivity_listener.dart

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../presentation/widgets/no_connection_banner.dart';
import '../utils/network_utils.dart';

class ConnectivityListener extends StatefulWidget {
  final Widget child;

  const ConnectivityListener({super.key, required this.child});

  @override
  State<ConnectivityListener> createState() => _ConnectivityListenerState();
}

class _ConnectivityListenerState extends State<ConnectivityListener>
    with SingleTickerProviderStateMixin {
  late final StreamSubscription _subscription;
  bool _isOffline = false;
  bool _isRetrying = false;
  bool _isRestored = false;

  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final isConnected = results.any((r) => r != ConnectivityResult.none);
      _handleConnectivityChange(isConnected);
    });
  }

  void _handleConnectivityChange(bool isConnected) {
    if (!isConnected && !_isOffline) {
      setState(() {
        _isOffline = true;
        _isRestored = false;
      });
      _controller.forward();
    } else if (isConnected && _isOffline) {
      _showRestoredBanner();
    }
  }

  Future<void> _handleRetry() async {
    setState(() => _isRetrying = true);

    try {
      final result = await Future.any([
        hasInternet(),
        Future.delayed(const Duration(seconds: 3), () => false),
      ]);

      if (result) {
        _showRestoredBanner();
      }
    } catch (_) {
      // optional: handle errors if needed
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  void _showRestoredBanner() {
    setState(() {
      _isOffline = false;
      _isRestored = true;
    });

    _controller.forward();

    // Hide green banner after 3 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        _controller.reverse();
        setState(() => _isRestored = false);
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        SlideTransition(
          position: _slideAnimation,
          child: NoConnectionBanner(
            isRetrying: _isRetrying,
            isRestored: _isRestored,
            onRetry: _handleRetry,
          ),
        ),
      ],
    );
  }
}
