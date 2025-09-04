import 'dart:math' as math;
import 'dart:ui'; // for ImageFilter blur
import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ModuleSelectorScreen extends StatefulWidget {
  const ModuleSelectorScreen({super.key});

  @override
  State<ModuleSelectorScreen> createState() => _ModuleSelectorScreenState();
}

class _ModuleSelectorScreenState extends State<ModuleSelectorScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;      // gradient drift
  late AnimationController _orbitController;   // orbits (no reverse)

  // Tap ripples
  final List<_TapRipple> _ripples = [];

  final List<_ModuleInfo> topModules = const [
    _ModuleInfo(
      imagePath: 'assets/images/logo_job_centre3.png',
      title: 'Job Center',
      moduleKey: 'job_center',
      color: Color(0xFF4CAF50), // Green
    ),
    _ModuleInfo(
      imagePath: 'assets/images/work_abroad1.png',
      title: 'Work Abroad',
      moduleKey: 'work_abroad',
      color: Color(0xFF2196F3), // Blue
    ),
  ];

  final _ModuleInfo bmuModule = const _ModuleInfo(
    imagePath: 'assets/module_pic.png',
    title: 'Beneficiary Application System',
    moduleKey: 'bmu',
    color: Color(0xFFFF9800), // Orange
  );

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat(reverse: true);

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat(); // continuous loop (no reverse)
  }

  @override
  void dispose() {
    for (final r in _ripples) {
      r.dispose();
    }
    _orbitController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    final ripple = _TapRipple(
      center: details.localPosition,
      onTick: () => setState(() {}),
      onDone: (r) {
        _ripples.remove(r);
        setState(() {});
      },
    )..start(this);
    _ripples.add(ripple);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logoAsset = isDark ? 'assets/logo1.png' : 'assets/logo.png'; // 👈 theme-aware logo
    final width = MediaQuery.of(context).size.width;
    final columns = width < 380 ? 1 : 2; // responsive grid

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown, // (14) tap-triggered ripple
      child: Scaffold(
        body: Stack(
          children: [
            // 🌈 Animated Gradient Base
            AnimatedBuilder(
              animation: _bgController,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_bgController.value);
                final begin = Alignment(-0.8 + 1.6 * t, -1.0);
                final end = Alignment(1.0, 0.6 - 1.2 * t);
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: begin,
                      end: end,
                      colors: isDark
                          ? const [
                        Color(0xFF0D1B2A),
                        Color(0xFF1B263B),
                        Color(0xFF0F172A),
                      ]
                          : const [
                        Color(0xFFEFF6FF),
                        Color(0xFFE1ECFF),
                        Color(0xFFF8FAFF),
                      ],
                    ),
                  ),
                );
              },
            ),

            // 🔮 (7) ORBITING BLOBS
            _OrbitingBlob(
              controller: _orbitController,
              orbitCenter: const Alignment(-0.35, -0.15),
              radiusPx: const Offset(140, 90),
              period: const Duration(seconds: 26),
              phase: 0.0,
              size: 220,
              color: const Color(0xFF7DD3FC).withOpacity(0.24),
              blurSigma: 40,
            ),
            _OrbitingBlob(
              controller: _orbitController,
              orbitCenter: const Alignment(0.45, -0.10),
              radiusPx: const Offset(120, 120),
              period: const Duration(seconds: 32),
              phase: 1.2,
              size: 240,
              color: const Color(0xFFA7F3D0).withOpacity(0.20),
              blurSigma: 36,
            ),
            _OrbitingBlob(
              controller: _orbitController,
              orbitCenter: const Alignment(0.10, 0.55),
              radiusPx: const Offset(180, 110),
              period: const Duration(seconds: 38),
              phase: 2.1,
              size: 300,
              color: const Color(0xFFFDE68A).withOpacity(0.22),
              blurSigma: 40,
            ),

            // ✨ Tap ripples overlay (14)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _RipplePainter(ripples: _ripples),
                ),
              ),
            ),

            // 🛎️ Info Icon (Top Right)
            Positioned(
              top: 16,
              right: 12,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  icon: Icon(
                    LucideIcons.info,
                    size: 22,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("About this Screen"),
                        content: const Text(
                          "Select one of the available modules to begin using the system. Each module provides specific functionality tailored to your needs.",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text("OK"),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // 🌟 Main Content
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      children: [
                        // Brand Header (theme-aware)
                        Column(
                          children: [
                            Image.asset(
                              logoAsset, // switches with theme
                              height: 62,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),

                        const SizedBox(height: 56),

                        // 🎯 Modules Grid
                        AnimationLimiter(
                          child: Column(
                            children: [
                              LayoutGrid(
                                columnSizes: List.generate(columns, (_) => 1.fr),
                                rowSizes: const [auto],
                                columnGap: 16,
                                rowGap: 16,
                                children: [
                                  for (int i = 0; i < topModules.length; i++)
                                    AnimationConfiguration.staggeredGrid(
                                      position: i,
                                      columnCount: columns,
                                      duration: const Duration(milliseconds: 500),
                                      child: ScaleAnimation(
                                        curve: Curves.easeOutBack,
                                        child: FadeInAnimation(
                                          child: AspectRatio(
                                            aspectRatio: 0.9,
                                            child: _ModuleCard(module: topModules[i]),
                                          ),
                                        ),
                                      ),
                                    ).withGridPlacement(
                                      columnStart: columns == 1 ? 0 : i,
                                      rowStart: i ~/ columns,
                                    ),
                                ],
                              ),

                              const SizedBox(height: 28),

                              // 🔥 WIDE rectangular last card
                              AnimationConfiguration.staggeredList(
                                position: 2,
                                duration: const Duration(milliseconds: 600),
                                child: ScaleAnimation(
                                  curve: Curves.easeOutBack,
                                  child: FadeInAnimation(
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 720),
                                        child: _ModuleListTileCard(module: bmuModule),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 36),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating blurred color blob that orbits on an ellipse.
class _OrbitingBlob extends StatelessWidget {
  final AnimationController controller;
  final Alignment orbitCenter;   // normalized (-1..1, -1..1)
  final Offset radiusPx;         // ellipse radii in pixels (dx, dy)
  final Duration period;         // seconds per revolution
  final double phase;            // radians
  final double size;             // blob size (px)
  final double blurSigma;
  final Color color;

  const _OrbitingBlob({
    required this.controller,
    required this.orbitCenter,
    required this.radiusPx,
    required this.period,
    required this.phase,
    required this.size,
    required this.color,
    required this.blurSigma,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;

            // Convert px radii to alignment deltas
            final ax = radiusPx.dx / (w / 2.0);
            final ay = radiusPx.dy / (h / 2.0);

            // Use controller.value (0..1 over controller.duration) and scale to this blob's period
            final baseDur = controller.duration!.inMilliseconds.toDouble();
            final prog = ((controller.value * (baseDur / period.inMilliseconds)) % 1.0);
            final angle = phase + 2 * math.pi * prog;

            final dx = ax * math.cos(angle);
            final dy = ay * math.sin(angle);

            final pos = Alignment(
              (orbitCenter.x + dx).clamp(-1.2, 1.2),
              (orbitCenter.y + dy).clamp(-1.2, 1.2),
            );

            return Align(
              alignment: pos,
              child: IgnorePointer(
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Painter for expanding/fading touch ripples.
class _RipplePainter extends CustomPainter {
  final List<_TapRipple> ripples;
  _RipplePainter({required this.ripples});

  @override
  void paint(Canvas canvas, Size size) {
    for (final r in ripples) {
      final p = r.progress.value; // 0..1
      if (p <= 0 || p >= 1) continue;

      final maxR = size.shortestSide * 0.35; // max radius
      final radius = lerpDouble(0, maxR, Curves.easeOut.transform(p))!;
      final opacity = lerpDouble(0.28, 0.0, Curves.easeIn.transform(p))!;
      final stroke = lerpDouble(2.5, 0.5, p)!;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withOpacity(opacity);

      canvas.drawCircle(r.center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) {
    return true; // repaints while ripples animate
  }
}

class _TapRipple {
  final Offset center;
  final VoidCallback onTick;
  final void Function(_TapRipple) onDone;

  late final AnimationController _controller;
  late final Animation<double> progress;

  _TapRipple({
    required this.center,
    required this.onTick,
    required this.onDone,
  });

  void start(TickerProvider vsync) {
    _controller = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 900),
    );
    progress = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic)
      ..addListener(onTick)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) onDone(this);
      });
    _controller.forward();
  }

  void dispose() => _controller.dispose();
}

class _ModuleCard extends StatefulWidget {
  final _ModuleInfo module;
  const _ModuleCard({required this.module});

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panel = isDark ? const Color(0xFF0F172A) : Colors.white;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _scale, end: _scale),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTapDown: (_) => setState(() => _scale = 0.98),
          onTapCancel: () => setState(() => _scale = 1.0),
          onTap: () {
            setState(() => _scale = 1.0);
            context.go('/splash/${module.moduleKey}');
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  module.color.withOpacity(0.55),
                  module.color.withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: module.color.withOpacity(0.25),
                  blurRadius: 20,
                  spreadRadius: 1,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                color: panel.withOpacity(isDark ? 0.82 : 0.94),
                borderRadius: BorderRadius.circular(19),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.black12,
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Hero(
                    tag: 'module-logo-${module.moduleKey}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        module.imagePath,
                        width: 84,
                        height: 84,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    module.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleListTileCard extends StatefulWidget {
  final _ModuleInfo module;
  const _ModuleListTileCard({required this.module});

  @override
  State<_ModuleListTileCard> createState() => _ModuleListTileCardState();
}

class _ModuleListTileCardState extends State<_ModuleListTileCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panel = isDark ? const Color(0xFF0F172A) : Colors.white;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _scale, end: _scale),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTapDown: (_) => setState(() => _scale = 0.98),
          onTapCancel: () => setState(() => _scale = 1.0),
          onTap: () {
            setState(() => _scale = 1.0);
            context.go('/splash/${module.moduleKey}');
          },
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  module.color.withOpacity(0.55),
                  module.color.withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: module.color.withOpacity(0.25),
                  blurRadius: 20,
                  spreadRadius: 1,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                color: panel.withOpacity(isDark ? 0.82 : 0.94),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.black12,
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: 'module-logo-${module.moduleKey}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        module.imagePath,
                        width: 88,
                        height: 88,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    module.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleInfo {
  final String imagePath;
  final String title;
  final String moduleKey;
  final Color color;

  const _ModuleInfo({
    required this.imagePath,
    required this.title,
    required this.moduleKey,
    required this.color,
  });
}
