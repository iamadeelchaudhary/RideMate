import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/ride_model.dart';
import '../../../../shared/models/rating_model.dart';
import '../../../profile/data/user_repository.dart';
import '../../data/ride_repository.dart';

class RatingScreen extends ConsumerStatefulWidget {
  final RideModel ride;
  const RatingScreen({super.key, required this.ride});

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  int _rating = 4;
  final _feedbackController = TextEditingController();
  bool _isLoading = false;

  final List<String> _tags = [
    'Polite driver',
    'Comfortable ride',
    'On time',
    'Safe driving',
    'Clean vehicle',
    'Good music',
  ];
  final Set<String> _selectedTags = {};

  void _submitRating() async {
    setState(() => _isLoading = true);
    try {
      final user = await ref.read(userProfileProvider.future);
      if (user == null) return;

      final isDriver = user.uid == widget.ride.driverId;
      final revieweeId = isDriver ? widget.ride.passengerId! : widget.ride.driverId;

      final tagText = _selectedTags.isNotEmpty
          ? '${_selectedTags.join(', ')}. ${_feedbackController.text.trim()}'
          : _feedbackController.text.trim();

      final rating = RatingModel(
        ratingId: FirebaseFirestore.instance.collection('ratings').doc().id,
        rideId: widget.ride.rideId,
        reviewerId: user.uid,
        revieweeId: revieweeId,
        score: _rating.toDouble(),
        feedback: tagText,
        createdAt: DateTime.now(),
      );

      await ref.read(rideRepositoryProvider).submitRating(rating);

      // LOGIC FIX: Trigger the backend math to update the drawer stats instantly!
      await ref.read(userRepositoryProvider).updateUserStats(revieweeId, _rating.toDouble());

      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driverFirstName = widget.ride.driverName.split(' ')[0];

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  children: [
                    const Text(
                      'We arrived! 🎉',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: RideMateTheme.textPrimary,
                        fontFamily: 'Outfit',
                        letterSpacing: -0.4,
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                    const SizedBox(height: 6),

                    Text(
                      'How was your trip with $driverFirstName?',
                      style: const TextStyle(
                        fontSize: 15,
                        color: RideMateTheme.textSecondary,
                        fontFamily: 'Outfit',
                      ),
                    ).animate().fadeIn(delay: 200.ms),

                    const SizedBox(height: 28),

                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 120, height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                RideMateTheme.warning.withOpacity(0.15),
                                RideMateTheme.warning.withOpacity(0.04),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 76, height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: RideMateTheme.elevated,
                            border: Border.all(color: RideMateTheme.surface, width: 3),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4))],
                          ),
                          child: const Icon(Icons.person_rounded, size: 36, color: RideMateTheme.textSecondary),
                        ),
                        Positioned(
                          bottom: 16, right: 16,
                          child: Container(
                            width: 26, height: 26,
                            decoration: BoxDecoration(
                              color: RideMateTheme.warning,
                              shape: BoxShape.circle,
                              border: Border.all(color: RideMateTheme.primary, width: 2),
                            ),
                            child: const Icon(Icons.star_rounded, color: Colors.white, size: 13),
                          ),
                        ),
                      ],
                    ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),

                    const SizedBox(height: 12),

                    Text(
                      widget.ride.driverName,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit'),
                    ).animate().fadeIn(delay: 300.ms),

                    const Text(
                      'Your driver',
                      style: TextStyle(fontSize: 13, color: RideMateTheme.textSecondary, fontFamily: 'Outfit'),
                    ).animate().fadeIn(delay: 350.ms),

                    const SizedBox(height: 24),

                    // ── Star row ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final filled = i < _rating;
                        return GestureDetector(
                          onTap: () => setState(() => _rating = i + 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              filled ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: filled ? RideMateTheme.warning : RideMateTheme.divider,
                              size: 44,
                            ),
                          )
                          // LOGIC FIX: Defines exactly how large the stars are. 1.0 (normal) or 1.2 (popped).
                              .animate(target: filled ? 1 : 0)
                              .scaleXY(begin: 1.0, end: 1.2, duration: 180.ms),
                        );
                      }),
                    ).animate().fadeIn(delay: 400.ms),

                    const SizedBox(height: 24),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: const Text('What did you like most?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: _tags.map((tag) {
                        final selected = _selectedTags.contains(tag);
                        return GestureDetector(
                          onTap: () => setState(() {
                            if (selected) _selectedTags.remove(tag);
                            else _selectedTags.add(tag);
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? RideMateTheme.warning : RideMateTheme.surface,
                              borderRadius: BorderRadius.circular(100),
                              boxShadow: selected ? [BoxShadow(color: RideMateTheme.warning.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 3))] : [],
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(color: selected ? Colors.white : RideMateTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Outfit'),
                            ),
                          ),
                        );
                      }).toList(),
                    ).animate().fadeIn(delay: 450.ms),

                    const SizedBox(height: 20),

                    Container(
                      decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))]),
                      child: TextField(
                        controller: _feedbackController, maxLines: 3,
                        style: const TextStyle(fontSize: 14, fontFamily: 'Outfit', color: RideMateTheme.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Write your comment...',
                          hintStyle: TextStyle(color: RideMateTheme.textSecondary, fontFamily: 'Outfit', fontSize: 14),
                          border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false, contentPadding: EdgeInsets.all(16),
                        ),
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                  ],
                ),
              ),
            ),

            Container(
              decoration: const BoxDecoration(color: RideMateTheme.textPrimary, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: RideMateTheme.success.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.check_circle_outline_rounded, color: RideMateTheme.success, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Trip completed', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Outfit')),
                          Text('Your rating helps the community', style: TextStyle(color: Colors.white38, fontSize: 12, fontFamily: 'Outfit')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _isLoading ? null : _submitRating,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 56,
                      decoration: BoxDecoration(color: _isLoading ? RideMateTheme.warning.withOpacity(0.6) : RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
                      child: _isLoading
                          ? const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
                          : Row(
                        children: [
                          Container(margin: const EdgeInsets.all(6), width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(100)), child: const Icon(Icons.star_rounded, color: Colors.white, size: 20)),
                          const Expanded(child: Text('Complete', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, fontFamily: 'Outfit'))),
                          Container(margin: const EdgeInsets.all(6), width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(100)), child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20)),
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