import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../widgets/work_abroad_header.dart';
import '../widgets/work_abroad_banner.dart';
import '../widgets/work_abroad_quick_actions.dart';
import '../widgets/awesome_dialog_helper.dart';
import 'work_abroad_search_screen.dart';
import '../widgets/work_abroad_carousel.dart';

class WorkAbroadHomeScreen extends ConsumerStatefulWidget {
  const WorkAbroadHomeScreen({super.key});

  @override
  ConsumerState<WorkAbroadHomeScreen> createState() => _WorkAbroadHomeScreenState();
}

class _WorkAbroadHomeScreenState extends ConsumerState<WorkAbroadHomeScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // Deep brandy navy for dark-mode header only (no theme extension needed)
  static const Color _darkHeaderBlue = Color(0xFF0D2A52);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final uri = GoRouterState.of(context).uri;
    final qs = uri.queryParameters;
    final successParam = qs['success'];
    final jobTitle = qs['jobTitle'];

    if (successParam != null && jobTitle != null) {
      final success = successParam.toLowerCase() == 'true';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AwesomeDialogHelper().showApplicationStatus(
          context: context,
          success: success,
          jobTitle: jobTitle,
        );
        // clear params
        final clean = uri.replace(queryParameters: {});
        context.go(clean.toString());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Status bar to match current theme
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    ));

    // AppBar base + gradient
    final Color appBarBase = isDark ? _darkHeaderBlue : cs.primary;
    final Gradient appBarGradient = isDark
        ? const LinearGradient(
      colors: [_darkHeaderBlue, Color(0xFF1E1E1E)], // blends into dark surface feel
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    )
        : LinearGradient(
      colors: [cs.primary.withOpacity(0.20), cs.primary],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    // Foreground on each base color
    final Color appBarForeground = isDark ? Colors.white : cs.onPrimary;

    return Scaffold(
      key: scaffoldKey,
      // Force pure white in light mode; keep themed background in dark mode
      backgroundColor: isDark ? cs.background : Colors.white,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 300.h,
            toolbarHeight: 90.h,
            floating: false,
            pinned: true,
            backgroundColor: appBarBase,
            foregroundColor: appBarForeground,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                return FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Gradient background (theme-aware)
                      Container(decoration: BoxDecoration(gradient: appBarGradient)),

                      // Overlay image (dimmer in dark for readability)
                      Opacity(
                        opacity: isDark ? 0.25 : 0.9,
                        child: Image.asset(
                          'assets/wa_bg_5img.png',
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Header + Banner + Search
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          WorkAbroadHeader(scaffoldKey: scaffoldKey),
                          SizedBox(height: 10.h),
                          const WorkAbroadBanner(),
                          SizedBox(height: 12.h),

                          // Search Box
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const WorkAbroadSearchScreen(),
                                ),
                              );
                            },
                            child: Container(
                              width: 320.w,
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                              decoration: BoxDecoration(
                                color: cs.surface.withOpacity(isDark ? 0.90 : 0.95),
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(color: cs.outlineVariant),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(isDark ? 0.25 : 0.10),
                                    blurRadius: 4.r,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.search, size: 20.sp, color: cs.onSurface.withOpacity(0.7)),
                                  SizedBox(width: 8.w),
                                  Text(
                                    "Search abroad opportunities...",
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: cs.onSurface.withOpacity(0.7),
                                      fontSize: 14.sp,
                                      fontFamily: 'CreatoDisplay',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Carousel
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w),
              child: const WorkAbroadCarousel(),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 12.h)),

          // Quick Access
          const SliverToBoxAdapter(child: WorkAbroadQuickActions()),
          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
        ],
      ),
    );
  }
}
