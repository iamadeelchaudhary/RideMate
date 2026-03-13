import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../profile/data/user_repository.dart';
import '../../../auth/data/auth_repository.dart';

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This naturally updates LIVE now because we changed the provider to a Stream in the repo!
    final userAsync = ref.watch(userProfileProvider);

    return Drawer(
      backgroundColor: RideMateTheme.primary,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 24),
            decoration: const BoxDecoration(
              color: RideMateTheme.surface,
              border: Border(bottom: BorderSide(color: RideMateTheme.divider)),
            ),
            child: userAsync.when(
              data: (user) {
                if (user == null) return const SizedBox.shrink();

                final hasPhoto = user.profilePhotoUrl != null && user.profilePhotoUrl!.isNotEmpty;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: RideMateTheme.elevated,
                          backgroundImage: hasPhoto ? CachedNetworkImageProvider(user.profilePhotoUrl!) : null,
                          child: hasPhoto ? null : const Icon(Icons.person_rounded, size: 36, color: RideMateTheme.textSecondary),
                        ),
                        if (user.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: RideMateTheme.success.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: RideMateTheme.success.withOpacity(0.5)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_rounded, color: RideMateTheme.success, size: 14),
                                SizedBox(width: 4),
                                Text('Campus Verified', style: TextStyle(color: RideMateTheme.success, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(user.name ?? 'Campus Student', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)),
                    const SizedBox(height: 4),
                    Text(user.phone, style: const TextStyle(color: RideMateTheme.textSecondary, fontSize: 14)),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: RideMateTheme.warning, size: 18),
                        const SizedBox(width: 6),
                        Text(user.rating.toStringAsFixed(1), style: const TextStyle(color: RideMateTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(width: 24),
                        const Icon(Icons.two_wheeler_rounded, color: RideMateTheme.accent, size: 18),
                        const SizedBox(width: 6),
                        Text('${user.totalRides} Rides', style: const TextStyle(color: RideMateTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    )
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: RideMateTheme.accent)),
              error: (_, __) => const Text('Error loading profile', style: TextStyle(color: RideMateTheme.error)),
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildDrawerItem(
                  icon: Icons.home_rounded,
                  title: 'Home',
                  onTap: () => context.pop(),
                ),
                _buildDrawerItem(
                  icon: Icons.person_rounded,
                  title: 'Edit Profile',
                  onTap: () {
                    context.pop();
                    final user = ref.read(userProfileProvider).value;
                    if (user != null) {
                      context.push('/edit-profile', extra: user);
                    }
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.history_rounded,
                  title: 'Ride History',
                  onTap: () {
                    context.pop();
                    context.push('/history');
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Divider(color: RideMateTheme.divider),
                ),
                _buildDrawerItem(
                  icon: Icons.security_rounded,
                  title: 'Campus Safety',
                  onTap: () {
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Safety guidelines coming soon!')));
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.support_agent_rounded,
                  title: 'Support / Help',
                  onTap: () {
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support chat coming soon!')));
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              style: OutlinedButton.styleFrom(
                foregroundColor: RideMateTheme.error,
                side: const BorderSide(color: RideMateTheme.error, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({required IconData icon, required String title, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: RideMateTheme.surface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: RideMateTheme.textSecondary, size: 20),
        ),
        title: Text(title, style: const TextStyle(color: RideMateTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: onTap,
        splashColor: RideMateTheme.accent.withOpacity(0.1),
      ),
    );
  }
}