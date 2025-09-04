import 'dart:async';
import 'dart:ui'; // for ImageFilter (glass blur)
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 👈 NEW: status bar styling
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _cardController;
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardFade;

  final List<String> _greetings = const [
    'Akwaaba!',       // Twi
    'Woezɔ!',         // Ewe
    'Nɔɔ gbɛ!',       // Ga
    'Barka da zuwa!', // Hausa
    'Nɔɔnɔ!',         // Dagbani
    'Welcome!',       // English
  ];

  int _greetingIndex = 0;
  Timer? _greetingTimer;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic),
    );
    _cardFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOut),
    );
    _cardController.forward();

    _greetingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      setState(() => _greetingIndex = (_greetingIndex + 1) % _greetings.length);
    });
  }

  @override
  void dispose() {
    _greetingTimer?.cancel();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dark gradient background (kept)
    const bgTop = Color(0xFF0B0F14);
    const bgMid = Color(0xFF1D2230);
    const bgBottom = Color(0xFF17130E);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 👇 Ensure the status bar is visible: transparent bg + light icons (Android), dark brightness (iOS)
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Android icons
        statusBarBrightness: Brightness.dark,       // iOS text/icons
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true, // draw under status bar
        body: Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [bgTop, bgMid, bgBottom],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // Background image
            Positioned.fill(
              child: Opacity(
                opacity: 0.22,
                child: Image.asset(
                  'assets/images/welcome3.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),

            // Vignette
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.25)],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),

            // Foreground
            SafeArea(
              child: Column(
                children: [
                  SizedBox(height: 120.h), // logo offset from top
                  // Logo
                  Center(
                    child: Image.asset(
                      'assets/logo1.png',
                      height: 76.h, // a bit larger
                    )
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slide(begin: const Offset(0, -0.15), curve: Curves.easeOutCubic),
                  ),

                  const Spacer(),

                  // Glass card — dynamic height (grows with content)
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 48.h),
                    child: SlideTransition(
                      position: _cardSlide,
                      child: FadeTransition(
                        opacity: _cardFade,
                        child: _GlassCard(
                          borderRadius: 28.r,
                          child: Padding(
                            // consistent inner spacing
                            padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min, // shrink-wrap to content
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Greeting (bigger)
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 500),
                                  transitionBuilder: (child, anim) => SlideTransition(
                                    position: Tween<Offset>(begin: const Offset(0, .25), end: Offset.zero)
                                        .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
                                    child: FadeTransition(opacity: anim, child: child),
                                  ),
                                  child: Text(
                                    _greetings[_greetingIndex],
                                    key: ValueKey(_greetingIndex),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.notoSans(
                                      fontSize: 38.sp, // increased
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: Colors.white,
                                    ),
                                  ),
                                ).animate().shimmer(delay: 300.ms, duration: 1300.ms),

                                SizedBox(height: 16.h),

                                // Subhead
                                Text(
                                  "You're warmly welcomed.\nWherever you're starting from, this journey is yours.",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 16.sp,
                                    height: 1.5,
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                SizedBox(height: 12.h),

                                // Body
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: 560.w),
                                  child: Text(
                                    "Explore opportunities, build your profile, and take the first step today.",
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 14.5.sp,
                                      height: 1.55,
                                      color: Colors.white.withOpacity(0.75),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 28.h),

                                // CTA
                                SizedBox(
                                  width: 260.w,
                                  child: FilledButton(
                                    onPressed: () => context.go('/modules'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(28.r),
                                      ),
                                    ),
                                    child: Text(
                                      'GET STARTED',
                                      style: GoogleFonts.inter(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                  ).animate().fadeIn(duration: 400.ms),
                                ),

                                SizedBox(height: 16.h), // bottom padding inside card
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A lightweight glass card that auto-sizes to its content.
class _GlassCard extends StatelessWidget {
  final double borderRadius;
  final Widget child;
  const _GlassCard({required this.child, this.borderRadius = 24});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.10),
                Colors.white.withOpacity(0.05),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.20),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
