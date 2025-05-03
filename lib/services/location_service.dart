import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationService {
  // Wala pang autocomplete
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