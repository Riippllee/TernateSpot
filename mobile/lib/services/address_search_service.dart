
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class AddressSuggestion {
  final String displayName;
  final LatLng location;

  const AddressSuggestion({
    required this.displayName,
    required this.location,
  });
}

class AddressSearchService {
  static int _requestId = 0;

  static Future<List<AddressSuggestion>> searchAddress(
    String query,
  ) async {
    final keyword = query.trim();

    if (keyword.length < 3) {
      return [];
    }

    final currentRequest = ++_requestId;

    try {
      // Debounce agar pencarian tidak dilakukan
      // pada setiap ketikan secara langsung.
      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (currentRequest != _requestId) {
        return [];
      }

      final uri = Uri.https(
        'photon.komoot.io',
        '/api/',
        {
          'q': keyword,
          'limit': '5',
          'lang': 'en',
          'lat': '0.7900',
          'lon': '127.3800',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'TernateSpot/1.0',
        },
      ).timeout(const Duration(seconds: 15));

      if (currentRequest != _requestId) {
        return [];
      }

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        return [];
      }

      final features = data['features'];

      if (features is! List) {
        return [];
      }

      final results = <AddressSuggestion>[];

      for (final feature in features) {
        if (feature is! Map<String, dynamic>) {
          continue;
        }

        final properties = feature['properties'];
        final geometry = feature['geometry'];

        if (properties is! Map<String, dynamic> ||
            geometry is! Map<String, dynamic>) {
          continue;
        }

        final coordinates = geometry['coordinates'];

        if (coordinates is! List || coordinates.length < 2) {
          continue;
        }

        final longitude =
            (coordinates[0] as num).toDouble();

        final latitude =
            (coordinates[1] as num).toDouble();

        if (latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180) {
          continue;
        }

        final parts = <String>[];

        void addPart(dynamic value) {
          if (value == null) return;

          final text = value.toString().trim();

          if (text.isNotEmpty && !parts.contains(text)) {
            parts.add(text);
          }
        }

        addPart(properties['name']);
        addPart(properties['street']);
        addPart(
          properties['district'] ??
              properties['suburb'] ??
              properties['locality'],
        );
        addPart(properties['city']);
        addPart(properties['state']);
        addPart(properties['country']);

        if (parts.isEmpty) continue;

        results.add(
          AddressSuggestion(
            displayName: parts.join(', '),
            location: LatLng(latitude, longitude),
          ),
        );
      }

      return results;
    } catch (_) {
      return [];
    }
  }
}
