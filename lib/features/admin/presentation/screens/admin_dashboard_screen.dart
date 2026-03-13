import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../profile/data/user_repository.dart';

class AdminDashboardScreen extends ConsumerWidget {
  final bool showBackButton;

  const AdminDashboardScreen({super.key, this.showBackButton = true});

  void _showIdCardDialog(
      BuildContext context, String imageUrl, String studentName) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: RideMateTheme.textPrimary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: RideMateTheme.warning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.badge_rounded,
                        color: RideMateTheme.warning, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('University ID Card',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                fontFamily: 'Outfit')),
                        Text(studentName,
                            style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                                fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            // Image
            Container(
              decoration: const BoxDecoration(
                color: RideMateTheme.surface,
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              clipBehavior: Clip.hardEdge,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(
                        color: RideMateTheme.warning, strokeWidth: 2.5),
                  ),
                ),
                errorWidget: (context, url, error) => const SizedBox(
                  height: 160,
                  child: Center(
                    child: Icon(Icons.broken_image_rounded,
                        color: RideMateTheme.error, size: 48),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allUsersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  if (showBackButton)
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 42,
                        height: 42,
                        margin: const EdgeInsets.only(right: 14),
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
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Admin Dashboard',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: RideMateTheme.textPrimary,
                            fontFamily: 'Outfit',
                            letterSpacing: -0.3,
                          ),
                        ),
                        allUsersAsync.maybeWhen(
                          data: (users) => Text(
                            '${users.length} registered students',
                            style: const TextStyle(
                              fontSize: 13,
                              color: RideMateTheme.textSecondary,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          orElse: () => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  // Stats chip
                  allUsersAsync.maybeWhen(
                    data: (users) {
                      final verified =
                          users.where((u) => u.isVerified).length;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: RideMateTheme.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: RideMateTheme.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$verified verified',
                              style: const TextStyle(
                                color: RideMateTheme.success,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Summary chips row ─────────────────────
            allUsersAsync.maybeWhen(
              data: (users) {
                final pending = users.where((u) => !u.isVerified).length;
                final drivers =
                    users.where((u) => u.userType == 'driver').length;
                final riders =
                    users.where((u) => u.userType == 'rider').length;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _StatChip(
                        label: 'Pending',
                        value: '$pending',
                        color: RideMateTheme.warning,
                        icon: Icons.hourglass_top_rounded,
                      ),
                      const SizedBox(width: 10),
                      _StatChip(
                        label: 'Drivers',
                        value: '$drivers',
                        color: RideMateTheme.accent,
                        icon: Icons.directions_bike_rounded,
                      ),
                      const SizedBox(width: 10),
                      _StatChip(
                        label: 'Riders',
                        value: '$riders',
                        color: RideMateTheme.success,
                        icon: Icons.person_rounded,
                      ),
                    ],
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),

            const SizedBox(height: 16),

            // ── Users list ────────────────────────────
            Expanded(
              child: allUsersAsync.when(
                data: (users) {
                  if (users.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: RideMateTheme.elevated,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.group_off_rounded,
                                color: RideMateTheme.textSecondary, size: 36),
                          ),
                          const SizedBox(height: 16),
                          const Text('No users registered yet.',
                              style: TextStyle(
                                  color: RideMateTheme.textSecondary,
                                  fontSize: 15,
                                  fontFamily: 'Outfit')),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return _UserCard(
                        user: user,
                        onVerifyToggle: (val) => ref
                            .read(userRepositoryProvider)
                            .verifyUser(user.uid, val),
                        onViewId: user.idCardUrl != null
                            ? () => _showIdCardDialog(
                            context, user.idCardUrl!, user.name ?? 'Student')
                            : null,
                      )
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: 50 * index))
                          .slideY(begin: 0.08);
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: RideMateTheme.warning, strokeWidth: 2.5),
                ),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          color: RideMateTheme.error, size: 40),
                      const SizedBox(height: 12),
                      Text('Error: $e',
                          style: const TextStyle(
                              color: RideMateTheme.error,
                              fontFamily: 'Outfit')),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat Chip ─────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: RideMateTheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: color,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: RideMateTheme.textSecondary,
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w600,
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

// ── User Card ─────────────────────────────────────────────
class _UserCard extends StatelessWidget {
  final dynamic user;
  final ValueChanged<bool> onVerifyToggle;
  final VoidCallback? onViewId;

  const _UserCard({
    required this.user,
    required this.onVerifyToggle,
    required this.onViewId,
  });

  @override
  Widget build(BuildContext context) {
    final bool isVerified = user.isVerified;
    final bool isDriver = user.userType == 'driver';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: RideMateTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Top row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
            child: Row(
              children: [
                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: RideMateTheme.elevated,
                      backgroundImage: user.profilePhotoUrl != null
                          ? CachedNetworkImageProvider(user.profilePhotoUrl!)
                          : null,
                      child: user.profilePhotoUrl == null
                          ? const Icon(Icons.person_rounded,
                          color: RideMateTheme.textSecondary, size: 26)
                          : null,
                    ),
                    if (isVerified)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: RideMateTheme.success,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: RideMateTheme.surface, width: 2),
                          ),
                          child: const Icon(Icons.check,
                              color: Colors.white, size: 9),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),

                // Name + enrollment
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: RideMateTheme.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.enrollmentNumber ?? 'No enrollment no.',
                        style: const TextStyle(
                          color: RideMateTheme.textSecondary,
                          fontSize: 12,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Role + type chips
                      Row(
                        children: [
                          _MiniChip(
                            label: user.role?.toUpperCase() ?? 'STUDENT',
                            color: RideMateTheme.accent,
                          ),
                          const SizedBox(width: 6),
                          _MiniChip(
                            label: isDriver ? '🚗 Driver' : '🎒 Rider',
                            color: isDriver
                                ? RideMateTheme.warning
                                : RideMateTheme.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Verify toggle
                Column(
                  children: [
                    Transform.scale(
                      scale: 0.85,
                      child: Switch(
                        value: isVerified,
                        activeColor: RideMateTheme.success,
                        inactiveThumbColor: RideMateTheme.textSecondary,
                        inactiveTrackColor: RideMateTheme.elevated,
                        onChanged: onVerifyToggle,
                      ),
                    ),
                    Text(
                      isVerified ? 'Verified' : 'Pending',
                      style: TextStyle(
                        color: isVerified
                            ? RideMateTheme.success
                            : RideMateTheme.warning,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Divider ──
          const Divider(height: 1, color: RideMateTheme.divider),

          // ── Bottom info row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(
              children: [
                // Vehicle info (if driver)
                if (user.vehicle != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: RideMateTheme.elevated,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.two_wheeler_rounded,
                            size: 13, color: RideMateTheme.textSecondary),
                        const SizedBox(width: 5),
                        Text(
                          '${user.vehicle!.modelName}  ·  ${user.vehicle!.plateNumber}',
                          style: const TextStyle(
                            color: RideMateTheme.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                ] else
                  const Spacer(),

                // ID Card button
                GestureDetector(
                  onTap: onViewId,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: onViewId != null
                          ? RideMateTheme.warning
                          : RideMateTheme.elevated,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          onViewId != null
                              ? Icons.badge_rounded
                              : Icons.hide_image_rounded,
                          size: 13,
                          color: onViewId != null
                              ? Colors.white
                              : RideMateTheme.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          onViewId != null ? 'View ID' : 'No ID',
                          style: TextStyle(
                            color: onViewId != null
                                ? Colors.white
                                : RideMateTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Outfit',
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
    );
  }
}

// ── Mini label chip ───────────────────────────────────────
class _MiniChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          fontFamily: 'Outfit',
        ),
      ),
    );
  }
}