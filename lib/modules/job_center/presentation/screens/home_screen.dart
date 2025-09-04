// lib/modules/job_center/presentation/screens/home_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/auth_state_notifier.dart';
import '../../helper/toast_helper.dart';
import '../../job_categories/category_grid.dart';
import '../widgets/carousel_slider_widget.dart';
import '../widgets/job_listings_banner.dart';
import '../widgets/location_bottom_sheet.dart';
import '../widgets/search_bar.dart';
import '../widgets/home_header.dart';
import '../widgets/location_button.dart';
import '../../theme/job_center_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String searchQuery = "";
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  String userName = "";
  bool isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    // Delay slightly to ensure context is ready for toasts
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUserData());
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final authStatus = ref.read(authStateProvider);
    isAuthenticated = authStatus == AuthStatus.authenticated;

    debugPrint('[Home] isAuthenticated=$isAuthenticated');

    if (!isAuthenticated) {
      setState(() => userName = 'Guest');
      return;
    }

    // Try to recover a persisted user name from a few likely keys,
    // falling back to the saved identifier (email/phone).
    String? resolvedName;

    // 1) Try to read a saved user JSON (depending on your LocalStorage implementation).
    final candidateKeys = <String>[
      // add/remove keys to match your LocalStorage implementation
      'user', 'user_json', 'jc_user', 'auth_user',
    ];

    for (final key in candidateKeys) {
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) continue;
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final f = (map['first_name'] ?? map['firstName'] ?? '').toString().trim();
        final m = (map['other_name'] ?? map['otherName'] ?? '').toString().trim();
        final l = (map['last_name'] ?? map['lastName'] ?? '').toString().trim();
        final candidate = [f, m, l].where((s) => s.isNotEmpty).join(' ').trim();
        if (candidate.isNotEmpty) {
          resolvedName = candidate;
          debugPrint('[Home] Resolved name from "$key": $resolvedName');
          break;
        }
      } catch (e) {
        debugPrint('[Home] Failed to parse "$key": $e');
      }
    }

    // 2) Fallback to the saved identifier (email/phone) from login screen.
    if (resolvedName == null) {
      final id = prefs.getString('jc_saved_identifier') ?? '';
      if (id.isNotEmpty) {
        resolvedName = id.contains('@') ? id.split('@').first : id;
        debugPrint('[Home] Resolved name from identifier: $resolvedName');
      }
    }

    resolvedName ??= 'User';
    setState(() => userName = resolvedName!);

    // Show welcome toast once per user (using a per-user key)
    final toastKey = 'hasShownToast_${resolvedName.toLowerCase()}';
    final hasShownToast = prefs.getBool(toastKey) ?? false;
    if (!hasShownToast && mounted) {
      ToastHelper.showWelcomeToast(context, resolvedName);
      await prefs.setBool(toastKey, true);
      debugPrint('[Home] Welcome toast shown for $resolvedName');
    }
  }

  void _openLocationBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => LocationBottomSheet(
        scrollController: ScrollController(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return Theme(
      data: isDarkMode ? JobCenterTheme.darkTheme : JobCenterTheme.lightTheme,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);

          // Set system UI style (status bar)
          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
            theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
            statusBarBrightness:
            theme.brightness == Brightness.dark ? Brightness.dark : Brightness.light,
          ));

          return Scaffold(
            key: scaffoldKey,
            backgroundColor: theme.scaffoldBackgroundColor,
            body: CustomScrollView(
              slivers: <Widget>[
                SliverAppBar(
                  expandedHeight: 300.0,
                  toolbarHeight: 90.0,
                  floating: false,
                  pinned: true,
                  backgroundColor: theme.colorScheme.primary,
                  flexibleSpace: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      return FlexibleSpaceBar(
                        centerTitle: true,
                        background: Stack(
                          fit: StackFit.expand,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    theme.colorScheme.surface.withOpacity(0.7),
                                    theme.colorScheme.primary.withOpacity(0.8),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: 0.9,
                              child: Image.asset(
                                'assets/images/jc_bg.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                JobCenterHeader(scaffoldKey: scaffoldKey),
                                const SizedBox(height: 10),
                                const JobListingsBanner(),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Row(
                                    children: [
                                      LocationButton(onTap: _openLocationBottomSheet),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: SearchBarWidget(
                                          onSearch: (value) {
                                            setState(() => searchQuery = value);
                                            debugPrint('[Home] searchQuery="$value"');
                                          },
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
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const ImageCarousel(),
                      const SizedBox(height: 16),
                      CategoryGrid(searchQuery: searchQuery),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
