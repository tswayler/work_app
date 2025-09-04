import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

class ModuleSplashScreen extends StatefulWidget {
  final String moduleKey;

  const ModuleSplashScreen({super.key, required this.moduleKey});

  @override
  State<ModuleSplashScreen> createState() => _ModuleSplashScreenState();
}

class _ModuleSplashScreenState extends State<ModuleSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 3.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    // ✅ Navigate after animation completes
    Future.delayed(const Duration(milliseconds: 1200), () {
      final nextRoute = _getNextRoute();
      if (context.mounted) {
        context.go(nextRoute);
      }
    });
  }

  /// ✅ Decide where to navigate based on module only
  String _getNextRoute() {
    switch (widget.moduleKey) {
      case 'job_center':
        return '/jc/home';           // tabbed home (JC)
      case 'work_abroad':
        return '/wa/home';           // tabbed home (WA)
      case 'bmu':
        return '/bmu/login';         // must login before home
      default:
        return '/';
    }
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// ✅ Logo for each module
  String _getLogoAsset() {
    switch (widget.moduleKey) {
      case 'job_center':
        return 'assets/images/logo_job_centre3.png';
      case 'bmu':
        return 'assets/module_pic.png';
      case 'work_abroad':
        return 'assets/images/work_abroad1.png';
      default:
        return 'assets/default_logo.png';
    }
  }

  /// ✅ Background image for specific modules
  String? _getBackgroundImageAsset() {
    switch (widget.moduleKey) {
      case 'work_abroad':
        return 'assets/splash/work_abroad_splash.png';
      case 'job_center':
        return 'assets/splash/job_center_splash.png';
      case 'bmu':
        return 'assets/splash/bmu_splash.png';
      default:
        return null;
    }
  }

  /// ✅ Background color fallback
  Color _getBackgroundColor() {
    switch (widget.moduleKey) {
      case 'job_center':
        return const Color(0xFF15453A);
      case 'bmu':
        return const Color(0xffa80e0c);
      case 'work_abroad':
        return const Color(0xFF75D0F4);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final logoTag = 'module-logo-${widget.moduleKey}';
    final logoAsset = _getLogoAsset();
    final bgColor = _getBackgroundColor();
    final bgImage = _getBackgroundImageAsset();

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 🌄 Optional background image
          if (bgImage != null)
            Positioned.fill(
              child: Image.asset(
                bgImage,
                fit: BoxFit.cover,
              ),
            ),

          // 🔼 Main logo animation
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 290),
              Hero(
                tag: logoTag,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Image.asset(
                      logoAsset,
                      width: 100,
                    ).animate().shimmer(duration: 30000.ms),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
