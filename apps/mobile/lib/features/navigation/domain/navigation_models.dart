import 'package:flutter/material.dart';

class NavigationPoint {
  const NavigationPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class RouteStop {
  const RouteStop({
    required this.id,
    required this.label,
    required this.kind,
    required this.coordinates,
    this.lockedOrder = false,
  });

  final String id;
  final String label;
  final String kind;
  final NavigationPoint coordinates;
  final bool lockedOrder;

  RouteStop copyWith({
    String? id,
    String? label,
    String? kind,
    NavigationPoint? coordinates,
    bool? lockedOrder,
  }) {
    return RouteStop(
      id: id ?? this.id,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      coordinates: coordinates ?? this.coordinates,
      lockedOrder: lockedOrder ?? this.lockedOrder,
    );
  }
}

class RouteOption {
  const RouteOption({
    required this.id,
    required this.label,
    required this.durationText,
    required this.distanceText,
    required this.delayText,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.points,
    required this.warnings,
  });

  final String id;
  final String label;
  final String durationText;
  final String distanceText;
  final String delayText;
  final int durationSeconds;
  final int distanceMeters;
  final List<NavigationPoint> points;
  final List<IncidentNotice> warnings;
}

class IncidentNotice {
  const IncidentNotice({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.color,
    required this.coordinates,
    this.delayMinutes = 0,
    this.rerouteRecommended = false,
  });

  final String id;
  final String kind;
  final String title;
  final String detail;
  final Color color;
  final NavigationPoint coordinates;
  final int delayMinutes;
  final bool rerouteRecommended;
}

class SearchSuggestion {
  const SearchSuggestion({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coordinates,
  });

  final String id;
  final String title;
  final String subtitle;
  final NavigationPoint coordinates;
}

class SavedPlaceModel {
  const SavedPlaceModel({
    required this.id,
    required this.label,
    required this.address,
    required this.kind,
    required this.coordinates,
  });

  final String id;
  final String label;
  final String address;
  final String kind;
  final NavigationPoint coordinates;
}

class TripHistoryModel {
  const TripHistoryModel({
    required this.id,
    required this.origin,
    required this.destination,
    required this.durationText,
    required this.averageSpeedText,
    required this.distanceText,
  });

  final String id;
  final String origin;
  final String destination;
  final String durationText;
  final String averageSpeedText;
  final String distanceText;
}

class NavigationState {
  const NavigationState({
    required this.currentSpeedKph,
    required this.speedLimitKph,
    required this.isNavigating,
    required this.isLoading,
    required this.selectedRouteId,
    required this.routeOptions,
    required this.stops,
    required this.incidents,
    required this.savedPlaces,
    required this.trips,
    required this.recentSearches,
    required this.searchSuggestions,
    required this.nextInstruction,
    this.currentLocation,
  });

  final double currentSpeedKph;
  final int speedLimitKph;
  final bool isNavigating;
  final bool isLoading;
  final String selectedRouteId;
  final List<RouteOption> routeOptions;
  final List<RouteStop> stops;
  final List<IncidentNotice> incidents;
  final List<SavedPlaceModel> savedPlaces;
  final List<TripHistoryModel> trips;
  final List<String> recentSearches;
  final List<SearchSuggestion> searchSuggestions;
  final String nextInstruction;
  final NavigationPoint? currentLocation;

  RouteOption? get selectedRoute {
    for (final option in routeOptions) {
      if (option.id == selectedRouteId) {
        return option;
      }
    }
    return routeOptions.isNotEmpty ? routeOptions.first : null;
  }

  String get routeSummary {
    if (stops.isEmpty) {
      return 'No route selected yet';
    }

    return stops.map((stop) => stop.label).join(' -> ');
  }

  factory NavigationState.initial() {
    return const NavigationState(
      currentSpeedKph: 0,
      speedLimitKph: 50,
      isNavigating: false,
      isLoading: true,
      selectedRouteId: '',
      routeOptions: [],
      stops: [],
      incidents: [],
      savedPlaces: [],
      trips: [],
      recentSearches: [],
      searchSuggestions: [],
      nextInstruction: 'Head toward the selected destination',
    );
  }

  NavigationState copyWith({
    double? currentSpeedKph,
    int? speedLimitKph,
    bool? isNavigating,
    bool? isLoading,
    String? selectedRouteId,
    List<RouteOption>? routeOptions,
    List<RouteStop>? stops,
    List<IncidentNotice>? incidents,
    List<SavedPlaceModel>? savedPlaces,
    List<TripHistoryModel>? trips,
    List<String>? recentSearches,
    List<SearchSuggestion>? searchSuggestions,
    String? nextInstruction,
    NavigationPoint? currentLocation,
    bool clearCurrentLocation = false,
  }) {
    return NavigationState(
      currentSpeedKph: currentSpeedKph ?? this.currentSpeedKph,
      speedLimitKph: speedLimitKph ?? this.speedLimitKph,
      isNavigating: isNavigating ?? this.isNavigating,
      isLoading: isLoading ?? this.isLoading,
      selectedRouteId: selectedRouteId ?? this.selectedRouteId,
      routeOptions: routeOptions ?? this.routeOptions,
      stops: stops ?? this.stops,
      incidents: incidents ?? this.incidents,
      savedPlaces: savedPlaces ?? this.savedPlaces,
      trips: trips ?? this.trips,
      recentSearches: recentSearches ?? this.recentSearches,
      searchSuggestions: searchSuggestions ?? this.searchSuggestions,
      nextInstruction: nextInstruction ?? this.nextInstruction,
      currentLocation: clearCurrentLocation
          ? null
          : currentLocation ?? this.currentLocation,
    );
  }
}
