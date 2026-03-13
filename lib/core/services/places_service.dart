import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class PlacesService {
  Future<List<String>> getAutocompleteSuggestions(String query) async {
    if (query.isEmpty) return [];

    // FIX 1: URL Encode the query so spaces don't break the HTTP request!
    final encodedQuery = Uri.encodeComponent(query);

    final url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$encodedQuery&key=${ApiConstants.googleMapsApiKey}&components=country:in';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          final predictions = data['predictions'] as List;
          return predictions.map((p) => p['description'] as String).toList();
        } else {
          // FIX 2: Print the exact Google error to your terminal (e.g., REQUEST_DENIED)
          print('Google API Error: ${data['status']} - ${data['error_message']}');
        }
      }
    } catch (e) {
      print('PlacesService Exception: $e');
    }

    return [];
  }
}