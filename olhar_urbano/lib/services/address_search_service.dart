import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class SearchConfig {
  static const double latitude = -22.5647;
  static const double longitude = -47.4017;
  static const double west = -47.95, south = -23.05, east = -46.85, north = -22.05;
  // [min longitude, min latitude, max longitude, max latitude], ~60 km.
  static const String bbox = '-47.95,-23.05,-46.85,-22.05';
  // Nominatim's viewbox uses left, top, right, bottom ordering.
  static const String nominatimViewbox = '-47.95,-22.05,-46.85,-23.05';
  static const List<String> nearbyCities = [
    'Cordeirópolis', 'Iracemápolis', "Santa Bárbara d'Oeste", 'Americana',
    'Piracicaba', 'Araras', 'Rio Claro', 'Nova Odessa', 'Sumaré', 'Campinas',
  ];
}

class AddressSuggestion {
  const AddressSuggestion({
    required this.name, required this.city, required this.latitude,
    required this.longitude, this.neighborhood, this.state,
    this.countryCode, this.relevance = 0, this.kind = '', this.placeId,
  });
  final String name, city;
  final String? neighborhood, state, countryCode, placeId;
  final double latitude, longitude;
  final double relevance;
  final String kind;
  String get address => [name, if (neighborhood?.isNotEmpty == true) neighborhood, city]
      .whereType<String>().where((part) => part.trim().isNotEmpty).join(' - ');
  String get badge => _cityKey(city) == 'limeira' ? 'Limeira' :
      SearchConfig.nearbyCities.any((c) => _cityKey(c) == _cityKey(city)) ? 'Cidade próxima' : '';
}

abstract interface class AddressSearchService {
  Future<List<AddressSuggestion>> search(String text);
  Future<List<AddressSuggestion>> searchFallback(String text);
}

class PhotonAddressSearchService implements AddressSearchService {
  PhotonAddressSearchService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static final Distance _distance = const Distance();

  static String normalize(String text) {
    var cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    // Reverse-geocoded strings commonly append number, neighborhood, city and state.
    if (cleaned.length > 40 && RegExp(r'[,|]').hasMatch(cleaned)) {
      cleaned = cleaned.split(RegExp(r'[,|]|\s[-–]\s')).first.trim();
      cleaned = cleaned.replaceFirst(RegExp(r'\s+\d+[A-Za-z]?$'), '').trim();
    }
    // Bound the remaining query even if the user pasted a single long segment.
    return cleaned.length > 100 ? cleaned.substring(0, 100).trim() : cleaned;
  }

  @override
  Future<List<AddressSuggestion>> search(String text) async {
    final query = normalize(text);
    if (query.length < 3) return [];
    final uri = Uri.https('photon.komoot.io', '/api/', {
        'q': query, 'limit': '15', 'bbox': SearchConfig.bbox,
        'lat': '${SearchConfig.latitude}', 'lon': '${SearchConfig.longitude}',
        'location_bias_scale': '0.3', 'lang': 'pt',
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw Exception('Photon ${response.statusCode}');
    return reorder(_fromPhoton(jsonDecode(response.body) as Map<String, dynamic>));
  }

  @override
  Future<List<AddressSuggestion>> searchFallback(String text) async {
    final query = normalize(text);
    if (query.length < 3) return [];
    return reorder(await _nominatim(query));
  }

  List<AddressSuggestion> _fromPhoton(Map<String, dynamic> data) {
    final features = data['features'] as List<dynamic>? ?? [];
    return features.asMap().entries.map((entry) {
      final feature = entry.value;
      final props = feature['properties'] as Map<String, dynamic>;
      final coords = feature['geometry']['coordinates'] as List<dynamic>;
      final district = (props['district'] ?? props['suburb'] ?? props['neighbourhood']) as String?;
      final city = (props['city'] ?? props['town'] ?? props['municipality'] ??
          (district != null && _cityKey(district) == 'limeira' ? district : props['county']) ?? '') as String;
      final street = props['street'] as String?;
      final name = street == null ? (props['name'] as String? ?? 'Local sem nome') :
          '${street}${props['housenumber'] == null ? '' : ', ${props['housenumber']}'}';
      return AddressSuggestion(name: name, city: city,
        neighborhood: district == city ? null : district,
        state: props['state'] as String?, countryCode: (props['countrycode'] as String?)?.toUpperCase(),
        latitude: (coords[1] as num).toDouble(), longitude: (coords[0] as num).toDouble(),
        // Photon does not expose a numeric score; preserve its returned order as relevance.
        relevance: (props['importance'] as num?)?.toDouble() ?? (features.length - entry.key).toDouble(),
        kind: props['type'] as String? ?? '');
    }).toList();
  }

  Future<List<AddressSuggestion>> _nominatim(String query) async {
    // Public Nominatim policy: no more than one request per second.
    final now = DateTime.now();
    final wait = const Duration(seconds: 1) - now.difference(_lastNominatimRequest ?? now.subtract(const Duration(seconds: 1)));
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    _lastNominatimRequest = DateTime.now();
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': query, 'format': 'jsonv2', 'addressdetails': '1', 'limit': '15',
      'countrycodes': 'br', 'viewbox': SearchConfig.nominatimViewbox, 'bounded': '0',
      'accept-language': 'pt-BR',
    });
    // Avoid custom headers: browsers may preflight this cross-origin GET.
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw Exception('Nominatim ${response.statusCode}');
    final rows = jsonDecode(response.body) as List<dynamic>;
    return rows.map((row) {
      final a = row['address'] as Map<String, dynamic>;
      final city = (a['city'] ?? a['town'] ?? a['municipality'] ?? a['city_district'] ?? a['village'] ?? a['county'] ?? '') as String;
      return AddressSuggestion(name: (row['name'] as String?) ?? (row['display_name'] as String).split(',').first,
        city: city, neighborhood: (a['suburb'] ?? a['neighbourhood']) as String?, state: a['state'] as String?,
        countryCode: 'BR', latitude: double.parse(row['lat'] as String), longitude: double.parse(row['lon'] as String),
        relevance: double.tryParse(row['importance']?.toString() ?? '') ?? 0);
    }).toList();
  }

  static DateTime? _lastNominatimRequest;

  static List<AddressSuggestion> reorder(List<AddressSuggestion> input) {
    final unique = <AddressSuggestion>[];
    final seen = <String>{};
    for (final item in input) {
      if (item.countryCode != 'BR') continue;
      if (item.state != null && !_cityKey(item.state!).contains('sao paulo')) continue;
      if (item.longitude < SearchConfig.west || item.longitude > SearchConfig.east ||
          item.latitude < SearchConfig.south || item.latitude > SearchConfig.north) continue;
      final key = '${_cityKey(item.name)}:${item.latitude.toStringAsFixed(4)}:${item.longitude.toStringAsFixed(4)}';
      if (seen.add(key)) unique.add(item);
    }
    double dist(AddressSuggestion a) => _distance.as(LengthUnit.Meter,
      LatLng(SearchConfig.latitude, SearchConfig.longitude), LatLng(a.latitude, a.longitude));
    int rank(AddressSuggestion a) {
      final c = _cityKey(a.city);
      if (c == 'limeira') return 0;
      final i = SearchConfig.nearbyCities.indexWhere((x) => _cityKey(x) == c);
      return i < 0 ? 100 : i + 1;
    }
    unique.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      if (rank(a) == 0) {
        final rel = b.relevance.compareTo(a.relevance);
        if (rel != 0) return rel;
      }
      return dist(a).compareTo(dist(b));
    });
    return unique;
  }
}

String _cityKey(String city) => city.toLowerCase().replaceAll('á', 'a').replaceAll('ã', 'a')
    .replaceAll('â', 'a').replaceAll('é', 'e').replaceAll('ê', 'e').replaceAll('í', 'i')
    .replaceAll('ó', 'o').replaceAll('ô', 'o').replaceAll('õ', 'o').replaceAll('ú', 'u');
