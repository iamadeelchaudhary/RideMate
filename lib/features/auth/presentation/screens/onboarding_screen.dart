import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'Travel Together,\nSave Together',
      'subtitle': 'Share your daily commute costs with fellow campus students.',
      'icon': Icons.people_alt_rounded,
      'color': const Color(0xFFF59E0B),
    },
    {
      'title': 'Safe. Verified.\nCampus-Only.',
      'subtitle': 'Every user is a verified university student. Your safety is guaranteed.',
      'icon': Icons.verified_user_rounded,
      'color': const Color(0xFF10B981),
    },
    {
      'title': 'Your Ride,\nYour Price',
      'subtitle': 'Transparent pricing based on distance. No hidden fees ever.',
      'icon': Icons.account_balance_wallet_rounded,
      'color': const Color(0xFF2563EB),
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  // Logo mark
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: RideMateTheme.surface,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.directions_bike_rounded,
                        color: RideMateTheme.warning, size: 20),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: RideMateTheme.surface,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: RideMateTheme.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── PageView ─────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  final Color accent = slide['color'] as Color;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hero illustration circle with radial glow
                        Container(
                          width: size.width * 0.62,
                          height: size.width * 0.62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                accent.withOpacity(0.18),
                                accent.withOpacity(0.06),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: size.width * 0.38,
                              height: size.width * 0.38,
                              decoration: BoxDecoration(
                                color: RideMateTheme.surface,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withOpacity(0.22),
                                    blurRadius: 32,
                                    spreadRadius: 4,
                                    offset: const Offset(0, 8),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                slide['icon'] as IconData,
                                size: size.width * 0.14,
                                color: accent,
                              ),
                            ),
                          ),
                        )
                            .animate(key: ValueKey(index))
                            .scale(
                            duration: 500.ms,
                            curve: Curves.easeOutBack),

                        SizedBox(height: size.height * 0.05),

                        Text(
                          slide['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            color: RideMateTheme.textPrimary,
                            fontFamily: 'Outfit',
                            letterSpacing: -0.3,
                          ),
                        )
                            .animate(key: ValueKey('${index}_t'))
                            .fadeIn(delay: 150.ms)
                            .slideY(begin: 0.15, end: 0),

                        const SizedBox(height: 14),

                        Text(
                          slide['subtitle'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: RideMateTheme.textSecondary,
                            height: 1.6,
                            fontFamily: 'Outfit',
                          ),
                        )
                            .animate(key: ValueKey('${index}_s'))
                            .fadeIn(delay: 300.ms),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Dark Bottom Tray ──────────────────────
            Container(
              decoration: const BoxDecoration(
                color: RideMateTheme.textPrimary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  MediaQuery.of(context).padding.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                          (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == i ? 28 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? RideMateTheme.warning
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // CTA — pill button with flanking icons (inspiration pattern)
                  GestureDetector(
                    onTap: () {
                      if (isLast) {
                        context.go('/login');
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 56,
                      decoration: BoxDecoration(
                        color: RideMateTheme.warning,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        children: [
                          // Left icon
                          Container(
                            margin: const EdgeInsets.all(6),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Icon(
                              isLast
                                  ? Icons.rocket_launch_rounded
                                  : Icons.directions_bike_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Text(
                                isLast ? 'Get Started' : 'Next',
                                key: ValueKey(isLast),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ),
                          ),
                          // Right icon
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
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}