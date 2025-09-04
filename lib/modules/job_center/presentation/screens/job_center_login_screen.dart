// lib/modules/job_center/presentation/screens/auth_screen.dart
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_signin_button/flutter_signin_button.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/auth_state_notifier.dart';
import '../../helper/toast_helper.dart';
import '../../theme/job_center_colors.dart';
import '../../theme/job_center_text_styles.dart';
import 'loading_screen.dart';

class JobCenterLoginScreen extends ConsumerStatefulWidget {
  const JobCenterLoginScreen({super.key});

  @override
  ConsumerState<JobCenterLoginScreen> createState() => _JobCenterLoginScreenState();
}

class _JobCenterLoginScreenState extends ConsumerState<JobCenterLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController(); // email or phone
  final _passwordCtrl = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  late final AnimationController _anim;
  late final Animation<double> _fade;

  static const _prefsKeyIdentifier = 'jc_saved_identifier';

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
    _restoreIdentifier();
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _restoreIdentifier() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKeyIdentifier);
    if (saved != null && mounted) {
      setState(() => _identifierCtrl.text = saved);
      debugPrint('[LoginScreen] restored identifier="$saved" codeUnits=${saved.codeUnits}');
    }
  }

  Future<void> _saveIdentifier(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyIdentifier, value);
    debugPrint('[LoginScreen] saved identifier="$value"');
  }

  Future<void> _handleLogin() async {
    debugPrint('[LoginScreen] _handleLogin() tapped');

    if (!_formKey.currentState!.validate()) {
      debugPrint('[LoginScreen] form invalid → abort');
      return;
    }

    setState(() => _isLoading = true);

    // Strong sanitization: remove all whitespace, then trim
    final rawId = _identifierCtrl.text;
    final id = rawId.replaceAll(RegExp(r'\s+'), '').trim();
    final pw = _passwordCtrl.text;

    debugPrint('[LoginScreen] raw identifier="$rawId"  codeUnits=${rawId.codeUnits}');
    debugPrint('[LoginScreen] sanitized identifier="$id"  codeUnits=${id.codeUnits}');
    debugPrint('[LoginScreen] pwLen=${pw.length}');
    debugPrint('[LoginScreen] NOTE: Demo login matches mockUsers by EMAIL only (case-insensitive)');

    try {
      final ok = await ref.read(authStateProvider.notifier).login(id, pw);
      debugPrint('[LoginScreen] login() returned: $ok');

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (ok) {
        await _saveIdentifier(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Login successful'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        await Future.delayed(const Duration(milliseconds: 600));
        debugPrint('[LoginScreen] Navigating to LoadingScreen...');
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoadingScreen()));
      } else {
        debugPrint('[LoginScreen] Invalid credentials from notifier');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Invalid credentials'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e, st) {
      debugPrint('[LoginScreen] Exception during login: $e\n$st');
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Unexpected error'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Visible status bar with dark icons
    final overlay = const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Android
      statusBarBrightness: Brightness.light,    // iOS
    );

    final safeTop = MediaQuery.of(context).padding.top;
    debugPrint('[LoginScreen] safeTop=$safeTop');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Stack(
          children: [
            // Back button below the status bar (safeTop + offset)
            Positioned(
              top: safeTop + 60,
              left: 12,
              child: _FrostedRoundBackButton(
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),

            // Main content
            Positioned.fill(
              child: SafeArea(
                child: FadeTransition(
                  opacity: _fade,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: -30, end: 0),
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOut,
                              builder: (context, v, child) =>
                                  Transform.translate(offset: Offset(0, v), child: child),
                              child: Image.asset(
                                'assets/images/logo_job_centre1.png',
                                height: 84,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Headline
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeIn,
                              builder: (context, v, child) => Opacity(opacity: v, child: child),
                              child: Text(
                                "Login",
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Subtitle
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 1050),
                              curve: Curves.easeIn,
                              builder: (context, v, child) => Opacity(opacity: v, child: child),
                              child: Text(
                                "Log in with your email/phone and password",
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // Identifier (email/phone) – deny whitespace, log in validator
                            _slideIn(
                              delayMs: 1150,
                              child: TextFormField(
                                controller: _identifierCtrl,
                                keyboardType: TextInputType.emailAddress,
                                inputFormatters: [
                                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                                ],
                                decoration: _inputDecoration(
                                  context,
                                  label: 'Email or Phone',
                                  prefix: const Icon(Icons.person_outline),
                                ),
                                validator: (value) {
                                  final valid = (value != null && value.trim().isNotEmpty);
                                  debugPrint(
                                    '[LoginScreen] identifier validator: $valid (value="$value") codeUnits=${value?.codeUnits}',
                                  );
                                  return valid ? null : 'Enter your email or phone';
                                },
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Password
                            _slideIn(
                              delayMs: 1300,
                              child: TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscure,
                                decoration: _inputDecoration(
                                  context,
                                  label: 'Password',
                                  prefix: const Icon(Icons.lock_outline),
                                  suffix: IconButton(
                                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: (value) {
                                  final ok = (value != null && value.isNotEmpty && value.length >= 6);
                                  debugPrint('[LoginScreen] password validator: $ok (len=${value?.length ?? 0})');
                                  return ok ? null : 'Min 6 characters';
                                },
                              ),
                            ),
                            const SizedBox(height: 28),

                            // CTA
                            _slideIn(
                              delayMs: 1450,
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _handleLogin,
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
                                      : const Text("Login"),
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),
                            const Divider(height: 1),
                            const SizedBox(height: 12),

                            // Google Sign-In (demo)
                            _slideIn(
                              delayMs: 1600,
                              child: SignInButton(
                                Buttons.Google,
                                text: "Continue with Google",
                                onPressed: () async {
                                  try {
                                    await ref.read(authStateProvider.notifier).signInWithGoogle();
                                    ToastHelper.showWelcomeToast(context, 'Welcome');
                                    context.push('/job-center/loading?next=/job-center/home');

                                  } catch (e) {
                                    debugPrint('[LoginScreen] Google sign-in error: $e');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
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
      hintStyle: TextStyles.lightTextTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.mutedText),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.primary, width: 1.6),
      ),
    );
  }

  Widget _slideIn({required int delayMs, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 40, end: 0),
      duration: Duration(milliseconds: delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Transform.translate(
        offset: Offset(0, value),
        child: Opacity(opacity: (40 - value) / 40, child: child),
      ),
    );
  }
}

/// Frosted/translucent round back button
class _FrostedRoundBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _FrostedRoundBackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.black.withOpacity(0.06),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.arrow_back, size: 22, color: Colors.black87),
            ),
          ),
        ),
      ),
    );
  }
}
