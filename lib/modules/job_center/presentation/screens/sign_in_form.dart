import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/auth_state_notifier.dart';
import '../../theme/job_center_colors.dart';
import '../../theme/job_center_text_styles.dart';

class SignInForm extends ConsumerStatefulWidget {
  final void Function(TextEditingController emailController) onLogin;

  const SignInForm({super.key, required this.onLogin});

  @override
  ConsumerState<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<SignInForm>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return FadeTransition(
      opacity: _fade,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Title
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeIn,
              builder: (_, value, child) =>
                  Opacity(opacity: value, child: child),
              child: Text(
                "Login",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 850),
              curve: Curves.easeIn,
              builder: (_, value, child) =>
                  Opacity(opacity: value, child: child),
              child: Text(
                "Log in with your email and password",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Email
            _buildAnimatedField(
              delay: 900,
              child: TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(
                  context,
                  label: 'Email',
                  prefix: const Icon(Icons.mail_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  return regex.hasMatch(value) ? null : 'Enter a valid email';
                },
              ),
            ),
            const SizedBox(height: 16),

            // Password
            _buildAnimatedField(
              delay: 1050,
              child: TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration(
                  context,
                  label: 'Password',
                  prefix: const Icon(Icons.lock_outline),
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return value.length < 6 ? 'Min 6 characters' : null;
                },
              ),
            ),
            const SizedBox(height: 28),

            // CTA
            _buildAnimatedField(
              delay: 1200,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: TextStyles.lightTextTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Login'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      BuildContext context, {
        required String label,
        Widget? prefix,
        Widget? suffix,
      }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: cs.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyles.lightTextTheme.bodyMedium
          ?.copyWith(color: AppColors.mutedText),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.mutedText),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.primary, width: 1.6),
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

  void _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Keep your existing auth call (don’t assume it returns a Future<bool>)
      final result = ref
          .read(authStateProvider.notifier)
          .login(emailController.text.trim(), passwordController.text);

      // If login() is async, give it a moment (safe no-op if sync).
      if (result is Future) {
        await result;
      }
      // Hand off to the parent (e.g., navigate to LoadingScreen)
      widget.onLogin(emailController);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
