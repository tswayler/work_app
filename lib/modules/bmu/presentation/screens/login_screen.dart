import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ✅ Provider import
import '../../providers/bmu_auth_provider.dart';

import '../../data/bmu_user_data.dart';
import '../../models/bmu_user_model.dart';
import '../../storage/bmu_local_storage.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController yeaIdController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isYeaIdSubmitted = false;
  bool _isLoading = false;
  BmuUser? _foundUser;

  late final AnimationController _pageController;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _pageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fade = CurvedAnimation(parent: _pageController, curve: Curves.easeInOut);
    _restoreSavedSession();
  }

  @override
  void dispose() {
    yeaIdController.dispose();
    phoneController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  /// ✅ Restore saved session if available
  Future<void> _restoreSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedYeaId = prefs.getString('bmu_saved_yea_id');
    final savedPhone = prefs.getString('bmu_saved_phone');

    if (savedYeaId != null && savedYeaId.isNotEmpty) {
      final existingUser = mockBmuUsers.firstWhere(
            (u) => u.yeaId == savedYeaId,
        orElse: () => BmuUser.empty(),
      );
      if (existingUser.id != -1) {
        if (!mounted) return;
        setState(() {
          _foundUser = existingUser;
          yeaIdController.text = savedYeaId;
          phoneController.text = savedPhone ?? '';
          isYeaIdSubmitted = true;
        });
        debugPrint("🔹 Restored saved session for ${existingUser.name}");
      }
    }
  }

  /// ✅ Save logged-in session
  Future<void> _saveSession(BmuUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bmu_saved_yea_id', user.yeaId);
    await prefs.setString('bmu_saved_phone', user.phone);
    debugPrint("💾 Saved session for ${user.name}");
  }

  /// ✅ Clear session & reset form
  Future<void> _resetSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('bmu_saved_yea_id');
    await prefs.remove('bmu_saved_phone');

    if (!mounted) return;
    setState(() {
      _foundUser = null;
      isYeaIdSubmitted = false;
      yeaIdController.clear();
      phoneController.clear();
    });

    debugPrint("🔄 Session reset — ready for a different account");
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)), // SnackBarTheme handles styling
    );
  }

  /// ✅ Step 1: Validate YEA ID
  void _handleYeaIdSubmission() {
    final enteredId = yeaIdController.text.trim().toUpperCase();
    debugPrint("🟡 Submitting YEA ID: $enteredId");

    if (enteredId.isEmpty) {
      _toast('Please enter your YEA ID.');
      return;
    }

    final user = mockBmuUsers.firstWhere(
          (u) => u.yeaId.trim().toUpperCase() == enteredId,
      orElse: () => BmuUser.empty(),
    );

    if (user.id == -1) {
      _toast('YEA ID not found.');
      debugPrint("❌ YEA ID not found in BMU local DB");
      return;
    }

    setState(() {
      _foundUser = user;
      isYeaIdSubmitted = true;
    });

    debugPrint("✅ YEA ID verified. Found user: ${user.name}");
  }

  Future<void> _handleLogin() async {
    if (_foundUser == null) {
      _toast("Please verify your User ID first.");
      return;
    }

    final phone = phoneController.text.trim().replaceAll(' ', '');
    final savedPhone = _foundUser!.phone.trim().replaceAll(' ', '');

    // 🔹 Normalize both to ignore +233 vs 0 issues
    String normalize(String p) {
      return p.startsWith('+233')
          ? '0${p.substring(4)}'
          : p.startsWith('233')
          ? '0${p.substring(3)}'
          : p;
    }

    final enteredPhone = normalize(phone);
    final storedPhone = normalize(savedPhone);

    if (enteredPhone.isEmpty) {
      _toast('Please enter your phone number.');
      return;
    }

    if (enteredPhone != storedPhone) {
      _toast('Invalid phone number.');
      debugPrint("❌ Entered: $enteredPhone | Expected: $storedPhone");
      return;
    }

    setState(() => _isLoading = true);

    final cs = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => Center(
        child: SpinKitDancingSquare(
          color: cs.primary, // ← BMU theme color
          size: 80,
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    setState(() => _isLoading = false);

    // ✅ Check OTP verification status
    final hasOtp = await BmuLocalStorage.hasVerifiedOtp(_foundUser!.id);

    if (hasOtp) {
      await BmuLocalStorage.saveUser(_foundUser!);
      ref.read(bmuAuthProvider.notifier).setUser(_foundUser!);
      await _saveSession(_foundUser!);
      context.go('/bmu/home');
    } else {
      await _saveSession(_foundUser!);
      debugPrint("🔐 OTP required → Going to OTP screen for ${_foundUser!.name}");
      context.go('/bmu/otp', extra: _foundUser);
    }
  }

  Widget _animIn({required int delayMs, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 40, end: 0),
      duration: Duration(milliseconds: delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, dy, _) => Transform.translate(
        offset: Offset(0, dy),
        child: Opacity(
          opacity: (40 - dy) / 40,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.background, // ← use scheme background
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _animIn(
                    delayMs: 600,
                    child: Image.asset(
                      'assets/logo1.png',
                      height: 90.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Title
                  _animIn(
                    delayMs: 750,
                    child: Text(
                      isYeaIdSubmitted ? 'Welcome back' : 'Login',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 22.sp,
                        color: cs.primary, // brand color from BMU theme
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),

                  // Subtitle
                  _animIn(
                    delayMs: 850,
                    child: Text(
                      isYeaIdSubmitted
                          ? 'Enter your phone number'
                          : 'Sign in with your YEA ID',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: cs.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),
                  SizedBox(height: 28.h),

                  // ✅ YEA ID Field (uses global InputDecorationTheme)
                  _animIn(
                    delayMs: 1000,
                    child: TextField(
                      controller: yeaIdController,
                      enabled: !isYeaIdSubmitted,
                      decoration: InputDecoration(
                        labelText: 'YEA ID',
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!isYeaIdSubmitted) _handleYeaIdSubmission();
                      },
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // ✅ Phone Field & "Use Different Account"
                  if (isYeaIdSubmitted)
                    _animIn(
                      delayMs: 1150,
                      child: Column(
                        children: [
                          TextField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _handleLogin(),
                          ),
                          SizedBox(height: 8.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: _resetSession,
                              child: Text(
                                "Use a different account",
                                style: TextStyle(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.sp,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: 28.h),

                  // ✅ Login Button (let ElevatedButtonTheme drive colors)
                  _animIn(
                    delayMs: 1300,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (isYeaIdSubmitted
                            ? _handleLogin
                            : _handleYeaIdSubmission),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          textStyle: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: _isLoading
                            ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                            AlwaysStoppedAnimation<Color>(cs.onPrimary),
                          ),
                        )
                            : Text(isYeaIdSubmitted ? 'Log In' : 'Proceed'),
                      ),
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
