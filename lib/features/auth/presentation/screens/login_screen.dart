import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;

  void _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enter a valid 10-digit number'),
          backgroundColor: RideMateTheme.error,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final fullPhone = '+91$phone';

    await ref.read(authRepositoryProvider).verifyPhone(
      phoneNumber: fullPhone,
      codeSent: (verificationId) {
        if (mounted) {
          setState(() => _isLoading = false);
          context.push('/verify', extra: {
            'phone': fullPhone,
            'verificationId': verificationId,
          });
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: RideMateTheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
          child: Column(
              children: [
          // ── Scrollable body ───────────────────────
          Expanded(
          child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 16, 24, bottomPad + 16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Back button
              GestureDetector(
              onTap: () => context.go('/onboarding'),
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

    SizedBox(height: size.height * 0.05),

    // Hero illustration
    Center(
    child: Container(
    width: size.width * 0.5,
    height: size.width * 0.5,
    decoration: BoxDecoration(
    shape: BoxShape.circle,
    gradient: RadialGradient(
    colors: [
    RideMateTheme.warning.withOpacity(0.15),
    RideMateTheme.warning.withOpacity(0.04),
    Colors.transparent,
    ],
    stops: const [0.0, 0.55, 1.0],
    ),
    ),
    child: Center(
    child: Container(
    width: size.width * 0.30,
    height: size.width * 0.30,
    decoration: BoxDecoration(
    color: RideMateTheme.surface,
    shape: BoxShape.circle,
    boxShadow: [
    BoxShadow(
    color:
    RideMateTheme.warning.withOpacity(0.20),
    blurRadius: 32,
    spreadRadius: 4,
    offset: const Offset(0, 8),
    ),
    ],
    ),
    child: Icon(
    Icons.smartphone_rounded,
    size: size.width * 0.12,
    color: RideMateTheme.warning,
    ),
    ),
    ),
    ),
    )
        .animate()
        .scale(duration: 500.ms, curve: Curves.easeOutBack),

    SizedBox(height: size.height * 0.04),

    // Heading
    const Text(
    'Enter your\nMobile Number',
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

    const Text(
    'We\'ll send you a 6-digit OTP to verify.',
    style: TextStyle(
    fontSize: 15,
    color: RideMateTheme.textSecondary,
    fontFamily: 'Outfit',
    height: 1.5,
    ),
    ).animate().fadeIn(delay: 250.ms),

    const SizedBox(height: 32),

    // Phone input field
    Container(
    decoration: BoxDecoration(
    color: RideMateTheme.surface,
    borderRadius: BorderRadius.circular(18),
    boxShadow: [
    BoxShadow(
    color: Colors.black.withOpacity(0.05),
    blurRadius: 12,
    offset: const Offset(0, 4),
    ),
    ],
    ),
    padding: const EdgeInsets.symmetric(
    horizontal: 18, vertical: 6),
    child: Row(
    children: [
    // Country flag + prefix
    Container(
    padding: const EdgeInsets.symmetric(
    horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
    color: RideMateTheme.warning.withOpacity(0.10),
    borderRadius: BorderRadius.circular(10),
    ),
    child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
    Text('🇮🇳',
    style: TextStyle(fontSize: 16)),
    SizedBox(width: 6),
    Text(
    '+91',
    style: TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: RideMateTheme.textPrimary,
    fontFamily: 'Outfit',
    ),
    ),
    ],
    ),
    ),
    const SizedBox(width: 14),
    Expanded(
    child: TextField(
    controller: _phoneController,
    keyboardType: TextInputType.phone,
    maxLength: 10,
    inputFormatters: [
    FilteringTextInputFormatter.digitsOnly
    ],
    style: const TextStyle(
    fontSize: 18,
    letterSpacing: 2.5,
    fontWeight: FontWeight.w700,
    color: RideMateTheme.textPrimary,
    fontFamily: 'Outfit',
    ),
    decoration: const InputDecoration(
    counterText: '',
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    fillColor: Colors.transparent,
    filled: false,
    hintText: '00000 00000',
    hintStyle: TextStyle(
    color: RideMateTheme.divider,
    letterSpacing: 2.5,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    fontFamily: 'Outfit',
    ),
    contentPadding: EdgeInsets.zero,
    ),
    ),
    ),
    ],
    ),
    ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.12),

    const SizedBox(height: 16),

    // Info chip
    Row(
    children: [
    Container(
    padding: const EdgeInsets.symmetric(
    horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
    color: RideMateTheme.elevated,
    borderRadius: BorderRadius.circular(100),
    ),
    child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
    Icon(Icons.lock_outline_rounded,
    size: 13,
    color: RideMateTheme.textSecondary),
    SizedBox(width: 6),
    Text(
    'Your number is never shared',
    style: TextStyle(
    fontSize: 12,
    color: RideMateTheme.textSecondary,
    fontFamily: 'Outfit',
    ),
    ),
    ],
    ),
    ),
    ],
    ).animate().fadeIn(delay: 450.ms),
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
    Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
    color: RideMateTheme.warning.withOpacity(0.12),
    borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(Icons.sms_rounded,
    color: RideMateTheme.warning, size: 20),
    ),
    const SizedBox(width: 12),
    const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Text(
    'OTP via SMS',
    style: TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w700,
    fontSize: 15,
    fontFamily: 'Outfit',
    ),
    ),
    Text(
    'Standard messaging rates apply',
    style: TextStyle(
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
    onTap: _isLoading ? null : _sendOtp,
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
    child: const Icon(
    Icons.phone_android_rounded,
    color: Colors.white,
    size: 20),
    ),
    const Expanded(
    child: Text(
    'Send OTP',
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
    child: const Icon(
    Icons.arrow_forward_rounded,
    color: Colors.white,
    size: 20),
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