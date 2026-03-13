import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/auth_repository.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String verificationId;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  bool _hasError = false;

  void _verifyOtp(String pin) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      await ref.read(authRepositoryProvider).verifyOTP(
        verificationId: widget.verificationId,
        smsCode: pin,
      );

      if (!mounted) return;

      final userExists =
      await ref.read(authRepositoryProvider).checkUserExists();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Verified! Welcome to RideMate.'),
            backgroundColor: RideMateTheme.success,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        if (userExists) {
          context.go('/home');
        } else {
          context.go('/setup');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _otpController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Invalid OTP. Please try again.'),
            backgroundColor: RideMateTheme.error,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cellSize = ((size.width - 48 - (5 * 10)) / 6).clamp(44.0, 56.0);

    final basePinTheme = PinTheme(
      width: cellSize,
      height: cellSize + 8,
      textStyle: const TextStyle(
        fontSize: 22,
        color: RideMateTheme.textPrimary,
        fontWeight: FontWeight.w800,
        fontFamily: 'Outfit',
      ),
      decoration: BoxDecoration(
        color: RideMateTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RideMateTheme.divider, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final focusedTheme = basePinTheme.copyWith(
      decoration: BoxDecoration(
        color: RideMateTheme.warning.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RideMateTheme.warning, width: 2),
        boxShadow: [
          BoxShadow(
            color: RideMateTheme.warning.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
    );

    final submittedTheme = basePinTheme.copyWith(
      decoration: BoxDecoration(
        color: RideMateTheme.elevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RideMateTheme.divider, width: 1.5),
      ),
    );

    final errorTheme = basePinTheme.copyWith(
      decoration: BoxDecoration(
        color: RideMateTheme.error.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RideMateTheme.error, width: 2),
      ),
    );

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // ── Scrollable body ───────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                    24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: RideMateTheme.surface,
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            color: RideMateTheme.textPrimary, size: 20),
                      ),
                    ).animate().fadeIn().slideX(begin: -0.2),

                    SizedBox(height: size.height * 0.045),

                    // Hero circle
                    Center(
                      child: Container(
                        width: size.width * 0.46,
                        height: size.width * 0.46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (_hasError ? RideMateTheme.error : RideMateTheme.warning).withOpacity(0.15),
                              (_hasError ? RideMateTheme.error : RideMateTheme.warning).withOpacity(0.04),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: size.width * 0.28,
                            height: size.width * 0.28,
                            decoration: BoxDecoration(
                              color: RideMateTheme.surface,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (_hasError
                                      ? RideMateTheme.error
                                      : RideMateTheme.warning)
                                      .withOpacity(0.22),
                                  blurRadius: 32,
                                  spreadRadius: 4,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              _hasError
                                  ? Icons.sms_failed_rounded
                                  : Icons.mark_email_read_rounded,
                              size: size.width * 0.11,
                              color: _hasError
                                  ? RideMateTheme.error
                                  : RideMateTheme.warning,
                            ),
                          ),
                        ),
                      ),
                    )
                        .animate()
                        .scale(duration: 500.ms, curve: Curves.easeOutBack),

                    SizedBox(height: size.height * 0.038),

                    // Title
                    const Text(
                      'Verify Phone',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: RideMateTheme.textPrimary,
                        fontFamily: 'Outfit',
                        letterSpacing: -0.4,
                      ),
                    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.15),

                    const SizedBox(height: 10),

                    // Subtitle with phone number
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 15,
                          color: RideMateTheme.textSecondary,
                          fontFamily: 'Outfit',
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(text: 'Code sent to '),
                          TextSpan(
                            text: widget.phoneNumber,
                            style: const TextStyle(
                              color: RideMateTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 250.ms),

                    SizedBox(height: size.height * 0.045),

                    // OTP Label
                    const Text(
                      'Enter 6-digit code',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: RideMateTheme.textSecondary,
                        fontFamily: 'Outfit',
                        letterSpacing: 0.3,
                      ),
                    ).animate().fadeIn(delay: 300.ms),

                    const SizedBox(height: 12),

                    // Pinput
                    Center(
                      child: Pinput(
                        length: 6,
                        controller: _otpController,
                        defaultPinTheme: basePinTheme,
                        focusedPinTheme: focusedTheme,
                        submittedPinTheme: submittedTheme,
                        errorPinTheme: errorTheme,
                        separatorBuilder: (_) => const SizedBox(width: 10),
                        onCompleted: (pin) => _verifyOtp(pin),
                      )
                          .animate(target: _hasError ? 1.0 : 0.0)
                          .shake(
                          hz: 4,
                          curve: Curves.easeInOutCubic,
                          duration: 400.ms),
                    ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.12),

                    SizedBox(height: size.height * 0.035),

                    // Resend row
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Didn't receive the code? ",
                            style: TextStyle(
                              color: RideMateTheme.textSecondary,
                              fontSize: 14,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.pop(),
                            child: const Text(
                              'Resend',
                              style: TextStyle(
                                color: RideMateTheme.warning,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 450.ms),

                    // Error state label
                    if (_hasError) ...[
                      const SizedBox(height: 16),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: RideMateTheme.error.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline_rounded,
                                  size: 14, color: RideMateTheme.error),
                              SizedBox(width: 6),
                              Text(
                                'Incorrect code — please try again',
                                style: TextStyle(
                                  color: RideMateTheme.error,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn().scale(duration: 300.ms),
                    ],
                  ],
                ),
              ),
            ),

            // ── Dark Bottom Tray ──────────────────────
            Container(
              decoration: const BoxDecoration(
                color: RideMateTheme.textPrimary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(
                  24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Info row
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (_hasError
                              ? RideMateTheme.error
                              : RideMateTheme.success)
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _hasError
                              ? Icons.warning_rounded
                              : Icons.shield_rounded,
                          color: _hasError
                              ? RideMateTheme.error
                              : RideMateTheme.success,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hasError ? 'Wrong Code' : 'Almost There!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          Text(
                            _hasError
                                ? 'Check the code and try again'
                                : 'Enter all 6 digits to continue',
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Pill CTA
                  GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () {
                      if (_otpController.text.length == 6) {
                        _verifyOtp(_otpController.text);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 56,
                      decoration: BoxDecoration(
                        color: _isLoading
                            ? RideMateTheme.warning.withOpacity(0.6)
                            : RideMateTheme.warning,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: _isLoading
                          ? const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                      )
                          : Row(
                        children: [
                          Container(
                            margin: const EdgeInsets.all(6),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Icon(Icons.verified_rounded,
                                color: Colors.white, size: 20),
                          ),
                          const Expanded(
                            child: Text(
                              'Verify Account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.all(6),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}