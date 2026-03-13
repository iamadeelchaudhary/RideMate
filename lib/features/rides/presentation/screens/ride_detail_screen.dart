import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/map_style.dart';
import '../../../../shared/models/ride_model.dart';
import '../../../../shared/models/request_model.dart';
import '../../../profile/data/user_repository.dart';
import '../../data/ride_repository.dart';
import 'package:intl/intl.dart';

final requestStatusProvider = StreamProvider.family.autoDispose<String?, String>((ref, rideId) {
  final user = ref.watch(userProfileProvider).value;
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('rideRequests')
      .where('rideId', isEqualTo: rideId)
      .where('passengerId', isEqualTo: user.uid)
      .snapshots()
      .map((snapshot) {
    if (snapshot.docs.isEmpty) return null;
    final docs = snapshot.docs.toList();
    docs.sort((a, b) => (b['requestedAt'] as Timestamp).compareTo(a['requestedAt'] as Timestamp));
    return docs.first['status'] as String?;
  });
});

class RideDetailScreen extends ConsumerStatefulWidget {
  final RideModel ride;
  const RideDetailScreen({super.key, required this.ride});

  @override
  ConsumerState<RideDetailScreen> createState() => _RideDetailScreenState();
}

class _RideDetailScreenState extends ConsumerState<RideDetailScreen> {
  bool _isLoading = false;

  void _sendRequest() async {
    setState(() => _isLoading = true);
    try {
      final userProfile = await ref.read(userProfileProvider.future);
      if (userProfile == null) throw Exception("User profile not found");
      final requestId = FirebaseFirestore.instance.collection('rideRequests').doc().id;
      final request = RequestModel(
        requestId: requestId,
        rideId: widget.ride.rideId,
        passengerId: userProfile.uid,
        passengerName: userProfile.name ?? 'Student',
        passengerPhotoUrl: userProfile.profilePhotoUrl,
        passengerRating: userProfile.rating,
        status: 'pending',
        requestedAt: DateTime.now(),
      );
      await ref.read(rideRepositoryProvider).requestRide(request);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Request sent to driver!'),
          backgroundColor: RideMateTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: RideMateTheme.error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // LOGIC FIX: Cancel Request Function
  void _cancelRequest() async {
    setState(() => _isLoading = true);
    try {
      final user = await ref.read(userProfileProvider.future);
      if (user != null) {
        await ref.read(rideRepositoryProvider).cancelDirectRequest(widget.ride.rideId, user.uid);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Ride request cancelled.'),
            backgroundColor: RideMateTheme.textSecondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;
    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;
      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;
    for (LatLng ll in list) {
      if (x0 == null) { x0 = x1 = ll.latitude; y0 = y1 = ll.longitude; }
      else {
        if (ll.latitude > x1!) x1 = ll.latitude;
        if (ll.latitude < x0) x0 = ll.latitude;
        if (ll.longitude > y1!) y1 = ll.longitude;
        if (ll.longitude < y0!) y0 = ll.longitude;
      }
    }
    return LatLngBounds(northeast: LatLng(x1!, y1!), southwest: LatLng(x0!, y0!));
  }

  @override
  Widget build(BuildContext context) {
    final requestStatusAsync = ref.watch(requestStatusProvider(widget.ride.rideId));
    final requestStatus = requestStatusAsync.value;

    final hasRequested = requestStatus == 'pending';

    ref.listen<AsyncValue<String?>>(requestStatusProvider(widget.ride.rideId), (previous, next) {
      if (next.value == 'declined' && previous?.value == 'pending') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('The driver has declined your request.'),
          backgroundColor: RideMateTheme.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    });

    final bool hasCoords = widget.ride.pickupLat != null && widget.ride.destinationLat != null;
    List<LatLng> polylineCoords = [];
    if (widget.ride.encodedPolyline != null) {
      polylineCoords = _decodePolyline(widget.ride.encodedPolyline!);
    }

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(13), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))]),
                      child: const Icon(Icons.arrow_back_rounded, color: RideMateTheme.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(child: Text('Ride Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: RideMateTheme.textPrimary, fontFamily: 'Outfit', letterSpacing: -0.3))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
                    child: Text('₹${widget.ride.fare}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, fontFamily: 'Outfit')),
                  ),
                ],
              ),
            ).animate().fadeIn().slideX(begin: -0.05),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))]),
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 30, backgroundColor: RideMateTheme.elevated,
                                backgroundImage: widget.ride.driverPhotoUrl != null ? CachedNetworkImageProvider(widget.ride.driverPhotoUrl!) : null,
                                child: widget.ride.driverPhotoUrl == null ? const Icon(Icons.person_rounded, size: 30, color: RideMateTheme.textSecondary) : null,
                              ),
                              Positioned(
                                bottom: 0, right: 0,
                                child: Container(
                                  width: 18, height: 18,
                                  decoration: BoxDecoration(color: RideMateTheme.warning, shape: BoxShape.circle, border: Border.all(color: RideMateTheme.surface, width: 2)),
                                  child: const Icon(Icons.star_rounded, color: Colors.white, size: 10),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.ride.driverName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded, color: RideMateTheme.warning, size: 14),
                                    const SizedBox(width: 3),
                                    const Text('4.8', style: TextStyle(fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontSize: 13, fontFamily: 'Outfit')),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(color: RideMateTheme.success.withOpacity(0.12), borderRadius: BorderRadius.circular(100)),
                                      child: const Text('Verified', style: TextStyle(fontSize: 10, color: RideMateTheme.success, fontWeight: FontWeight.w700, fontFamily: 'Outfit')),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Row(children: [const Icon(Icons.two_wheeler_rounded, size: 13, color: RideMateTheme.textSecondary), const SizedBox(width: 4), Text(widget.ride.vehicleType, style: const TextStyle(fontSize: 12, color: RideMateTheme.textSecondary, fontFamily: 'Outfit'))]),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.06),

                    const SizedBox(height: 16),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 200,
                        child: hasCoords
                            ? GoogleMap(
                          initialCameraPosition: CameraPosition(target: LatLng(widget.ride.pickupLat!, widget.ride.pickupLng!), zoom: 12),
                          mapToolbarEnabled: false, zoomControlsEnabled: false, myLocationButtonEnabled: false,
                          onMapCreated: (controller) {
                            controller.setMapStyle(darkMapStyle);
                            if (polylineCoords.isNotEmpty) {
                              Future.delayed(const Duration(milliseconds: 500), () {
                                controller.animateCamera(CameraUpdate.newLatLngBounds(_boundsFromLatLngList(polylineCoords), 40));
                              });
                            }
                          },
                          markers: {
                            Marker(markerId: const MarkerId('pickup'), position: LatLng(widget.ride.pickupLat!, widget.ride.pickupLng!), icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure)),
                            Marker(markerId: const MarkerId('dest'), position: LatLng(widget.ride.destinationLat!, widget.ride.destinationLng!), icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange)),
                          },
                          polylines: {if (polylineCoords.isNotEmpty) Polyline(polylineId: const PolylineId('route'), points: polylineCoords, color: RideMateTheme.warning, width: 5, jointType: JointType.round)},
                        )
                            : Container(color: RideMateTheme.elevated, child: const Center(child: Text('Map preview not available', style: TextStyle(color: RideMateTheme.textSecondary, fontFamily: 'Outfit')))),
                      ),
                    ).animate().fadeIn(delay: 200.ms),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: [
                          Row(children: [const Icon(Icons.radio_button_checked, size: 14, color: RideMateTheme.accent), const SizedBox(width: 10), Expanded(child: Text(widget.ride.pickupAddress, style: const TextStyle(color: RideMateTheme.textPrimary, fontSize: 13, fontFamily: 'Outfit')))]),
                          Padding(padding: const EdgeInsets.only(left: 5), child: Container(width: 2, height: 12, color: RideMateTheme.divider)),
                          Row(children: [const Icon(Icons.location_on_rounded, size: 14, color: RideMateTheme.success), const SizedBox(width: 10), Expanded(child: Text(widget.ride.destinationAddress, style: const TextStyle(color: RideMateTheme.textPrimary, fontSize: 13, fontFamily: 'Outfit')))]),
                        ],
                      ),
                    ).animate().fadeIn(delay: 250.ms),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: RideMateTheme.surface, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))]),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('Departure', style: TextStyle(color: RideMateTheme.textSecondary, fontSize: 11, fontFamily: 'Outfit')), const SizedBox(height: 6),
                              Text(DateFormat('h:mm a').format(widget.ride.departureTime), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                              Text(DateFormat('MMM dd').format(widget.ride.departureTime), style: const TextStyle(fontSize: 11, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')),
                            ]),
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (widget.ride.distanceText != null)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: RideMateTheme.warning.withOpacity(0.2))),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                const Text('Distance', style: TextStyle(color: RideMateTheme.textSecondary, fontSize: 11, fontFamily: 'Outfit')), const SizedBox(height: 6),
                                Text(widget.ride.distanceText!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: RideMateTheme.warning, fontFamily: 'Outfit')),
                                Text(widget.ride.durationText ?? '', style: const TextStyle(fontSize: 11, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')),
                              ]),
                            ),
                          ),
                      ],
                    ).animate().fadeIn(delay: 300.ms),

                    const SizedBox(height: 8),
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
                      Container(width: 40, height: 40, decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.currency_rupee_rounded, color: RideMateTheme.warning, size: 20)),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('₹${widget.ride.fare} per seat', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Outfit')), const Text('Cash payment to driver', style: TextStyle(color: Colors.white38, fontSize: 12, fontFamily: 'Outfit'))]),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // LOGIC FIX: Elegantly morphs into a red cancellation button if requested!
                  GestureDetector(
                    onTap: _isLoading ? null : (hasRequested ? _cancelRequest : _sendRequest),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 56,
                      decoration: BoxDecoration(
                        color: hasRequested
                            ? RideMateTheme.error.withOpacity(0.1)
                            : _isLoading
                            ? RideMateTheme.warning.withOpacity(0.6)
                            : RideMateTheme.warning,
                        borderRadius: BorderRadius.circular(100),
                        border: hasRequested ? Border.all(color: RideMateTheme.error.withOpacity(0.5)) : null,
                      ),
                      child: _isLoading
                          ? const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
                          : Row(
                        children: [
                          Container(
                              margin: const EdgeInsets.all(6), width: 44, height: 44,
                              decoration: BoxDecoration(color: hasRequested ? RideMateTheme.error.withOpacity(0.2) : Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(100)),
                              child: Icon(hasRequested ? Icons.close_rounded : Icons.directions_bike_rounded, color: hasRequested ? RideMateTheme.error : Colors.white, size: 20)),
                          Expanded(
                              child: Text(hasRequested ? 'Cancel Request' : 'Request This Ride', textAlign: TextAlign.center,
                                  style: TextStyle(color: hasRequested ? RideMateTheme.error : Colors.white, fontWeight: FontWeight.w700, fontSize: 16, fontFamily: 'Outfit'))),
                          Container(
                              margin: const EdgeInsets.all(6), width: 44, height: 44,
                              decoration: BoxDecoration(color: hasRequested ? RideMateTheme.error.withOpacity(0.2) : Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(100)),
                              child: Icon(hasRequested ? Icons.close_rounded : Icons.arrow_forward_rounded, color: hasRequested ? RideMateTheme.error : Colors.white, size: 20)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
          ],
        ),
      ),
    );
  }
}