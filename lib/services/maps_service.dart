import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Service d'interaction avec les APIs Geoapify.
/// La clé ORS est conservée à titre informatif (éventuel fallback futur) mais
/// toutes les opérations courantes utilisent Geoapify.
class MapsService {
  MapsService()
      : _geoapifyApiKey =
            dotenv.env['GEOAPIFY_API_KEY']?.trim().isNotEmpty == true
                ? dotenv.env['GEOAPIFY_API_KEY']!.trim()
                : _geoapifyDefaultKey,
        _orsApiKey = dotenv.env['ORS_API_KEY'];

  static const String _geoBaseUrl = 'https://api.geoapify.com/v1';
  static const String _geoapifyDefaultKey =
      '7930146f73f54f3595fdbf3fde8643e2'; // clé fournie par l'utilisateur

  final String _geoapifyApiKey;
  final String? _orsApiKey; // conservé pour référence seulement

  Future<List<double>> _getCoordinates(String address) async {
    final uri = _buildGeoUri(
      '/geocode/search',
      {
        'text': address,
        'lang': 'fr',
        'limit': '1',
      },
    );

    final data = await _getJson(uri);
    final features = data['features'] as List<dynamic>? ?? [];
    if (features.isEmpty) {
      throw Exception("Adresse non trouvée : $address");
    }
    final coords =
        (features.first['geometry']?['coordinates'] as List<dynamic>?) ?? [];
    if (coords.length < 2) {
      throw Exception("Coordonnées manquantes pour l'adresse : $address");
    }
    final lon = (coords[0] as num).toDouble();
    final lat = (coords[1] as num).toDouble();
    return [lon, lat];
  }

  Future<int> getTravelTime(String origin, String destination) async {
    final originCoords = await _getCoordinates(origin);
    final destCoords = await _getCoordinates(destination);

    final uri = _buildGeoUri(
      '/routing',
      {
        'waypoints':
            '${originCoords[1]},${originCoords[0]}|${destCoords[1]},${destCoords[0]}',
        'mode': 'drive',
        'details': 'duration',
        'units': 'metric',
      },
    );

    final data = await _getJson(uri);
    final features = data['features'] as List<dynamic>? ?? [];
    if (features.isEmpty) {
      print('Geoapify routing: aucune feature pour $origin -> $destination : $data');
      throw Exception("Impossible de calculer l'itinéraire.");
    }
    final props = features.first['properties'] as Map<String, dynamic>? ?? {};
    final durationSeconds = (props['time'] ?? props['duration']) as num?;
    if (durationSeconds == null) {
      throw Exception("Durée de trajet indisponible.");
    }
    return (durationSeconds / 60).ceil();
  }

  Future<List<String>> getAddressSuggestions(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return [];
    }

    // Priorise la France tout en conservant les autres adresses possibles.
    final suggestions = await _fetchGeoLabels('/geocode/autocomplete', {
      'text': trimmed,
      'lang': 'fr',
      'limit': '10',
      'bias': 'countrycode:fr',
    });

    if (suggestions.isNotEmpty) {
      return suggestions;
    }

    return _fetchGeoLabels('/geocode/search', {
      'text': trimmed,
      'lang': 'fr',
      'limit': '10',
    });
  }

  Future<String?> getAddressFromCoordinates(
      double latitude, double longitude) async {
    final uri = _buildGeoUri(
      '/geocode/reverse',
      {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'lang': 'fr',
        'limit': '1',
      },
    );

    final data = await _getJson(uri);
    final features = data['features'] as List<dynamic>? ?? [];
    if (features.isEmpty) return null;

    final props = features.first['properties'] as Map<String, dynamic>? ?? {};
    return props['formatted'] as String? ??
        _composeLabel(props) ??
        features.first['properties']?['address_line1'] as String?;
  }

  Uri _buildGeoUri(String path, Map<String, String> params) {
    final query = {
      ...params,
      'apiKey': _geoapifyApiKey,
    };
    return Uri.parse('$_geoBaseUrl$path').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception(
          'Erreur Geoapify (${response.statusCode}) : ${response.body}');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }

  Future<List<String>> _fetchGeoLabels(
    String path,
    Map<String, String> params,
  ) async {
    final data = await _getJson(_buildGeoUri(path, params));
    final features = data['features'] as List<dynamic>? ?? [];
    return features
        .map((feature) =>
            _extractLabel(feature['properties'] as Map<String, dynamic>?))
        .whereType<String>()
        .toList();
  }

  String? _extractLabel(Map<String, dynamic>? props) {
    if (props == null) return null;
    return props['formatted'] as String? ?? _composeLabel(props);
  }

  String? _composeLabel(Map<String, dynamic> props) {
    final parts = [
      props['address_line1'],
      props['address_line2'],
      props['postcode'],
      props['city'],
      props['country'],
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }
}
