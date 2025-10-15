import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart'; // ← toastification
import '../../providers/auth_provider.dart';

class WorkAbroadLoginScreen extends ConsumerStatefulWidget {
  const WorkAbroadLoginScreen({super.key});

  @override
  ConsumerState<WorkAbroadLoginScreen> createState() => _WorkAbroadLoginScreenState();
}

class _WorkAbroadLoginScreenState extends ConsumerState<WorkAbroadLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadSavedIdentifier();
    _animationController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _animationController.forward();
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _phoneController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedIdentifier() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIdentifier = prefs.getString('saved_identifier');
    if (savedIdentifier != null) {
      _identifierController.text = savedIdentifier;
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final identifier = _identifierController.text.trim(); // email OR registration code
    final phone = _phoneController.text.trim();           // phone acts as password

    try {
      final success = await ref.read(authProvider.notifier).login(identifier, phone);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        toastification.show(
          context: context,
          type: ToastificationType.success,
          title: const Text('Login successful'),
          autoCloseDuration: const Duration(seconds: 3),
          alignment: Alignment.topCenter,
        );

        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) context.go('/work-abroad/home');
      } else {
        // Should rarely happen since provider throws on failure,
        // but keep a friendly fallback:
        toastification.show(
          context: context,
          type: ToastificationType.error,
          title: const Text('Invalid identifier or phone number'),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.topCenter,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      toastification.show(
        context: context,
        type: ToastificationType.error,
        title: Text(
          e.toString().replaceFirst('Exception: ', '').trim(),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topCenter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(
      backgroundColor: color.surface,
      appBar: AppBar(
        backgroundColor: color.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: color.primary,
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: -30, end: 0),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOut,
                      builder: (context, value, child) => Transform.translate(
                        offset: Offset(0, value),
                        child: child,
                      ),
                      child: Image.asset(
                        'assets/images/work_abroad1.png',
                        height: 80.h,
                      ),
                    ),
                    SizedBox(height: 24.h),

                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeIn,
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: child,
                      ),
                      child: Text(
                        "Login",
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 22.sp,
                          color: color.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),

                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 1100),
                      curve: Curves.easeIn,
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: child,
                      ),
                      child: Text(
                        "Log in with your email or registration code, and your phone number.",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Identifier: email OR registration code
                    _buildAnimatedField(
                      delay: 1200,
                      child: TextFormField(
                        controller: _identifierController,
                        decoration: InputDecoration(
                          labelText: 'Email or Registration Code',
                          prefixIcon: const Icon(Icons.person),
                          filled: true,
                          fillColor: color.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Enter your email or registration code'
                            : null,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Phone: acts like password (digits only)
                    _buildAnimatedField(
                      delay: 1400,
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: const Icon(Icons.phone),
                          filled: true,
                          fillColor: color.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter your phone number';
                          }
                          if (value.replaceAll(RegExp(r'[^0-9]'), '').length < 9) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 32.h),

                    _buildAnimatedField(
                      delay: 1600,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color.primary,
                            foregroundColor: color.onPrimary,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            textStyle: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: _isLoading
                              ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Text("Login"),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    _buildAnimatedField(
                      delay: 1800,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(fontSize: 13.sp),
                          ),
                          TextButton(
                            onPressed: () => context.push('/work-abroad/registration'),
                            child: Text(
                              "Register",
                              style: TextStyle(
                                color: color.primary,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedField({required int delay, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 40, end: 0),
      duration: Duration(milliseconds: delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Transform.translate(
        offset: Offset(0, value),
        child: Opacity(
          opacity: (40 - value) / 40,
          child: child,
        ),
      ),
    );
  }
}
