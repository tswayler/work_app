// lib/modules/job_center/presentation/screens/auth_screen.dart
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_signin_button/flutter_signin_button.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/auth_provider.dart'; // ✅ unified provider
import '../../helper/toast_helper.dart';

class JobCenterLoginScreen extends ConsumerStatefulWidget {
  const JobCenterLoginScreen({super.key});

  @override
  ConsumerState<JobCenterLoginScreen> createState() =>
      _JobCenterLoginScreenState();
}

class _JobCenterLoginScreenState extends ConsumerState<JobCenterLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController(); // email
  final _passwordCtrl = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  late final AnimationController _anim;
  late final Animation<double> _fade;

  static const _prefsKeyIdentifier = 'jc_saved_identifier';

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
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
    }
  }

  Future<void> _saveIdentifier(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyIdentifier, value);
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final id = _identifierCtrl.text.replaceAll(RegExp(r'\s+'), '').trim();
    final pw = _passwordCtrl.text;

    final ok = await ref.read(jobCenterAuthProvider.notifier).login(id, pw);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (ok) {
      await _saveIdentifier(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Login successful'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Future.delayed(const Duration(milliseconds: 600), () {
        context.go('/jc/home');
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Invalid credentials'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authState = ref.watch(jobCenterAuthProvider);

    if (!authState.hydrated) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (authState.isAuthenticated && authState.user != null) {
      Future.microtask(() => context.go('/jc/home'));
      return const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Stack(
            children: [
              // 🔹 Back button at top-left
              Positioned(
                top: 12,
                left: 12,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Material(
                      color: cs.surface.withOpacity(0.6),
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        color: cs.onSurface,
                        onPressed: () => context.pop(),
                      ),
                    ),
                  ),
                ),
              ),

              // 🔹 Login Form Center
              Center(
                child: SingleChildScrollView(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/logo_job_centre1.png',
                            height: 84),
                        const SizedBox(height: 20),
                        Text(
                          "Login",
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Log in with your email/phone and password",
                          textAlign: TextAlign.center,
                          style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: cs.onSurface.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 28),

                        TextFormField(
                          controller: _identifierCtrl,
                          keyboardType: TextInputType.emailAddress,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Email or Phone',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) =>
                          (value != null && value.isNotEmpty)
                              ? null
                              : 'Enter your email or phone',
                        ),
                        const SizedBox(height: 18),

                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (value) =>
                          (value != null && value.length >= 6)
                              ? null
                              : 'Min 6 characters',
                        ),
                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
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
                        const SizedBox(height: 22),
                        const Divider(height: 1),
                        const SizedBox(height: 12),

                        SignInButton(
                          Buttons.Google,
                          text: "Continue with Google",
                          onPressed: () async {
                            await ref
                                .read(jobCenterAuthProvider.notifier)
                                .signInWithGoogle();
                            ToastHelper.showWelcomeToast(
                                context, 'Welcome');
                            if (!mounted) return;
                            context.go('/jc/home');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
