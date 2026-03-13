import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/map_style.dart';
import '../../../../shared/models/ride_model.dart';
import '../../data/ride_repository.dart';

class PassengerActiveRideScreen extends ConsumerStatefulWidget {
  final RideModel ride;
  const PassengerActiveRideScreen({super.key, required this.ride});

  @override
  ConsumerState<PassengerActiveRideScreen> createState() => _PassengerActiveRideScreenState();
}

class _PassengerActiveRideScreenState extends ConsumerState<PassengerActiveRideScreen> {
  GoogleMapController? _mapController;

  void _triggerSOS(double? lat, double? lng) async {
    final locationString = (lat != null && lng != null) ? "https://maps.google.com/?q=$lat,$lng" : "Unknown Location";
    final Uri smsUri = Uri.parse("sms:112?body=EMERGENCY SOS! I am a passenger on RideMate and feel unsafe. My live location is: $locationString");

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open SMS app.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIX FOR BUG 2: This ensures passenger sees the 'completed' state and navigates perfectly
    final rideUpdatesAsync = ref.watch(specificRideProvider(widget.ride.rideId));
    final currentRide = rideUpdatesAsync.value ?? widget.ride;

    if (currentRide.status == 'completed') {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/rating', extra: currentRide));
    }

    if (currentRide.status == 'active' && currentRide.driverCurrentLat != null && _mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLng(LatLng(currentRide.driverCurrentLat!, currentRide.driverCurrentLng!)));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Ride', style: TextStyle(fontWeight: FontWeight.bold)),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: RideMateTheme.divider)),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 32, backgroundColor: RideMateTheme.elevated, child: Icon(Icons.two_wheeler_rounded, size: 32, color: RideMateTheme.accent)),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(currentRide.driverName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)), Text('Vehicle: ${currentRide.vehicleType}', style: const TextStyle(color: RideMateTheme.textSecondary))])),
                    const Icon(Icons.phone_rounded, color: RideMateTheme.success, size: 32),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.1),

              const SizedBox(height: 32),

              if (currentRide.status == 'pending_otp') ...[
                const Spacer(),
                const Icon(Icons.vpn_key_rounded, size: 64, color: RideMateTheme.warning).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 24),
                const Text('Driver is arriving!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: RideMateTheme.textPrimary)).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 8),
                const Text('Please share this PIN to start the trip.', style: TextStyle(color: RideMateTheme.textSecondary)).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 32),
                Container(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24), decoration: BoxDecoration(color: RideMateTheme.elevated, borderRadius: BorderRadius.circular(24), border: Border.all(color: RideMateTheme.warning, width: 2)), child: Text(currentRide.otp ?? '000000', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 12.0, color: RideMateTheme.textPrimary))).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
                const Spacer(),
              ]
              else if (currentRide.status == 'active') ...[
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: RideMateTheme.divider)),
                    clipBehavior: Clip.hardEdge,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(currentRide.driverCurrentLat ?? currentRide.pickupLat ?? 0, currentRide.driverCurrentLng ?? currentRide.pickupLng ?? 0),
                        zoom: 16,
                      ),
                      mapToolbarEnabled: false, zoomControlsEnabled: false, myLocationButtonEnabled: false,
                      onMapCreated: (controller) { _mapController = controller; controller.setMapStyle(darkMapStyle); },
                      markers: {
                        if (currentRide.driverCurrentLat != null)
                          Marker(
                            markerId: const MarkerId('driver'),
                            position: LatLng(currentRide.driverCurrentLat!, currentRide.driverCurrentLng!),
                            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                            infoWindow: const InfoWindow(title: 'Your Driver'),
                          ),
                        if (currentRide.destinationLat != null)
                          Marker(
                            markerId: const MarkerId('dest'),
                            position: LatLng(currentRide.destinationLat!, currentRide.destinationLng!),
                            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                          ),
                      },
                    ),
                  ).animate().fadeIn(),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity, height: 64,
                  child: ElevatedButton(
                    onPressed: () => _triggerSOS(currentRide.driverCurrentLat, currentRide.driverCurrentLng),
                    style: ElevatedButton.styleFrom(backgroundColor: RideMateTheme.error.withOpacity(0.1), foregroundColor: RideMateTheme.error, side: const BorderSide(color: RideMateTheme.error, width: 2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.emergency_rounded, size: 28), SizedBox(width: 12), Text('EMERGENCY SOS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2))]),
                  ),
                ).animate().fadeIn().slideY(begin: 0.2),
              ],
            ],
          ),
        ),
      ),
    );
  }
}