import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class DirectionsService {
  Future<Map<String, dynamic>?> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    // Call the Google Maps Directions API (mode=driving for 2-wheelers/cars)
    final url = 'https://maps.googleapis.com/maps/api/directions/json?origin=$originLat,$originLng&destination=$destLat,$destLng&mode=driving&key=${ApiConstants.googleMapsApiKey}';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];

          return {
            'encodedPolyline': route['overview_polyline']['points'], // The shape of the road
            'distanceText': leg['distance']['text'], // e.g., "5.2 km"
            'distanceValue': leg['distance']['value'], // in meters
            'durationText': leg['duration']['text'], // e.g., "15 mins"
            'durationValue': leg['duration']['value'], // in seconds
          };
        }
      }
    } catch (e) {
      print('Directions Error: $e');
    }
    return null;
  }
}