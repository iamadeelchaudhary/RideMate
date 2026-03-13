import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/ride_model.dart';
import '../../data/ride_repository.dart';

class DriverActiveRideScreen extends ConsumerStatefulWidget {
  final RideModel ride;
  const DriverActiveRideScreen({super.key, required this.ride});

  @override
  ConsumerState<DriverActiveRideScreen> createState() => _DriverActiveRideScreenState();
}

class _DriverActiveRideScreenState extends ConsumerState<DriverActiveRideScreen> {
  bool _otpError = false;
  StreamSubscription<Position>? _positionStream;

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  void _startLiveTracking(String rideId) {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((Position position) {
      ref.read(rideRepositoryProvider).updateDriverLocation(rideId, position.latitude, position.longitude);
    });
  }

  void _triggerSOS(double? lat, double? lng) async {
    final locationString = (lat != null && lng != null) ? "https://maps.google.com/?q=$lat,$lng" : "Unknown Location";
    final Uri smsUri = Uri.parse("sms:112?body=EMERGENCY SOS! I am a driver on RideMate and feel unsafe. My live location is: $locationString");

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open SMS app.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIX FOR BUG 2: Using specificRideProvider so the stream survives the 'completed' state!
    final rideUpdatesAsync = ref.watch(specificRideProvider(widget.ride.rideId));
    final currentRide = rideUpdatesAsync.value ?? widget.ride;
    final incomingRequestsAsync = ref.watch(incomingRequestsProvider(currentRide.rideId));

    if (currentRide.status == 'completed') {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/rating', extra: currentRide));
    }

    if (currentRide.status == 'active' && _positionStream == null) {
      _startLiveTracking(currentRide.rideId);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
        actions: [
          if (currentRide.status == 'pending_otp' || currentRide.status == 'active')
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline_rounded, color: RideMateTheme.accent),
              onPressed: () => context.push('/chat/${currentRide.rideId}'),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: RideMateTheme.divider)),
                child: Column(
                  children: [
                    Row(children: [const Icon(Icons.my_location_rounded, color: RideMateTheme.accent), const SizedBox(width: 16), Expanded(child: Text(currentRide.pickupAddress, style: const TextStyle(fontSize: 16, color: RideMateTheme.textPrimary)))]),
                    Container(height: 20, width: 2, margin: const EdgeInsets.only(left: 11, top: 4, bottom: 4), color: RideMateTheme.divider, alignment: Alignment.centerLeft),
                    Row(children: [const Icon(Icons.location_on_rounded, color: RideMateTheme.success), const SizedBox(width: 16), Expanded(child: Text(currentRide.destinationAddress, style: const TextStyle(fontSize: 16, color: RideMateTheme.textPrimary)))]),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.1),

              const SizedBox(height: 32),

              if (currentRide.status == 'available') ...[
                const Text('Incoming Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 16),
                Expanded(
                  child: incomingRequestsAsync.when(
                    data: (requests) {
                      if (requests.isEmpty) {
                        return Center(
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.radar_rounded, size: 64, color: RideMateTheme.divider).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                                  const SizedBox(height: 16),
                                  const Text('Waiting for passengers...', style: TextStyle(color: RideMateTheme.textSecondary)),
                                  const SizedBox(height: 32),
                                  // FIX FOR BUG 1: Appended seamlessly below the empty state
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      await ref.read(rideRepositoryProvider).deleteRide(currentRide.rideId);
                                      if (context.mounted) context.go('/home'); // Sends driver straight back to map!
                                    },
                                    icon: const Icon(Icons.close_rounded, size: 18),
                                    label: const Text('Cancel Ride Post'),
                                    style: OutlinedButton.styleFrom(
                                        foregroundColor: RideMateTheme.error,
                                        side: const BorderSide(color: RideMateTheme.error),
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    ),
                                  )
                                ]
                            )
                        ).animate().fadeIn();
                      }
                      return ListView.builder(
                        itemCount: requests.length, itemBuilder: (context, index) {
                        final req = requests[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: RideMateTheme.elevated, borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            children: [
                              Row(children: [CircleAvatar(radius: 24, backgroundColor: RideMateTheme.surface, backgroundImage: req.passengerPhotoUrl != null ? CachedNetworkImageProvider(req.passengerPhotoUrl!) : null, child: req.passengerPhotoUrl == null ? const Icon(Icons.person) : null), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(req.passengerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)), Row(children: [const Icon(Icons.star_rounded, color: RideMateTheme.warning, size: 14), Text(' ${req.passengerRating}', style: const TextStyle(color: RideMateTheme.textSecondary, fontSize: 12))])]))]),
                              const SizedBox(height: 16),
                              Row(children: [Expanded(child: OutlinedButton(onPressed: () => ref.read(rideRepositoryProvider).declineRequest(req.requestId), style: OutlinedButton.styleFrom(side: const BorderSide(color: RideMateTheme.error), foregroundColor: RideMateTheme.error), child: const Text('Decline'))), const SizedBox(width: 16), Expanded(child: ElevatedButton(onPressed: () => ref.read(rideRepositoryProvider).acceptRequest(rideId: currentRide.rideId, request: req), style: ElevatedButton.styleFrom(backgroundColor: RideMateTheme.success), child: const Text('Accept')))]),
                            ],
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX(begin: 0.1);
                      },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()), error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                ),
              ]
              else if (currentRide.status == 'pending_otp') ...[
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_rounded, size: 64, color: RideMateTheme.accent).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                        const SizedBox(height: 24),
                        Text('Meet ${currentRide.passengerName?.split(' ')[0]}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)).animate().fadeIn(delay: 200.ms),
                        const SizedBox(height: 8),
                        const Text('Enter the PIN shown on their app to start.', style: TextStyle(fontSize: 16, color: RideMateTheme.textSecondary)).animate().fadeIn(delay: 300.ms),
                        const SizedBox(height: 48),
                        Pinput(
                          length: 6, autofocus: true,
                          defaultPinTheme: PinTheme(width: 50, height: 60, textStyle: const TextStyle(fontSize: 24, color: RideMateTheme.textPrimary, fontWeight: FontWeight.bold), decoration: BoxDecoration(color: RideMateTheme.surface, border: Border.all(color: _otpError ? RideMateTheme.error : RideMateTheme.divider), borderRadius: BorderRadius.circular(12))),
                          onCompleted: (pin) {
                            if (pin == currentRide.otp) {
                              setState(() => _otpError = false);
                              ref.read(rideRepositoryProvider).startRide(currentRide.rideId);
                            } else setState(() => _otpError = true);
                          },
                        ).animate(target: _otpError ? 1 : 0).shake(hz: 4, curve: Curves.easeInOutCubic, duration: 400.ms),
                        if (_otpError) const Padding(padding: EdgeInsets.only(top: 16.0), child: Text('Incorrect PIN', style: TextStyle(color: RideMateTheme.error, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                )
              ]
              else if (currentRide.status == 'active') ...[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.sensors_rounded, size: 80, color: RideMateTheme.success).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 2.seconds),
                        const SizedBox(height: 24),
                        const Text('Live Tracking Active', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)).animate().fadeIn(),
                        const SizedBox(height: 8),
                        const Text('Your passenger can see your live location.', style: TextStyle(fontSize: 16, color: RideMateTheme.textSecondary)).animate().fadeIn(),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity, height: 56,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.emergency_rounded), label: const Text('EMERGENCY SOS'),
                            onPressed: () => _triggerSOS(currentRide.driverCurrentLat, currentRide.driverCurrentLng),
                            style: OutlinedButton.styleFrom(foregroundColor: RideMateTheme.error, side: const BorderSide(color: RideMateTheme.error)),
                          ),
                        ).animate().fadeIn().slideY(begin: 0.2),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity, height: 64,
                          child: ElevatedButton(
                            onPressed: () {
                              _positionStream?.cancel();
                              // FIX FOR BUG 2: Updating to 'completed' will trigger stream to navigate instantly!
                              ref.read(rideRepositoryProvider).completeRide(currentRide.rideId);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: RideMateTheme.success),
                            child: const Text('End Trip & Collect Cash', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ).animate().fadeIn().slideY(begin: 0.2),
                      ],
                    ),
                  ),
                ]
            ],
          ),
        ),
      ),
    );
  }
}