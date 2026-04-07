import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/navigation_models.dart';

class NavigationBootstrapData {
  const NavigationBootstrapData({
    required this.routeOptions,
    required this.selectedRouteId,
    required this.stops,
    required this.incidents,
    required this.savedPlaces,
    required this.trips,
    required this.recentSearches,
    required this.nextInstruction,
  });

  final List<RouteOption> routeOptions;
  final String selectedRouteId;
  final List<RouteStop> stops;
  final List<IncidentNotice> incidents;
  final List<SavedPlaceModel> savedPlaces;
  final List<TripHistoryModel> trips;
  final List<String> recentSearches;
  final String nextInstruction;
}

class RoutePreviewResult {
  const RoutePreviewResult({
    required this.routeOptions,
    required this.selectedRouteId,
    required this.optimizedStops,
    required this.nextInstruction,
  });

  final List<RouteOption> routeOptions;
  final String selectedRouteId;
  final List<RouteStop> optimizedStops;
  final String nextInstruction;
}

class NavigationLiveUpdate {
  const NavigationLiveUpdate({
    required this.location,
    required this.speedKph,
  });

  final NavigationPoint location;
  final double speedKph;
}

class NavigationRepository {
  NavigationRepository({http.Client? client}) : _client = client ?? http.Client();

  static const _recentSearchesKey = 'vietmotor_recent_searches';

  final http.Client _client;

  List<RouteStop> defaultStops() {
    return const [
      RouteStop(
        id: 'origin',
        label: 'Home',
        kind: 'origin',
        coordinates: NavigationPoint(latitude: 10.7792, longitude: 106.6995),
        lockedOrder: true,
      ),
      RouteStop(
        id: 'waypoint-1',
        label: 'Coffee stop',
        kind: 'waypoint',
        coordinates: NavigationPoint(latitude: 10.7828, longitude: 106.6987),
      ),
      RouteStop(
        id: 'destination',
        label: 'Ben Thanh Market',
        kind: 'destination',
        coordinates: NavigationPoint(latitude: 10.7724, longitude: 106.6981),
        lockedOrder: true,
      ),
    ];
  }

  Future<NavigationBootstrapData> bootstrap() async {
    final stops = defaultStops();
    final recentSearches = await loadRecentSearches();
    final routePreview = await previewRoute(
      stops: stops,
      optimizeStopOrder: false,
      alternativeCount: 3,
    );
    final incidents = await loadIncidents(
      center: routePreview.optimizedStops.last.coordinates,
    );
    final savedPlaces = await loadSavedPlaces();
    final trips = await loadTrips();

    return NavigationBootstrapData(
      routeOptions: routePreview.routeOptions,
      selectedRouteId: routePreview.selectedRouteId,
      stops: routePreview.optimizedStops,
      incidents: incidents,
      savedPlaces: savedPlaces,
      trips: trips,
      recentSearches: recentSearches,
      nextInstruction: routePreview.nextInstruction,
    );
  }

  Future<RoutePreviewResult> previewRoute({
    required List<RouteStop> stops,
    required bool optimizeStopOrder,
    int alternativeCount = 3,
  }) async {
    if (!AppConstants.hasApiBaseUrl) {
      final fallbackStops = optimizeStopOrder
          ? _fallbackOptimizedStops(stops)
          : stops;
      final fallbackRoutes = _mockRouteOptions(stops: fallbackStops);
      return RoutePreviewResult(
        routeOptions: fallbackRoutes,
        selectedRouteId: fallbackRoutes.first.id,
        optimizedStops: fallbackStops,
        nextInstruction: _instructionForStops(fallbackStops),
      );
    }

    try {
      final response = await _client.post(
        Uri.parse('${AppConstants.apiBaseUrl}/routes/preview'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'stops': stops
              .map(
                (stop) => {
                  'id': stop.id,
                  'label': stop.label,
                  'kind': stop.kind,
                  'coordinates': {
                    'latitude': stop.coordinates.latitude,
                    'longitude': stop.coordinates.longitude,
                  },
                },
              )
              .toList(),
          'preferences': {
            'vehicleProfile': 'motorcycle',
            'prioritize': 'fastest',
            'avoidHighways': true,
            'avoidMotorcycleRestrictions': true,
            'includeTraffic': true,
            'includeIncidents': true,
          },
          'optimizeStopOrder': optimizeStopOrder,
          'alternativeCount': alternativeCount.clamp(1, 3),
        }),
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('Route preview request failed: ${response.statusCode}');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final optimizedStops = _parseStops(payload['optimizedStops']) ?? stops;
      final routeOptions = _parseRoutes(payload['routes']);
      final selectedRouteId =
          (payload['primaryRouteId'] as String?) ??
          (routeOptions.isNotEmpty ? routeOptions.first.id : '');

      return RoutePreviewResult(
        routeOptions: routeOptions.isNotEmpty ? routeOptions : _mockRouteOptions(),
        selectedRouteId: selectedRouteId.isNotEmpty
            ? selectedRouteId
            : 'route-1',
        optimizedStops: optimizedStops,
        nextInstruction: _instructionForStops(optimizedStops),
      );
    } catch (_) {
      final fallbackStops = optimizeStopOrder
          ? _fallbackOptimizedStops(stops)
          : stops;
      final fallbackRoutes = _mockRouteOptions(stops: fallbackStops);

      return RoutePreviewResult(
        routeOptions: fallbackRoutes,
        selectedRouteId: fallbackRoutes.first.id,
        optimizedStops: fallbackStops,
        nextInstruction: _instructionForStops(fallbackStops),
      );
    }
  }

  Future<List<SearchSuggestion>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return _fallbackSearchSuggestions();
    }

    if (!AppConstants.hasApiBaseUrl) {
      return _fallbackSearchSuggestions(trimmed);
    }

    try {
      final uri = Uri.parse(
        '${AppConstants.apiBaseUrl}/search?query=${Uri.encodeQueryComponent(trimmed)}',
      );
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('Search request failed');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final suggestions = (payload['suggestions'] as List<dynamic>? ?? [])
          .map((item) => _parseSearchSuggestion(item))
          .whereType<SearchSuggestion>()
          .toList();

      return suggestions.isNotEmpty ? suggestions : _fallbackSearchSuggestions(trimmed);
    } catch (_) {
      return _fallbackSearchSuggestions(trimmed);
    }
  }

  Future<List<IncidentNotice>> loadIncidents({
    NavigationPoint? center,
  }) async {
    if (!AppConstants.hasApiBaseUrl) {
      return _mockIncidents();
    }

    try {
      final query = center == null
          ? ''
          : '?latitude=${center.latitude}&longitude=${center.longitude}&radiusMeters=6500';
      final response = await _client.get(
        Uri.parse('${AppConstants.apiBaseUrl}/incidents$query'),
      ).timeout(const Duration(seconds: 4));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('Incident request failed');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final incidents = (payload['incidents'] as List<dynamic>? ?? [])
          .map((item) => _parseIncident(item))
          .whereType<IncidentNotice>()
          .toList();

      return incidents.isNotEmpty ? incidents : _mockIncidents();
    } catch (_) {
      return _mockIncidents();
    }
  }

  Future<List<SavedPlaceModel>> loadSavedPlaces() async {
    if (!AppConstants.hasApiBaseUrl) {
      return _fallbackSavedPlaces();
    }

    try {
      final response = await _client
          .get(Uri.parse('${AppConstants.apiBaseUrl}/pois'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('POI request failed');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final poiPlaces = (payload['pois'] as List<dynamic>? ?? [])
          .map((item) => _parseSavedPlace(item))
          .whereType<SavedPlaceModel>()
          .toList();

      return [
        ..._defaultPinnedPlaces(),
        ...poiPlaces,
      ];
    } catch (_) {
      return _fallbackSavedPlaces();
    }
  }

  Future<List<TripHistoryModel>> loadTrips() async {
    if (!AppConstants.hasApiBaseUrl) {
      return _fallbackTrips();
    }

    try {
      final response = await _client.get(
        Uri.parse('${AppConstants.apiBaseUrl}/trips/history'),
      ).timeout(const Duration(seconds: 4));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('Trip history request failed');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final trips = (payload['trips'] as List<dynamic>? ?? [])
          .map((item) => _parseTrip(item))
          .whereType<TripHistoryModel>()
          .toList();

      return trips.isNotEmpty ? trips : _fallbackTrips();
    } catch (_) {
      return _fallbackTrips();
    }
  }

  Future<int> loadSpeedLimit(NavigationPoint? point) async {
    if (point == null || !AppConstants.hasApiBaseUrl) {
      return 50;
    }

    try {
      final response = await _client.get(
        Uri.parse(
          '${AppConstants.apiBaseUrl}/speed-limits/current?latitude=${point.latitude}&longitude=${point.longitude}',
        ),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('Speed limit request failed');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final currentRoadSegment =
          payload['currentRoadSegment'] as Map<String, dynamic>? ?? const {};
      return _toInt(currentRoadSegment['speedLimitKph']) ?? 50;
    } catch (_) {
      return 50;
    }
  }

  Future<List<String>> loadRecentSearches() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_recentSearchesKey) ?? const [];
  }

  Future<void> saveRecentSearches(List<String> values) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_recentSearchesKey, values);
  }

  Future<SearchSuggestion?> suggestionByTitle(String title) async {
    final results = await search(title);
    for (final item in results) {
      if (item.title.toLowerCase() == title.toLowerCase()) {
        return item;
      }
    }
    return results.isNotEmpty ? results.first : null;
  }

  Stream<NavigationLiveUpdate> liveUpdates() async* {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    );

    await for (final position in stream) {
      final speedMetersPerSecond = position.speed.isFinite && position.speed > 0
          ? position.speed
          : 0.0;
      yield NavigationLiveUpdate(
        location: NavigationPoint(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
        speedKph: speedMetersPerSecond * 3.6,
      );
    }
  }

  List<RouteOption> _parseRoutes(dynamic rawRoutes) {
    final list = rawRoutes as List<dynamic>? ?? const [];
    return list.map((item) => _parseRouteOption(item)).whereType<RouteOption>().toList();
  }

  RouteOption? _parseRouteOption(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    if (json == null) {
      return null;
    }

    final durationSeconds = _toInt(json['durationSeconds']) ?? 0;
    final distanceMeters = _toInt(json['distanceMeters']) ?? 0;
    final warnings = (json['warnings'] as List<dynamic>? ?? [])
        .map((item) => _parseIncident(item))
        .whereType<IncidentNotice>()
        .toList();
    final points = _parsePoints(
      (json['geometry'] as Map<String, dynamic>?)?['points'],
    );

    return RouteOption(
      id: json['id'] as String? ?? 'route-1',
      label: json['label'] as String? ?? 'Fastest',
      durationText: _formatDuration(durationSeconds),
      distanceText: _formatDistance(distanceMeters),
      delayText: _formatDelay(warnings),
      durationSeconds: durationSeconds,
      distanceMeters: distanceMeters,
      points: points,
      warnings: warnings,
    );
  }

  List<RouteStop>? _parseStops(dynamic rawStops) {
    final list = rawStops as List<dynamic>?;
    if (list == null || list.isEmpty) {
      return null;
    }

    return list
        .map((item) => _parseStop(item))
        .whereType<RouteStop>()
        .toList();
  }

  RouteStop? _parseStop(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    final coordinates = _parsePoint(json?['coordinates']);
    if (json == null || coordinates == null) {
      return null;
    }

    return RouteStop(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      kind: json['kind'] as String? ?? 'waypoint',
      coordinates: coordinates,
      lockedOrder: (json['lockedOrder'] as bool?) ?? false,
    );
  }

  SearchSuggestion? _parseSearchSuggestion(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    final coordinates = _parsePoint(json?['coordinates']);
    if (json == null || coordinates == null) {
      return null;
    }

    return SearchSuggestion(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? AppConstants.defaultCity,
      coordinates: coordinates,
    );
  }

  IncidentNotice? _parseIncident(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    final coordinates = _parsePoint(json?['coordinates']);
    if (json == null || coordinates == null) {
      return null;
    }

    final impact = json['impact'] as Map<String, dynamic>? ?? const {};
    final delayMinutes = _toInt(impact['delayMinutes']) ?? 0;
    final title = _localizedText(json['title'], 'Incident');
    final detail = _localizedText(json['description'], 'Tap to view details');

    return IncidentNotice(
      id: json['id'] as String? ?? '',
      kind: json['kind'] as String? ?? 'traffic_jam',
      title: title,
      detail: detail,
      color: _colorForIncident(json['kind'] as String? ?? 'traffic_jam'),
      coordinates: coordinates,
      delayMinutes: delayMinutes,
      rerouteRecommended: (impact['rerouteRecommended'] as bool?) ?? false,
    );
  }

  SavedPlaceModel? _parseSavedPlace(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    final coordinates = _parsePoint(json?['coordinates']);
    if (json == null || coordinates == null) {
      return null;
    }

    final name = json['name'] as Map<String, dynamic>? ?? const {};

    return SavedPlaceModel(
      id: json['id'] as String? ?? '',
      label: name['en'] as String? ?? name['vi'] as String? ?? 'Saved place',
      address: json['address'] as String? ?? AppConstants.defaultCity,
      kind: json['type'] as String? ?? 'favorite',
      coordinates: coordinates,
    );
  }

  TripHistoryModel? _parseTrip(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    if (json == null) {
      return null;
    }

    final durationSeconds = _toInt(json['durationSeconds']) ?? 0;
    final distanceMeters = _toInt(json['distanceMeters']) ?? 0;
    final averageSpeedKph = _toDouble(json['averageSpeedKph']) ?? 0;

    return TripHistoryModel(
      id: json['id'] as String? ?? '',
      origin: json['originLabel'] as String? ?? 'Origin',
      destination: json['destinationLabel'] as String? ?? 'Destination',
      durationText: _formatDuration(durationSeconds),
      averageSpeedText: '${averageSpeedKph.toStringAsFixed(0)} km/h',
      distanceText: _formatDistance(distanceMeters),
    );
  }

  List<NavigationPoint> _parsePoints(dynamic rawPoints) {
    final list = rawPoints as List<dynamic>? ?? const [];
    return list.map((item) => _parsePoint(item)).whereType<NavigationPoint>().toList();
  }

  NavigationPoint? _parsePoint(dynamic raw) {
    final json = raw as Map<String, dynamic>?;
    final latitude = _toDouble(json?['latitude']);
    final longitude = _toDouble(json?['longitude']);
    if (latitude == null || longitude == null) {
      return null;
    }

    return NavigationPoint(latitude: latitude, longitude: longitude);
  }

  double? _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  String _localizedText(dynamic raw, String fallback) {
    final json = raw as Map<String, dynamic>?;
    return json?['en'] as String? ?? json?['vi'] as String? ?? fallback;
  }

  Color _colorForIncident(String kind) {
    switch (kind) {
      case 'accident':
        return const Color(0xFFD93025);
      case 'flooding':
        return const Color(0xFF1A73E8);
      case 'construction':
        return const Color(0xFFFB8C00);
      case 'motorcycle_restriction':
      case 'highway_restriction':
        return const Color(0xFF7B1FA2);
      default:
        return const Color(0xFFD93025);
    }
  }

  String _formatDuration(int durationSeconds) {
    final minutes = max(1, (durationSeconds / 60).round());
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return remainingMinutes == 0
          ? '${hours}h'
          : '${hours}h ${remainingMinutes}m';
    }
    return '$minutes min';
  }

  String _formatDistance(int distanceMeters) {
    if (distanceMeters >= 1000) {
      return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
    }
    return '$distanceMeters m';
  }

  String _formatDelay(List<IncidentNotice> warnings) {
    final delayMinutes = warnings.fold<int>(
      0,
      (total, warning) => total + warning.delayMinutes,
    );
    return delayMinutes <= 0 ? '+0 min' : '+$delayMinutes min';
  }

  String _instructionForStops(List<RouteStop> stops) {
    final nextStop = stops.firstWhere(
      (stop) => stop.kind != 'origin',
      orElse: () => stops.last,
    );
    return 'Head toward ${nextStop.label}';
  }

  List<RouteStop> _fallbackOptimizedStops(List<RouteStop> stops) {
    final origin = stops.where((stop) => stop.kind == 'origin').toList();
    final destination =
        stops.where((stop) => stop.kind == 'destination').toList();
    final waypoints =
        stops.where((stop) => stop.kind == 'waypoint').toList()
          ..sort((a, b) => a.label.compareTo(b.label));

    return [...origin, ...waypoints, ...destination];
  }

  List<RouteOption> _mockRouteOptions({List<RouteStop>? stops}) {
    final path = (stops ?? defaultStops()).map((stop) => stop.coordinates).toList();
    return [
      RouteOption(
        id: 'route-1',
        label: 'Fastest',
        durationText: '24 min',
        distanceText: '8.4 km',
        delayText: '+0 min',
        durationSeconds: 1440,
        distanceMeters: 8400,
        points: path,
        warnings: const [],
      ),
      RouteOption(
        id: 'route-2',
        label: 'Less congestion',
        durationText: '27 min',
        distanceText: '8.9 km',
        delayText: '+3 min',
        durationSeconds: 1620,
        distanceMeters: 8900,
        points: path,
        warnings: const [],
      ),
      RouteOption(
        id: 'route-3',
        label: 'Motorcycle friendly',
        durationText: '29 min',
        distanceText: '9.1 km',
        delayText: '+5 min',
        durationSeconds: 1740,
        distanceMeters: 9100,
        points: path,
        warnings: const [],
      ),
    ];
  }

  List<IncidentNotice> _mockIncidents() {
    return const [
      IncidentNotice(
        id: 'traffic-jam',
        kind: 'traffic_jam',
        title: 'Traffic jam ahead',
        detail: 'Delay around 9 minutes near District 1.',
        color: Color(0xFFD93025),
        coordinates: NavigationPoint(latitude: 10.7755, longitude: 106.7019),
        delayMinutes: 9,
        rerouteRecommended: true,
      ),
      IncidentNotice(
        id: 'flooding',
        kind: 'flooding',
        title: 'Localized flooding',
        detail: 'Motorcycles should avoid this segment.',
        color: Color(0xFF1A73E8),
        coordinates: NavigationPoint(latitude: 10.8034, longitude: 106.7137),
        delayMinutes: 6,
        rerouteRecommended: true,
      ),
    ];
  }

  List<SearchSuggestion> _fallbackSearchSuggestions([String query = '']) {
    const dataset = [
      SearchSuggestion(
        id: '1',
        title: 'Ben Thanh Market',
        subtitle: 'District 1, Ho Chi Minh City',
        coordinates: NavigationPoint(latitude: 10.7724, longitude: 106.6981),
      ),
      SearchSuggestion(
        id: '2',
        title: 'Saigon Central Post Office',
        subtitle: 'District 1, Ho Chi Minh City',
        coordinates: NavigationPoint(latitude: 10.7798, longitude: 106.6991),
      ),
      SearchSuggestion(
        id: '3',
        title: 'Gas Station Nguyen Thi Minh Khai',
        subtitle: 'District 3, Ho Chi Minh City',
        coordinates: NavigationPoint(latitude: 10.7818, longitude: 106.6918),
      ),
    ];

    if (query.trim().isEmpty) {
      return dataset;
    }

    return dataset
        .where(
          (item) => '${item.title} ${item.subtitle}'
              .toLowerCase()
              .contains(query.toLowerCase()),
        )
        .toList();
  }

  List<SavedPlaceModel> _defaultPinnedPlaces() {
    return const [
      SavedPlaceModel(
        id: 'home',
        label: 'Home',
        address: 'District 3, Ho Chi Minh City',
        kind: 'home',
        coordinates: NavigationPoint(latitude: 10.7792, longitude: 106.6995),
      ),
      SavedPlaceModel(
        id: 'work',
        label: 'Work',
        address: 'District 1, Ho Chi Minh City',
        kind: 'work',
        coordinates: NavigationPoint(latitude: 10.7737, longitude: 106.7042),
      ),
    ];
  }

  List<SavedPlaceModel> _fallbackSavedPlaces() {
    return [
      ..._defaultPinnedPlaces(),
      const SavedPlaceModel(
        id: 'repair-shop',
        label: 'Tran Hung Dao Repair Shop',
        address: 'District 5, Ho Chi Minh City',
        kind: 'repair_shop',
        coordinates: NavigationPoint(latitude: 10.7588, longitude: 106.6803),
      ),
      const SavedPlaceModel(
        id: 'parking',
        label: 'Le Loi Parking',
        address: 'District 1, Ho Chi Minh City',
        kind: 'parking',
        coordinates: NavigationPoint(latitude: 10.7732, longitude: 106.7003),
      ),
    ];
  }

  List<TripHistoryModel> _fallbackTrips() {
    return const [
      TripHistoryModel(
        id: 'trip-1',
        origin: 'Home',
        destination: 'Ben Thanh Market',
        durationText: '24 min',
        averageSpeedText: '27 km/h',
        distanceText: '8.4 km',
      ),
      TripHistoryModel(
        id: 'trip-2',
        origin: 'District 7',
        destination: 'Binh Thanh',
        durationText: '31 min',
        averageSpeedText: '25 km/h',
        distanceText: '10.2 km',
      ),
    ];
  }
}
