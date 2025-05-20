import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationService {
  static const String _accessToken = 'pk.eyJ1IjoicmF2ZW5rYXBlIiwiYSI6ImNtYXc1eWJ0bTA5emEybHNlYWpzMTRpYWoifQ.xOz_kyZSx6hZErhnMZ6Jyw';
  static const String _baseUrl = 'https://api.mapbox.com/geocoding/v5/mapbox.places';

  static Future<List<Map<String, dynamic>>> searchLocations(String query) async {
    if (query.isEmpty) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$query.json?access_token=$_accessToken&types=poi,place,locality,neighborhood,address,postcode&limit=5&language=en'),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> features = data['features'];
        
        return features.map((feature) {
          final Map<String, dynamic> properties = feature['properties'];
          final List<dynamic> context = feature['context'] ?? [];
          
          String displayName = feature['place_name'] ?? '';
          
          if (properties['category'] != null) {
            displayName = '${properties['name']} (${properties['category']})';
          }

          return {
            'displayName': displayName,
            'lat': feature['center'][1],
            'lon': feature['center'][0],
            'placeName': feature['place_name'],
            'type': feature['place_type'][0],
          };
        }).toList();
      }
    } catch (e) {
      print('Error searching locations: $e');
    }
    return [];
  }
}

class PlaceSuggestion {
  final String placeId;
  final String description;
  
  PlaceSuggestion({
    required this.placeId,
    required this.description,
  });
}

class PlaceDetails {
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  
  PlaceDetails({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });
} 