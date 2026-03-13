import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/ride_model.dart';
import '../../../profile/data/user_repository.dart';
import '../../data/ride_repository.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/places_service.dart';
import '../../../../core/services/directions_service.dart';

class OfferRideScreen extends ConsumerStatefulWidget {
  const OfferRideScreen({super.key});

  @override
  ConsumerState<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends ConsumerState<OfferRideScreen> {
  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();

  double _fare = 20.0;
  TimeOfDay _departureTime = TimeOfDay.now();
  bool _isLoading = false;
  bool _isFetchingLocation = false;
  bool _isCalculatingRoute = false;

  Timer? _debounce;
  List<String> _suggestions = [];
  String _activeField = '';

  double? pLat, pLng, dLat, dLng;
  String? _encodedPolyline, _distanceText, _durationText;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      final locService = ref.read(locationServiceProvider);
      final pos = await locService.getCurrentPosition();
      final address = await locService.getAddressFromLatLng(pos);
      if (mounted) {
        setState(() {
          _pickupController.text = address;
          pLat = pos.latitude;
          pLng = pos.longitude;
          _isFetchingLocation = false;
        });
        _calculateRouteIfReady();
      }
    } catch (e) {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _onSearchChanged(String query, String field) {
    setState(() => _activeField = field);
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.isEmpty) {
      setState(() => _suggestions = ['Campus', 'Hostel', 'Library']);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final apiResults = await PlacesService().getAutocompleteSuggestions(query);
        List<String> editableResults = List<String>.from(apiResults);

        final q = query.toLowerCase();
        if ('campus'.contains(q) && !editableResults.contains('Campus')) editableResults.insert(0, 'Campus');
        if ('hostel'.contains(q) && !editableResults.contains('Hostel')) editableResults.insert(0, 'Hostel');
        if ('library'.contains(q) && !editableResults.contains('Library')) editableResults.insert(0, 'Library');

        if (mounted && _activeField == field) setState(() => _suggestions = editableResults);
      } catch (e) {
        if (mounted && _activeField == field) {
          List<String> fallbacks = [];
          final q = query.toLowerCase();
          if ('campus'.contains(q)) fallbacks.add('Campus');
          if ('hostel'.contains(q)) fallbacks.add('Hostel');
          if ('library'.contains(q)) fallbacks.add('Library');
          setState(() => _suggestions = fallbacks);
        }
      }
    });
  }

  Future<void> _selectSuggestion(String suggestion) async {
    final field = _activeField;
    setState(() {
      if (field == 'pickup') _pickupController.text = suggestion;
      else _destinationController.text = suggestion;
      _suggestions = [];
      _activeField = '';
    });
    FocusScope.of(context).unfocus();

    try {
      double lat;
      double lng;

      // LOGIC FIX: Hardcoded precise coordinates bypass the Geocoder!
      if (suggestion == 'Campus') {
        lat = 29.784195;
        lng = 77.281840;
      } else if (suggestion == 'Hostel') {
        // Tiny offset so Directions API can draw a route from Campus to Hostel
        lat = 29.785000;
        lng = 77.281000;
      } else if (suggestion == 'Library') {
        lat = 29.783000;
        lng = 77.282500;
      } else {
        // Resolve real places if they didn't tap a hardcoded shortcut
        List<Location> locs = await locationFromAddress(suggestion);
        if (locs.isNotEmpty) {
          lat = locs.first.latitude;
          lng = locs.first.longitude;
        } else {
          return;
        }
      }

      if (field == 'pickup') { pLat = lat; pLng = lng; }
      else { dLat = lat; dLng = lng; }

      _calculateRouteIfReady();

    } catch (e) { debugPrint('Geocode error: $e'); }
  }

  Future<void> _calculateRouteIfReady() async {
    if (pLat != null && pLng != null && dLat != null && dLng != null) {
      setState(() => _isCalculatingRoute = true);
      final dir = await DirectionsService().getDirections(
          originLat: pLat!, originLng: pLng!, destLat: dLat!, destLng: dLng!);
      if (dir != null && mounted) {
        setState(() {
          _encodedPolyline = dir['encodedPolyline'];
          _distanceText = dir['distanceText'];
          _durationText = dir['durationText'];
          double distanceKm = dir['distanceValue'] / 1000;
          _fare = (10.0 + distanceKm * 3.0).clamp(10.0, 100.0).roundToDouble();
          _isCalculatingRoute = false;
        });
      } else {
        if (mounted) setState(() => _isCalculatingRoute = false);
      }
    }
  }

  void _postRide() async {
    if (pLat == null || dLat == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Please select valid locations from the suggestions.'),
        backgroundColor: RideMateTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final userProfile = await ref.read(userProfileProvider.future);
      if (userProfile == null) throw Exception("User profile not found");
      final now = DateTime.now();
      final dep = DateTime(now.year, now.month, now.day, _departureTime.hour, _departureTime.minute);
      final finalDep = dep.isBefore(now) ? dep.add(const Duration(days: 1)) : dep;
      final rideId = FirebaseFirestore.instance.collection('rides').doc().id;
      final newRide = RideModel(
        rideId: rideId,
        driverId: userProfile.uid,
        driverName: userProfile.name ?? 'Campus Driver',
        driverPhotoUrl: userProfile.profilePhotoUrl,
        pickupAddress: _pickupController.text.trim(),
        destinationAddress: _destinationController.text.trim(),
        pickupLat: pLat, pickupLng: pLng, destinationLat: dLat, destinationLng: dLng,
        encodedPolyline: _encodedPolyline, distanceText: _distanceText, durationText: _durationText,
        departureTime: finalDep,
        fare: _fare.toInt(),
        status: 'available',
        vehicleType: userProfile.vehicle?.type ?? 'Bike',
        createdAt: DateTime.now(),
      );
      await ref.read(rideRepositoryProvider).createRide(newRide);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Ride posted successfully!'),
          backgroundColor: RideMateTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context, initialTime: _departureTime,
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFFF59E0B), surface: Colors.white)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _departureTime = picked);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      decoration: BoxDecoration(
                        color: RideMateTheme.surface,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: RideMateTheme.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Offer a Ride', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: RideMateTheme.textPrimary, fontFamily: 'Outfit', letterSpacing: -0.3)),
                        Text('Set your route and fare', style: TextStyle(fontSize: 12, color: RideMateTheme.textSecondary, fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RouteInputCard(
                      pickupController: _pickupController,
                      destinationController: _destinationController,
                      activeField: _activeField,
                      suggestions: _suggestions,
                      isFetchingLocation: _isFetchingLocation,
                      onPickupChanged: (v) => _onSearchChanged(v, 'pickup'),
                      onDestChanged: (v) => _onSearchChanged(v, 'destination'),
                      onSuggestionTap: _selectSuggestion,
                      onGpsTap: _fetchCurrentLocation,
                    ).animate().fadeIn().slideY(begin: 0.06),

                    const SizedBox(height: 16),

                    if (_isCalculatingRoute)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: RideMateTheme.warning, strokeWidth: 2)),
                          const SizedBox(width: 10),
                          const Text('Calculating route...', style: TextStyle(color: RideMateTheme.textSecondary, fontFamily: 'Outfit', fontSize: 13)),
                        ]),
                      )
                    else if (_distanceText != null)
                      _RouteInfoChips(
                        distanceText: _distanceText!,
                        durationText: _durationText!,
                      ).animate().fadeIn().scale(curve: Curves.easeOutBack),

                    const SizedBox(height: 24),

                    _SectionLabel(label: 'Departure Time', icon: Icons.access_time_rounded),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                        decoration: BoxDecoration(
                          color: RideMateTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          children: [
                            Text(_departureTime.format(context),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.10), borderRadius: BorderRadius.circular(100)),
                              child: const Text('Change', style: TextStyle(color: RideMateTheme.warning, fontWeight: FontWeight.w600, fontSize: 12, fontFamily: 'Outfit')),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 100.ms),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        const _SectionLabel(label: 'Set Fare (per seat)', icon: Icons.currency_rupee_rounded),
                        const Spacer(),
                        Text('₹${_fare.toInt()}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: RideMateTheme.warning, fontFamily: 'Outfit')),
                      ],
                    ),
                    if (_distanceText != null) ...[
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.auto_awesome_rounded, size: 13, color: RideMateTheme.success),
                        const SizedBox(width: 5),
                        const Text('Auto-suggested based on distance', style: TextStyle(fontSize: 12, color: RideMateTheme.success, fontFamily: 'Outfit')),
                      ]),
                    ],
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: RideMateTheme.warning,
                        inactiveTrackColor: RideMateTheme.divider,
                        thumbColor: RideMateTheme.warning,
                        overlayColor: RideMateTheme.warning.withOpacity(0.12),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _fare, min: 10, max: 100, divisions: 18,
                        onChanged: (v) => setState(() => _fare = v),
                      ),
                    ).animate().fadeIn(delay: 150.ms),
                  ],
                ),
              ),
            ),

            _BottomTray(
              isLoading: _isLoading,
              label: 'Post Ride',
              icon: Icons.directions_bike_rounded,
              infoTitle: 'Ready to offer a ride?',
              infoSub: 'Students nearby will see your post',
              onTap: _postRide,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SectionLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.10), borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, color: RideMateTheme.warning, size: 15),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: RideMateTheme.textPrimary, fontFamily: 'Outfit')),
      ],
    );
  }
}

class _RouteInputCard extends StatelessWidget {
  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final String activeField;
  final List<String> suggestions;
  final bool isFetchingLocation;
  final ValueChanged<String> onPickupChanged;
  final ValueChanged<String> onDestChanged;
  final ValueChanged<String> onSuggestionTap;
  final VoidCallback onGpsTap;
  final String pickupHint;
  final String destHint;

  const _RouteInputCard({
    required this.pickupController,
    required this.destinationController,
    required this.activeField,
    required this.suggestions,
    required this.isFetchingLocation,
    required this.onPickupChanged,
    required this.onDestChanged,
    required this.onSuggestionTap,
    required this.onGpsTap,
    this.pickupHint = 'Exact Pickup Location',
    this.destHint = 'Exact Destination',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RideMateTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                const Icon(Icons.radio_button_checked, color: RideMateTheme.accent, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: pickupController,
                    onChanged: onPickupChanged,
                    onTap: () => onPickupChanged(pickupController.text),
                    style: const TextStyle(fontSize: 14, fontFamily: 'Outfit', color: RideMateTheme.textPrimary, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: pickupHint,
                      hintStyle: const TextStyle(color: RideMateTheme.textSecondary, fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w400),
                      border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                      filled: false, contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                isFetchingLocation
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: RideMateTheme.warning))
                    : GestureDetector(
                  onTap: onGpsTap,
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.10), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.gps_fixed_rounded, color: RideMateTheme.warning, size: 16),
                  ),
                ),
              ],
            ),
          ),
          if (activeField == 'pickup' && suggestions.isNotEmpty)
            _SuggestionsDropdown(suggestions: suggestions, onTap: onSuggestionTap),
          Padding(
            padding: const EdgeInsets.only(left: 22, right: 22),
            child: Row(
              children: [
                Container(width: 2, height: 14, color: RideMateTheme.divider),
                const SizedBox(width: 12),
                Expanded(child: Divider(color: RideMateTheme.divider.withOpacity(0.5), height: 1)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: RideMateTheme.success, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: destinationController,
                    onChanged: onDestChanged,
                    onTap: () => onDestChanged(destinationController.text),
                    style: const TextStyle(fontSize: 14, fontFamily: 'Outfit', color: RideMateTheme.textPrimary, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: destHint,
                      hintStyle: const TextStyle(color: RideMateTheme.textSecondary, fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w400),
                      border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                      filled: false, contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (activeField == 'destination' && suggestions.isNotEmpty)
            _SuggestionsDropdown(suggestions: suggestions, onTap: onSuggestionTap),
        ],
      ),
    );
  }
}

class _SuggestionsDropdown extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onTap;
  const _SuggestionsDropdown({required this.suggestions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: RideMateTheme.elevated,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      constraints: const BoxConstraints(maxHeight: 200),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const Divider(color: RideMateTheme.divider, height: 1),
        itemBuilder: (context, i) {
          final isQuickPick = ['Campus', 'Hostel', 'Library'].contains(suggestions[i]);
          return ListTile(
            dense: true,
            leading: Icon(
                isQuickPick ? Icons.flash_on_rounded : Icons.location_on_rounded,
                color: isQuickPick ? RideMateTheme.warning : RideMateTheme.textSecondary,
                size: 16
            ),
            title: Text(suggestions[i], style: TextStyle(
                color: isQuickPick ? RideMateTheme.warning : RideMateTheme.textPrimary,
                fontSize: 13,
                fontWeight: isQuickPick ? FontWeight.w700 : FontWeight.w500,
                fontFamily: 'Outfit'
            )),
            onTap: () => onTap(suggestions[i]),
          );
        },
      ),
    ).animate().fadeIn(duration: 150.ms).slideY(begin: -0.08);
  }
}

class _RouteInfoChips extends StatelessWidget {
  final String distanceText;
  final String durationText;
  const _RouteInfoChips({required this.distanceText, required this.durationText});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _InfoChip(icon: Icons.route_rounded, value: distanceText, color: RideMateTheme.accent),
        const SizedBox(width: 10),
        _InfoChip(icon: Icons.timer_rounded, value: durationText, color: RideMateTheme.success),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _InfoChip({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 13, fontFamily: 'Outfit')),
        ],
      ),
    );
  }
}

class _BottomTray extends StatelessWidget {
  final bool isLoading;
  final String label;
  final IconData icon;
  final String infoTitle;
  final String infoSub;
  final VoidCallback onTap;

  const _BottomTray({required this.isLoading, required this.label, required this.icon, required this.infoTitle, required this.infoSub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: RideMateTheme.textPrimary, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: RideMateTheme.warning.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: RideMateTheme.warning, size: 20)),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(infoTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Outfit')), Text(infoSub, style: const TextStyle(color: Colors.white38, fontSize: 12, fontFamily: 'Outfit'))]),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: isLoading ? null : onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 56,
              decoration: BoxDecoration(color: isLoading ? RideMateTheme.warning.withOpacity(0.6) : RideMateTheme.warning, borderRadius: BorderRadius.circular(100)),
              child: isLoading
                  ? const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
                  : Row(
                children: [
                  Container(margin: const EdgeInsets.all(6), width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(100)), child: Icon(icon, color: Colors.white, size: 20)),
                  Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, fontFamily: 'Outfit'))),
                  Container(margin: const EdgeInsets.all(6), width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(100)), child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}