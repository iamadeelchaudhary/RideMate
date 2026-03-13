import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../profile/data/user_repository.dart';
import '../../data/ride_repository.dart';

class RideHistoryScreen extends ConsumerStatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  ConsumerState<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends ConsumerState<RideHistoryScreen> {
  // LOGIC FIX: Filter state for dynamic mathematical sorting
  String _selectedFilter = 'All Time';
  final List<String> _filters = ['Today', 'Last 3 Days', '7 Days', 'Month', 'All Time'];

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: RideMateTheme.surface,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: RideMateTheme.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ride History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: RideMateTheme.textPrimary, fontFamily: 'Outfit', letterSpacing: -0.3)),
                        Text('Your past trips', style: TextStyle(fontSize: 12, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(13)),
                    child: const Icon(Icons.history_rounded, color: RideMateTheme.warning, size: 22),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: userAsync.when(
                data: (user) {
                  if (user == null) return const SizedBox.shrink();
                  final historyAsync = ref.watch(rideHistoryProvider(user.uid));

                  return historyAsync.when(
                    data: (rides) {
                      // LOGIC FIX 1: Time-Based Filtering Math
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);

                      final filteredRides = rides.where((r) {
                        if (_selectedFilter == 'All Time') return true;
                        if (_selectedFilter == 'Today') return r.departureTime.isAfter(today);
                        if (_selectedFilter == 'Last 3 Days') return r.departureTime.isAfter(now.subtract(const Duration(days: 3)));
                        if (_selectedFilter == '7 Days') return r.departureTime.isAfter(now.subtract(const Duration(days: 7)));
                        if (_selectedFilter == 'Month') return r.departureTime.isAfter(now.subtract(const Duration(days: 30)));
                        return true;
                      }).toList();

                      // LOGIC FIX 2: Earnings & Stats Calculation
                      double earnings = 0;
                      double spent = 0;
                      int driverRides = 0;
                      int passengerRides = 0;
                      final bool isDriverMode = user.userType == 'driver' || user.vehicle != null;

                      for (var r in filteredRides) {
                        if (r.driverId == user.uid) {
                          earnings += r.fare;
                          driverRides++;
                        } else {
                          spent += r.fare;
                          passengerRides++;
                        }
                      }

                      return Column(
                        children: [
                          // ── STATS & FILTER BOARD ──
                          Container(
                            margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: RideMateTheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Overview', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                                    // Custom Dropdown UI
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(color: RideMateTheme.elevated, borderRadius: BorderRadius.circular(10)),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedFilter,
                                          icon: const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: RideMateTheme.textSecondary)),
                                          isDense: true,
                                          style: const TextStyle(color: RideMateTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Outfit'),
                                          onChanged: (val) => setState(() => _selectedFilter = val!),
                                          items: _filters.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    // Conditionally show Earnings or Spent based on user role
                                    if (isDriverMode)
                                      Expanded(child: _buildStatCard('Earnings', '₹${earnings.toInt()}', Icons.account_balance_wallet_rounded, RideMateTheme.success))
                                    else
                                      Expanded(child: _buildStatCard('Total Spent', '₹${spent.toInt()}', Icons.payment_rounded, RideMateTheme.error)),

                                    const SizedBox(width: 12),

                                    if (isDriverMode)
                                      Expanded(child: _buildStatCard('Trips Driven', '$driverRides', Icons.directions_bike_rounded, RideMateTheme.warning))
                                    else
                                      Expanded(child: _buildStatCard('Rides Taken', '$passengerRides', Icons.navigation_rounded, RideMateTheme.accent)),
                                  ],
                                ),
                              ],
                            ),
                          ).animate().fadeIn().slideY(begin: -0.05),

                          // ── LIST VIEW ──
                          Expanded(
                            child: filteredRides.isEmpty
                                ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 72, height: 72,
                                    decoration: BoxDecoration(color: RideMateTheme.elevated, borderRadius: BorderRadius.circular(20)),
                                    child: const Icon(Icons.history_rounded, color: RideMateTheme.textSecondary, size: 36),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text('No past rides found.', style: TextStyle(color: RideMateTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Outfit')),
                                  const SizedBox(height: 6),
                                  const Text('Try changing the filter above.', style: TextStyle(color: RideMateTheme.textSecondary, fontSize: 13, fontFamily: 'Outfit')),
                                ],
                              ).animate().fadeIn(),
                            )
                                : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                              itemCount: filteredRides.length,
                              itemBuilder: (context, index) {
                                final ride = filteredRides[index];
                                final isDriver = ride.driverId == user.uid;
                                final moneyPrefix = isDriver ? '+' : '-';
                                final moneyColor = isDriver ? RideMateTheme.success : RideMateTheme.error;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  decoration: BoxDecoration(
                                    color: RideMateTheme.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                                  ),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                // Role icon
                                                Container(
                                                  width: 44, height: 44,
                                                  decoration: BoxDecoration(
                                                    color: isDriver ? RideMateTheme.warning.withOpacity(0.12) : RideMateTheme.accent.withOpacity(0.10),
                                                    borderRadius: BorderRadius.circular(13),
                                                  ),
                                                  child: Icon(
                                                    isDriver ? Icons.directions_bike_rounded : Icons.person_rounded,
                                                    color: isDriver ? RideMateTheme.warning : RideMateTheme.accent, size: 22,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        isDriver ? 'You drove' : 'Rode with ${ride.driverName.split(' ')[0]}',
                                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: RideMateTheme.textPrimary, fontFamily: 'Outfit'),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        DateFormat('MMM dd, yyyy • h:mm a').format(ride.departureTime),
                                                        style: const TextStyle(color: RideMateTheme.textSecondary, fontSize: 11, fontFamily: 'Outfit'),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                // Fare
                                                Text(
                                                  '$moneyPrefix₹${ride.fare}',
                                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: moneyColor, fontFamily: 'Outfit'),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 14),
                                            // Route
                                            Row(children: [
                                              const Icon(Icons.radio_button_checked, size: 13, color: RideMateTheme.accent),
                                              const SizedBox(width: 8),
                                              Expanded(child: Text(ride.pickupAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: RideMateTheme.textPrimary, fontFamily: 'Outfit'))),
                                            ]),
                                            Padding(
                                                padding: const EdgeInsets.only(left: 5),
                                                child: Container(width: 2, height: 10, color: RideMateTheme.divider)),
                                            Row(children: [
                                              const Icon(Icons.location_on_rounded, size: 13, color: RideMateTheme.success),
                                              const SizedBox(width: 8),
                                              Expanded(child: Text(ride.destinationAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: RideMateTheme.textPrimary, fontFamily: 'Outfit'))),
                                            ]),
                                          ],
                                        ),
                                      ),
                                      // Bottom strip
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        decoration: const BoxDecoration(
                                          color: RideMateTheme.primary,
                                          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.route_rounded, size: 13, color: RideMateTheme.textSecondary),
                                            const SizedBox(width: 5),
                                            Text(
                                              ride.distanceText ?? '—',
                                              style: const TextStyle(color: RideMateTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 12, fontFamily: 'Outfit'),
                                            ),
                                            const Spacer(),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(color: RideMateTheme.success.withOpacity(0.12), borderRadius: BorderRadius.circular(100)),
                                              child: const Text('Completed', style: TextStyle(color: RideMateTheme.success, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Outfit')),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ).animate().fadeIn(delay: Duration(milliseconds: 40 * index)).slideY(begin: 0.04);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator(color: RideMateTheme.warning, strokeWidth: 2.5)),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator(color: RideMateTheme.warning, strokeWidth: 2.5)),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LOGIC FIX: Helper widget to draw the Stat Cards matching your exact UI Theme
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'Outfit', letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(color: RideMateTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        ],
      ),
    );
  }
}