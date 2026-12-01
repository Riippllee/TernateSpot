import 'dart:convert';

import 'package:http/http.dart' as http;

class AddressService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org/reverse';

  static const String _userAgent = 'TernateSpot/1.0 (Flutter Application)';

  static Future<String?> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'format': 'jsonv2',
          'lat': latitude.toString(),
          'lon': longitude.toString(),
          'addressdetails': '1',
          'accept-language': 'id',
          'zoom': '18',
        },
      );

      final response = await http
          .get(
            uri,
            headers: {'User-Agent': _userAgent, 'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return null;
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        return null;
      }

      final address = data['address'];

      if (address is! Map<String, dynamic>) {
        return null;
      }

      final parts = <String>[];

      void addPart(dynamic value) {
        if (value == null) return;

        final text = value.toString().trim();

        if (text.isNotEmpty && !parts.contains(text)) {
          parts.add(text);
        }
      }

      // Nama jalan atau kawasan.
      addPart(
        address['road'] ??
            address['pedestrian'] ??
            address['residential'] ??
            address['footway'],
      );

      // Nomor bangunan jika tersedia.
      addPart(address['house_number']);

      // Kelurahan atau desa.
      addPart(
        address['village'] ??
            address['suburb'] ??
            address['neighbourhood'] ??
            address['quarter'],
      );

      // Kecamatan.
      addPart(
        address['city_district'] ?? address['district'] ?? address['county'],
      );

      // Kota atau kabupaten.
      addPart(
        address['city'] ??
            address['town'] ??
            address['municipality'] ??
            address['regency'],
      );

      // Provinsi.
      addPart(address['state']);

      return parts.isEmpty ? null : parts.join(', ');
    } catch (e) {
      return null;
    }
  }
}
