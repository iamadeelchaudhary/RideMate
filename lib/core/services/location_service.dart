import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

// A provider that automatically asks for permission and gets the current location
final currentLocationProvider = FutureProvider.autoDispose<Position>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return await service.getCurrentPosition();
});

class LocationService {
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  // UPDATED: Smarter address formatting to remove Plus Codes
  Future<String> getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        List<String> addressParts = [];

        // Add street if it exists and DOES NOT contain a '+' (Plus Code)
        if (place.street != null && place.street!.isNotEmpty && !place.street!.contains('+')) {
          addressParts.add(place.street!);
        }

        // Add sub-locality (e.g., neighborhood)
        if (place.subLocality != null && place.subLocality!.isNotEmpty && !place.subLocality!.contains('+')) {
          addressParts.add(place.subLocality!);
        }

        // Add locality (e.g., city)
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }

        // Fallback: If everything was empty or a Plus Code, use the district/state
        if (addressParts.isEmpty) {
          if (place.subAdministrativeArea != null) addressParts.add(place.subAdministrativeArea!);
          if (place.administrativeArea != null) addressParts.add(place.administrativeArea!);
        }

        // Join the parts cleanly (e.g., "Gandhi Nagar, Saharanpur")
        // .toSet().toList() removes any duplicate names Google might return
        return addressParts.toSet().toList().join(", ");
      }
      return "Unknown Location";
    } catch (e) {
      return "Unknown Location";
    }
  }
}