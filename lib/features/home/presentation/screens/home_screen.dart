import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/map_style.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../shared/models/passenger_request_model.dart';
import '../../../profile/data/user_repository.dart';
import '../../../rides/data/ride_repository.dart';
import '../widgets/home_drawer.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  GoogleMapController? _mapController;
  int _previousRequestCount = 0;

  @override
  void initState() {
    super.initState();
    _setupNotifications();
  }

  Future<void> _setupNotifications() async {
    final notifService = ref.read(notificationServiceProvider);
    await notifService.initialize();
    final token = await notifService.getDeviceToken();
    if (token != null) {
      final user = await ref.read(userProfileProvider.future);
      if (user != null && user.fcmToken != token) {
        await ref.read(userRepositoryProvider).updateUserProfile(user.uid, fcmToken: token);
      }
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _showPassengerRequestsSheet(List<PassengerRequestModel> requests) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.78,
        decoration: const BoxDecoration(
          color: RideMateTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 0),
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: RideMateTheme.divider, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.people_rounded, color: RideMateTheme.warning, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('Students Needing Rides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
                    child: Text('${requests.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Outfit')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final req = requests[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(color: RideMateTheme.primary, borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22, backgroundColor: RideMateTheme.elevated,
                                backgroundImage: req.passengerPhotoUrl != null ? CachedNetworkImageProvider(req.passengerPhotoUrl!) : null,
                                child: req.passengerPhotoUrl == null ? const Icon(Icons.person_rounded, color: RideMateTheme.textSecondary, size: 20) : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(req.passengerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded, size: 12, color: RideMateTheme.warning),
                                        const SizedBox(width: 4),
                                        Text(TimeOfDay.fromDateTime(req.departureTime).format(context), style: const TextStyle(fontSize: 12, color: RideMateTheme.warning, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(children: [
                            const Icon(Icons.radio_button_checked, size: 14, color: RideMateTheme.accent),
                            const SizedBox(width: 8),
                            Expanded(child: Text(req.pickupAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: RideMateTheme.textPrimary, fontFamily: 'Outfit'))),
                          ]),
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Container(width: 2, height: 12, color: RideMateTheme.divider),
                          ),
                          Row(children: [
                            const Icon(Icons.location_on_rounded, size: 14, color: RideMateTheme.success),
                            const SizedBox(width: 8),
                            Expanded(child: Text(req.destinationAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: RideMateTheme.textPrimary, fontFamily: 'Outfit'))),
                          ]),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity, height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: RideMateTheme.warning, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                              onPressed: () async {
                                try {
                                  final driver = await ref.read(userProfileProvider.future);
                                  if (driver != null) {
                                    await ref.read(rideRepositoryProvider).acceptPassengerPost(req, driver);
                                    if (context.mounted) Navigator.pop(context);
                                  }
                                } catch (e) {
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                }
                              },
                              child: const Text('Confirm & Pick Up', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Outfit')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsync = ref.watch(userProfileProvider);
    final liveRidesAsync = ref.watch(availableRidesProvider);
    final driverRideAsync = ref.watch(driverActiveRideProvider);
    final openRequestsAsync = ref.watch(openPassengerRequestsProvider);

    final currentUser = userProfileAsync.value;
    final bool isDriver = currentUser?.userType == 'driver' ||
        (currentUser?.userType == null && currentUser?.vehicle != null);

    openRequestsAsync.whenData((requests) {
      if (requests.length > _previousRequestCount && isDriver) {
        ref.read(notificationServiceProvider).showLocalNotification(
            title: "New Ride Request!",
            body: "${requests.last.passengerName} needs a ride near you. Tap to view.");
      }
      _previousRequestCount = requests.length;
    });

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      drawer: const HomeDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(userProfileAsync, isDriver),
            Expanded(
              child: isDriver
                  ? _buildDriverMap(driverRideAsync, openRequestsAsync)
                  : _buildPassengerView(liveRidesAsync),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue userProfileAsync, bool isDriver) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          Builder(
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                width: 42, height: 42,
                decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(13), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))]),
                child: const Icon(Icons.menu_rounded, color: RideMateTheme.textPrimary, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),
          userProfileAsync.when(
            data: (user) {
              final hasPhoto = user?.profilePhotoUrl != null && user!.profilePhotoUrl!.isNotEmpty;
              return Expanded(
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 21, backgroundColor: RideMateTheme.elevated,
                          backgroundImage: hasPhoto ? CachedNetworkImageProvider(user!.profilePhotoUrl!) : null,
                          child: hasPhoto ? null : const Icon(Icons.person_rounded, color: RideMateTheme.textSecondary, size: 22),
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            width: 11, height: 11,
                            decoration: BoxDecoration(color: RideMateTheme.success, shape: BoxShape.circle, border: Border.all(color: RideMateTheme.primary, width: 2)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(isDriver ? '🚗  Driver Mode' : '🎒  Rider Mode', style: const TextStyle(color: RideMateTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                          Text(user?.name?.split(' ')[0] ?? 'Student', style: const TextStyle(color: RideMateTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16, fontFamily: 'Outfit')),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Expanded(child: SizedBox(height: 20, width: 100, child: LinearProgressIndicator(color: RideMateTheme.warning))),
            error: (_, __) => const Expanded(child: Text('Error')),
          ),
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(13), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))]),
            child: const Icon(Icons.notifications_none_rounded, color: RideMateTheme.textPrimary, size: 22),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  PASSENGER VIEW
  // ─────────────────────────────────────────────
  Widget _buildPassengerView(AsyncValue liveRidesAsync) {
    final passengerRideAsync = ref.watch(passengerActiveRideProvider);
    final myPostAsync = ref.watch(myOpenPassengerPostProvider);
    final currentUser = ref.watch(userProfileProvider).value;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          passengerRideAsync.when(
            data: (activeRide) {
              if (activeRide == null) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () => context.push('/passenger-dashboard', extra: activeRide),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: RideMateTheme.success, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.navigation_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Active Ride Found!', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15, fontFamily: 'Outfit')),
                            Text('Tap to view details and PIN.', style: TextStyle(color: Colors.white70, fontSize: 12, fontFamily: 'Outfit')),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                    ],
                  ),
                ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // LOGIC FIX: Render the rider's personal open broadcast post!
          myPostAsync.when(
            data: (myPost) {
              if (myPost == null) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: RideMateTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: RideMateTheme.warning),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.campaign_rounded, color: RideMateTheme.warning, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Your Request is Live', style: TextStyle(fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontSize: 15, fontFamily: 'Outfit')),
                              Text('Waiting for a driver...', style: TextStyle(color: RideMateTheme.textSecondary, fontSize: 12, fontFamily: 'Outfit')),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity, height: 44,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Cancel Request', style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                        onPressed: () => ref.read(rideRepositoryProvider).cancelPassengerPost(myPost.passengerId),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: RideMateTheme.error,
                          side: const BorderSide(color: RideMateTheme.error),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Row(
                children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.search_rounded, color: RideMateTheme.warning, size: 18),
                  ),
                  const SizedBox(width: 12),
                  const Text('Where are you going?', style: TextStyle(color: RideMateTheme.textSecondary, fontSize: 15, fontFamily: 'Outfit')),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.08),

          const SizedBox(height: 28),

          Row(
            children: [
              const Text('Available Rides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
              const Spacer(),
              liveRidesAsync.maybeWhen(
                data: (rides) => Text('${rides.length} near you', style: const TextStyle(fontSize: 13, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 14),

          liveRidesAsync.when(
            data: (rides) {
              if (rides.isEmpty) {
                return _buildEmptyState();
              }
              return Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: rides.length,
                    itemBuilder: (context, index) {
                      final ride = rides[index];
                      final minsUntil = ride.departureTime.difference(DateTime.now()).inMinutes;
                      final timeText = minsUntil > 0 ? 'Departs in $minsUntil mins' : 'Departing now';
                      final isMyRide = currentUser != null && ride.driverId == currentUser.uid;

                      return GestureDetector(
                        onTap: () => context.push('/ride-detail', extra: ride),
                        child: _RideCard(ride: ride, timeText: timeText, isMyRide: isMyRide).animate().fadeIn(delay: Duration(milliseconds: 80 * index)),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => context.push('/ask-ride'),
                    child: Container(
                      width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: RideMateTheme.divider)),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.campaign_rounded, color: RideMateTheme.accent, size: 20),
                          SizedBox(width: 8),
                          Text("Can't find a ride? Ask for one!", style: TextStyle(color: RideMateTheme.accent, fontWeight: FontWeight.w600, fontSize: 14, fontFamily: 'Outfit')),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              );
            },
            loading: () => const Center(child: Padding(padding: EdgeInsets.only(top: 40), child: CircularProgressIndicator(color: RideMateTheme.warning))),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 48.0),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: RideMateTheme.elevated, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.directions_bike_outlined, color: RideMateTheme.textSecondary, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('No rides available right now.', style: TextStyle(color: RideMateTheme.textSecondary, fontSize: 15, fontFamily: 'Outfit')),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => context.push('/ask-ride'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(color: RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
                child: const Text('Post a Ride Request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Outfit')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  DRIVER VIEW
  // ─────────────────────────────────────────────
  Widget _buildDriverMap(AsyncValue driverRideAsync, AsyncValue openRequestsAsync) {
    final locationAsync = ref.watch(currentLocationProvider);

    return Stack(
      children: [
        locationAsync.when(
          data: (position) {
            Set<Marker> mapMarkers = {};
            openRequestsAsync.whenData((requests) {
              for (var req in requests) {
                if (req.pickupLat != null && req.pickupLng != null) {
                  double distance = Geolocator.distanceBetween(position.latitude, position.longitude, req.pickupLat!, req.pickupLng!);
                  if (distance <= 2000) {
                    mapMarkers.add(
                        Marker(
                          markerId: MarkerId(req.requestId),
                          position: LatLng(req.pickupLat!, req.pickupLng!),
                          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                          infoWindow: InfoWindow(title: '${req.passengerName.split(' ')[0]} needs a ride', snippet: 'Tap to view & accept', onTap: () => _showPassengerRequestsSheet([req])),
                        )
                    );
                  }
                }
              }
            });

            return GoogleMap(
              initialCameraPosition: CameraPosition(target: LatLng(position.latitude, position.longitude), zoom: 15),
              myLocationEnabled: true, myLocationButtonEnabled: false, zoomControlsEnabled: false, mapToolbarEnabled: false,
              markers: mapMarkers,
              onMapCreated: (controller) { _mapController = controller; controller.setMapStyle(darkMapStyle); },
            ).animate().fadeIn(duration: 800.ms);
          },
          loading: () => const Center(child: CircularProgressIndicator(color: RideMateTheme.warning)),
          error: (e, _) => const Center(child: Text('Please enable GPS', style: TextStyle(color: RideMateTheme.error))),
        ),

        Positioned(
          right: 16, bottom: 200,
          child: GestureDetector(
            onTap: () async {
              if (_mapController != null) {
                final pos = await ref.read(locationServiceProvider).getCurrentPosition();
                _mapController!.animateCamera(CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)));
              }
            },
            child: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))]),
              child: const Icon(Icons.my_location_rounded, color: RideMateTheme.warning, size: 22),
            ),
          ),
        ),

        Positioned(
          bottom: 0, left: 0, right: 0,
          child: driverRideAsync.when(
            data: (activeRide) {
              if (activeRide != null) return _buildActiveTray(activeRide);
              return _buildIdleTray(openRequestsAsync);
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTray(dynamic activeRide) {
    return Container(
      decoration: const BoxDecoration(color: RideMateTheme.textPrimary, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: RideMateTheme.success.withOpacity(0.15), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.radio_button_checked, color: RideMateTheme.success, size: 22)),
              const SizedBox(width: 12),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Ride is Live', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: 'Outfit')), Text('Passenger is waiting', style: TextStyle(fontSize: 12, color: Colors.white54, fontFamily: 'Outfit'))]),
              const Spacer(),
              Container(width: 10, height: 10, decoration: const BoxDecoration(color: RideMateTheme.success, shape: BoxShape.circle)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: RideMateTheme.success, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: () => context.push('/driver-dashboard', extra: activeRide),
              child: const Text('Open Dashboard', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, fontFamily: 'Outfit')),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1.0, duration: 500.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildIdleTray(AsyncValue openRequestsAsync) {
    return Container(
      decoration: const BoxDecoration(color: RideMateTheme.textPrimary, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          openRequestsAsync.when(
            data: (requests) {
              if (requests.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () => _showPassengerRequestsSheet(requests),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(14), border: Border.all(color: RideMateTheme.warning.withOpacity(0.4))),
                  child: Row(
                    children: [
                      const Icon(Icons.radar_rounded, color: RideMateTheme.warning, size: 20).animate(onPlay: (c) => c.repeat()).shimmer(color: RideMateTheme.warning),
                      const SizedBox(width: 10),
                      Expanded(child: Text('${requests.length} students need a ride nearby', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 13, fontFamily: 'Outfit'))),
                      const Icon(Icons.arrow_forward_ios_rounded, color: RideMateTheme.warning, size: 14),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: 0.3),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          Row(
            children: [
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Ready to earn?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: 'Outfit')), Text('Post a ride when you\'re set', style: TextStyle(fontSize: 12, color: Colors.white54, fontFamily: 'Outfit'))]),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: RideMateTheme.success.withOpacity(0.15), borderRadius: BorderRadius.circular(100)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: RideMateTheme.success, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    const Text('Online', style: TextStyle(color: RideMateTheme.success, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => context.push('/offer-ride'),
            child: Container(
              height: 56, decoration: BoxDecoration(color: RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
              child: Row(
                children: [
                  Container(margin: const EdgeInsets.all(6), width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(100)), child: const Icon(Icons.directions_bike_rounded, color: Colors.white, size: 20)),
                  const Expanded(child: Text('Offer a Ride', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, fontFamily: 'Outfit'))),
                  Container(margin: const EdgeInsets.all(6), width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(100)), child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20)),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1.0, duration: 500.ms, curve: Curves.easeOutCubic);
  }
}

class _RideCard extends StatelessWidget {
  final dynamic ride;
  final String timeText;
  final bool isMyRide;

  const _RideCard({required this.ride, required this.timeText, required this.isMyRide});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))]),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(radius: 24, backgroundColor: RideMateTheme.elevated, child: Icon(Icons.person_rounded, color: isMyRide ? RideMateTheme.warning : RideMateTheme.textSecondary, size: 24)),
                  if (isMyRide) Positioned(bottom: 0, right: 0, child: Container(width: 14, height: 14, decoration: BoxDecoration(color: RideMateTheme.warning, shape: BoxShape.circle, border: Border.all(color: RideMateTheme.surface, width: 2)), child: const Icon(Icons.star, color: Colors.white, size: 8))),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ride.destinationAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                    const SizedBox(height: 3),
                    Row(children: [const Icon(Icons.radio_button_checked, size: 11, color: RideMateTheme.textSecondary), const SizedBox(width: 4), Expanded(child: Text(ride.pickupAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')))]),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('₹${ride.fare}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: RideMateTheme.warning, fontFamily: 'Outfit')),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: isMyRide ? RideMateTheme.elevated : RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
                    child: Text(isMyRide ? 'Your Post' : 'Book', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isMyRide ? RideMateTheme.textSecondary : Colors.white, fontFamily: 'Outfit')),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: RideMateTheme.divider, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 13, color: RideMateTheme.success),
              const SizedBox(width: 4),
              Text(timeText, style: const TextStyle(fontSize: 12, color: RideMateTheme.success, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
              const Spacer(),
              const Icon(Icons.person_outline_rounded, size: 13, color: RideMateTheme.textSecondary),
              const SizedBox(width: 4),
              Text(isMyRide ? 'You' : ride.driverName.split(' ')[0], style: const TextStyle(fontSize: 12, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')),
            ],
          ),
        ],
      ),
    );
  }
}