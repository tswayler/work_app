// lib/modules/bmu/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../providers/bmu_auth_provider.dart';
import '../../models/bmu_user_model.dart';
import '../../data/bmu_user_data.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final yeaIdController = TextEditingController();
  final phoneController = TextEditingController();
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
  }

  @override
  void dispose() {
    yeaIdController.dispose();
    phoneController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Step 1: Validate YEA ID
  void _handleYeaIdSubmission() {
    final enteredId = yeaIdController.text.trim().toUpperCase();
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
      return;
    }

    setState(() {
      _foundUser = user;
      isYeaIdSubmitted = true;
    });
  }

  Future<void> _handleLogin() async {
    if (_foundUser == null) {
      _toast("Please verify your User ID first.");
      return;
    }

    final phone = phoneController.text.trim();
    setState(() => _isLoading = true);

    final result = await ref
        .read(bmuAuthProvider.notifier)
        .login(_foundUser!.yeaId, phone);

    setState(() => _isLoading = false);

    switch (result) {
      case BmuLoginResult.success:
        if (!mounted) return;
        context.go('/bmu/home');
        break;
      case BmuLoginResult.notFound:
        _toast("YEA ID not found.");
        break;
      case BmuLoginResult.wrongPhone:
        _toast("Phone number mismatch.");
        break;
      case BmuLoginResult.error:
        _toast("An error occurred. Try again.");
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authState = ref.watch(bmuAuthProvider);

    // 🔹 Case 1: Still hydrating → show loader
    if (!authState.hydrated) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 🔹 Case 2: Already authenticated → redirect to home
    if (authState.isAuthenticated && authState.user != null) {
      Future.microtask(() => context.go('/bmu/home'));
      return const SizedBox.shrink();
    }

    // 🔹 Case 3: Show login form
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/logo1.png', height: 90.h),
                  SizedBox(height: 20.h),
                  Text(
                    isYeaIdSubmitted ? 'Welcome back' : 'Login',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 22.sp,
                      color: cs.primary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    isYeaIdSubmitted
                        ? 'Enter your phone number'
                        : 'Sign in with your YEA ID',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: cs.onSurface.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: 28.h),
                  TextField(
                    controller: yeaIdController,
                    enabled: !isYeaIdSubmitted,
                    decoration: const InputDecoration(
                      labelText: 'YEA ID',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    onSubmitted: (_) {
                      if (!isYeaIdSubmitted) _handleYeaIdSubmission();
                    },
                  ),
                  SizedBox(height: 18.h),
                  if (isYeaIdSubmitted) ...[
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      onSubmitted: (_) => _handleLogin(),
                    ),
                  ],
                  SizedBox(height: 28.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : (isYeaIdSubmitted
                          ? _handleLogin
                          : _handleYeaIdSubmission),
                      child: _isLoading
                          ? CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                        AlwaysStoppedAnimation(cs.onPrimary),
                      )
                          : Text(isYeaIdSubmitted ? 'Log In' : 'Proceed'),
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
