import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../profile/data/user_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _shapeController;
  late AnimationController _logoController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();

    // Continuous rotating/pulsing shapes
    _shapeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // Logo entrance
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );
    _taglineFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    _logoController.forward();
    _checkAuthState();
  }

  void _checkAuthState() async {
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;

    final authRepo = ref.read(authRepositoryProvider);
    final userRepo = ref.read(userRepositoryProvider);
    final currentUser = authRepo.currentUser;

    if (currentUser != null) {
      final userProfile = await userRepo.getUserProfile(currentUser.uid);
      if (mounted) {
        if (userProfile != null) {
          context.go('/home');
        } else {
          context.go('/setup');
        }
      }
    } else {
      if (mounted) context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _shapeController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: Stack(
        children: [
          // --- Animated Background Shapes ---
          AnimatedBuilder(
            animation: _shapeController,
            builder: (context, _) {
              return CustomPaint(
                size: Size(size.width, size.height),
                painter: _SplashShapesPainter(_shapeController.value),
              );
            },
          ),

          // --- Logo & Branding ---
          Center(
            child: AnimatedBuilder(
              animation: _logoController,
              builder: (context, _) {
                return FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // App Icon Container
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            color: RideMateTheme.surface,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: RideMateTheme.warning.withOpacity(0.25),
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
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                'assets/logo.png',
                                width: 88,
                                height: 88,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // App Name
                        const Text(
                          'RideMate',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: RideMateTheme.textPrimary,
                            letterSpacing: -0.5,
                            fontFamily: 'Outfit',
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Tagline
                        FadeTransition(
                          opacity: _taglineFade,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: RideMateTheme.warning.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Text(
                              'Smart Campus Ride-Sharing',
                              style: TextStyle(
                                color: RideMateTheme.warning,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Outfit',
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // --- Bottom Loading Dots ---
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _shapeController,
              builder: (context, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final phase = (_shapeController.value * 3 - i * 0.3) % 1.0;
                    final scale = 0.6 + 0.4 * sin(phase * pi).clamp(0.0, 1.0);
                    final opacity =
                        0.3 + 0.7 * sin(phase * pi).clamp(0.0, 1.0);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 8 * scale,
                      height: 8 * scale,
                      decoration: BoxDecoration(
                        color: RideMateTheme.warning.withOpacity(opacity),
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Custom Painter for animated SVG-style geometric shapes ---
class _SplashShapesPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0, repeating

  _SplashShapesPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // ── Shape 1: Large rotating arc (top-right) ──
    _drawArc(
      canvas,
      Offset(size.width * 0.85, size.height * 0.12),
      radius: 140,
      startAngle: progress * 2 * pi,
      sweepAngle: pi * 1.1,
      color: RideMateTheme.warning.withOpacity(0.13),
      strokeWidth: 2.0,
    );

    // ── Shape 2: Medium concentric circles (bottom-left) ──
    _drawCircleOutline(
      canvas,
      Offset(size.width * 0.08, size.height * 0.78),
      radius: 80 + 10 * sin(progress * 2 * pi),
      color: RideMateTheme.warning.withOpacity(0.08),
      strokeWidth: 1.5,
    );
    _drawCircleOutline(
      canvas,
      Offset(size.width * 0.08, size.height * 0.78),
      radius: 110 + 10 * sin(progress * 2 * pi + 0.5),
      color: RideMateTheme.warning.withOpacity(0.05),
      strokeWidth: 1.5,
    );

    // ── Shape 3: Dashed dot-ring (center-left) ──
    _drawDotRing(
      canvas,
      Offset(size.width * 0.1, size.height * 0.35),
      radius: 55,
      dotCount: 10,
      dotRadius: 2.5,
      color: RideMateTheme.warning.withOpacity(0.18),
      angleOffset: progress * 2 * pi,
    );

    // ── Shape 4: Counter-rotating arc (bottom-right) ──
    _drawArc(
      canvas,
      Offset(size.width * 0.92, size.height * 0.7),
      radius: 100,
      startAngle: -progress * 2 * pi,
      sweepAngle: pi * 0.8,
      color: RideMateTheme.warning.withOpacity(0.10),
      strokeWidth: 1.5,
    );

    // ── Shape 5: Floating small circles (scattered) ──
    final floats = [
      _FloatDot(Offset(size.width * 0.15, size.height * 0.18), 5, 0.0),
      _FloatDot(Offset(size.width * 0.82, size.height * 0.45), 4, 0.33),
      _FloatDot(Offset(size.width * 0.72, size.height * 0.85), 6, 0.66),
      _FloatDot(Offset(size.width * 0.28, size.height * 0.9), 3.5, 0.2),
    ];
    for (final dot in floats) {
      final opacity =
          0.12 + 0.10 * sin((progress + dot.phase) * 2 * pi).abs();
      final yOffset = 8 * sin((progress + dot.phase) * 2 * pi);
      final paint = Paint()
        ..color = RideMateTheme.warning.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
          Offset(dot.position.dx, dot.position.dy + yOffset), dot.radius, paint);
    }

    // ── Shape 6: Large subtle circle behind logo ──
    final bgGlowOpacity = 0.06 + 0.03 * sin(progress * 2 * pi);
    _drawCircleOutline(
      canvas,
      Offset(cx, cy),
      radius: 160 + 5 * sin(progress * 2 * pi),
      color: RideMateTheme.warning.withOpacity(bgGlowOpacity),
      strokeWidth: 40,
    );

    // ── Shape 7: Diagonal lines (top-left corner) ──
    _drawDiagonalLines(
      canvas,
      Offset(size.width * 0.0, size.height * 0.05),
      lineCount: 5,
      spacing: 14,
      length: 60,
      angle: pi / 4,
      color: RideMateTheme.textSecondary.withOpacity(0.06),
      strokeWidth: 1.5,
    );

    // ── Shape 8: Small dashed arc near logo ──
    _drawDotRing(
      canvas,
      Offset(cx, cy),
      radius: 80,
      dotCount: 16,
      dotRadius: 2,
      color: RideMateTheme.elevated.withOpacity(0.5),
      angleOffset: -progress * 2 * pi * 0.5,
    );
  }

  void _drawArc(Canvas canvas, Offset center,
      {required double radius,
        required double startAngle,
        required double sweepAngle,
        required Color color,
        required double strokeWidth}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  void _drawCircleOutline(Canvas canvas, Offset center,
      {required double radius,
        required Color color,
        required double strokeWidth}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, paint);
  }

  void _drawDotRing(Canvas canvas, Offset center,
      {required double radius,
        required int dotCount,
        required double dotRadius,
        required Color color,
        required double angleOffset}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    for (int i = 0; i < dotCount; i++) {
      final angle = angleOffset + (i / dotCount) * 2 * pi;
      final dx = center.dx + radius * cos(angle);
      final dy = center.dy + radius * sin(angle);
      canvas.drawCircle(Offset(dx, dy), dotRadius, paint);
    }
  }

  void _drawDiagonalLines(Canvas canvas, Offset origin,
      {required int lineCount,
        required double spacing,
        required double length,
        required double angle,
        required Color color,
        required double strokeWidth}) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < lineCount; i++) {
      final start = Offset(
        origin.dx + i * spacing * cos(angle + pi / 2),
        origin.dy + i * spacing * sin(angle + pi / 2),
      );
      final end = Offset(
        start.dx + length * cos(angle),
        start.dy + length * sin(angle),
      );
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(_SplashShapesPainter old) => old.progress != progress;
}

class _FloatDot {
  final Offset position;
  final double radius;
  final double phase;
  _FloatDot(this.position, this.radius, this.phase);
}