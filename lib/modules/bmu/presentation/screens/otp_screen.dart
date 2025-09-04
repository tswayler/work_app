// lib/modules/bmu/screens/auth/otp_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/bmu_user_model.dart';
import '../../providers/bmu_auth_provider.dart';
import '../../providers/bmu_profile_provider.dart';
import '../../storage/bmu_local_storage.dart';

class OTPScreen extends ConsumerStatefulWidget {
  const OTPScreen({super.key, required BmuUser user});

  @override
  ConsumerState<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends ConsumerState<OTPScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;

  Future<void> _validateOtp(BmuUser user) async {
    final enteredOtp = _otpController.text.trim();
    if (enteredOtp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the OTP code")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // ✅ Save OTP to local storage
    await BmuLocalStorage.saveUserOtp(user.id, enteredOtp);

    // ✅ Save user & update auth state
    await ref.read(bmuAuthProvider.notifier).setUser(user);

    setState(() => _isLoading = false);

    if (!mounted) return;

    // ✅ Load profile and go home
    ref.read(bmuProfileProvider.notifier).loadProfileByYeaId(user.yeaId);
    context.go('/bmu/home');
  }


  @override
  Widget build(BuildContext context) {
    final BmuUser user = GoRouterState.of(context).extra as BmuUser;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Verify OTP",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Enter the 4-digit code sent to ${user.phone}",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 40),

            // OTP Input
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              style: const TextStyle(fontSize: 24, letterSpacing: 14),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                counterText: "",
                hintText: "••••",
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 28),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 1.2),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _validateOtp(user),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Verify OTP",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
