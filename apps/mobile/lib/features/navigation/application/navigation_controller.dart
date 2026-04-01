import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../domain/navigation_models.dart';
import '../infrastructure/navigation_repository.dart';

class NavigationController extends StateNotifier<NavigationState> {
  NavigationController(this._repository) : super(NavigationState.initial()) {
    bootstrap();
  }

  final NavigationRepository _repository;
  StreamSubscription<NavigationLiveUpdate>? _liveUpdatesSubscription;
  DateTime? _lastIncidentsRefreshAt;
  DateTime? _lastSpeedLimitRefreshAt;
  DateTime? _lastOverspeedAlertAt;
  bool _speedLimitRequestInFlight = false;
  bool _incidentsRequestInFlight = false;

  Future<void> bootstrap() async {
    state = state.copyWith(isLoading: true);

    final bootstrapData = await _repository.bootstrap();

    state = state.copyWith(
      isLoading: false,
      routeOptions: bootstrapData.routeOptions,
      selectedRouteId: bootstrapData.selectedRouteId,
      stops: bootstrapData.stops,
      incidents: bootstrapData.incidents,
      savedPlaces: bootstrapData.savedPlaces,
      trips: bootstrapData.trips,
      recentSearches: bootstrapData.recentSearches,
      searchSuggestions: const [],
      nextInstruction: bootstrapData.nextInstruction,
    );

    await _liveUpdatesSubscription?.cancel();
    _liveUpdatesSubscription = _repository.liveUpdates().listen((update) async {
      final smoothedSpeed = ((state.currentSpeedKph * 2) + update.speedKph) / 3;
      state = state.copyWith(
        currentSpeedKph: smoothedSpeed,
        currentLocation: update.location,
      );

      await _refreshDynamicContext(update.location);
      await _triggerOverspeedAlertIfNeeded();
    });
  }

  Future<void> search(String query) async {
    final suggestions = await _repository.search(query);
    state = state.copyWith(searchSuggestions: suggestions);
  }

  void selectRoute(String routeId) {
    final selected = state.routeOptions.where((option) => option.id == routeId);
    final nextInstruction = selected.isNotEmpty
        ? _instructionForSelectedRoute(selected.first)
        : state.nextInstruction;

    state = state.copyWith(
      selectedRouteId: routeId,
      nextInstruction: nextInstruction,
    );
  }

  void startNavigation() {
    state = state.copyWith(isNavigating: true);
  }

  void stopNavigation() {
    state = state.copyWith(isNavigating: false);
  }

  Future<void> addRecentSearch(String query) async {
    final next = [
      query,
      ...state.recentSearches.where((item) => item != query),
    ].take(6).toList();

    state = state.copyWith(recentSearches: next);
    await _repository.saveRecentSearches(next);
  }

  Future<void> selectSearchSuggestion(SearchSuggestion suggestion) async {
    await addRecentSearch(suggestion.title);

    final updatedStops = [...state.stops];
    final destinationIndex = updatedStops.lastIndexWhere(
      (stop) => stop.kind == 'destination',
    );

    if (destinationIndex >= 0) {
      updatedStops[destinationIndex] = updatedStops[destinationIndex].copyWith(
        label: suggestion.title,
        coordinates: suggestion.coordinates,
      );
    } else {
      updatedStops.add(
        RouteStop(
          id: 'destination',
          label: suggestion.title,
          kind: 'destination',
          coordinates: suggestion.coordinates,
          lockedOrder: true,
        ),
      );
    }

    await _refreshRoutePreview(updatedStops, optimizeStopOrder: false);
  }

  Future<void> reorderStops(int oldIndex, int newIndex) async {
    final updatedStops = [...state.stops];
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final item = updatedStops.removeAt(oldIndex);
    updatedStops.insert(newIndex, item);
    state = state.copyWith(stops: updatedStops);
    await _refreshRoutePreview(updatedStops, optimizeStopOrder: false);
  }

  Future<void> optimizeStops() async {
    await _refreshRoutePreview(state.stops, optimizeStopOrder: true);
  }

  Future<void> _refreshRoutePreview(
    List<RouteStop> stops, {
    required bool optimizeStopOrder,
  }) async {
    state = state.copyWith(isLoading: true, stops: stops);
    final preview = await _repository.previewRoute(
      stops: stops,
      optimizeStopOrder: optimizeStopOrder,
      alternativeCount: 3,
    );

    final selectedRouteId = preview.routeOptions.any(
      (route) => route.id == state.selectedRouteId,
    )
        ? state.selectedRouteId
        : preview.selectedRouteId;

    state = state.copyWith(
      isLoading: false,
      routeOptions: preview.routeOptions,
      selectedRouteId: selectedRouteId,
      stops: preview.optimizedStops,
      nextInstruction: preview.nextInstruction,
    );

    final incidentCenter =
        state.currentLocation ?? preview.optimizedStops.last.coordinates;
    final incidents = await _repository.loadIncidents(center: incidentCenter);
    state = state.copyWith(incidents: incidents);
  }

  Future<void> _refreshDynamicContext(NavigationPoint location) async {
    final now = DateTime.now();

    if (!_speedLimitRequestInFlight &&
        (_lastSpeedLimitRefreshAt == null ||
            now.difference(_lastSpeedLimitRefreshAt!) >
                const Duration(seconds: 8))) {
      _speedLimitRequestInFlight = true;
      _lastSpeedLimitRefreshAt = now;
      try {
        final speedLimit = await _repository.loadSpeedLimit(location);
        state = state.copyWith(speedLimitKph: speedLimit);
      } finally {
        _speedLimitRequestInFlight = false;
      }
    }

    if (!_incidentsRequestInFlight &&
        (_lastIncidentsRefreshAt == null ||
            now.difference(_lastIncidentsRefreshAt!) >
                const Duration(seconds: 20))) {
      _incidentsRequestInFlight = true;
      _lastIncidentsRefreshAt = now;
      try {
        final incidents = await _repository.loadIncidents(center: location);
        state = state.copyWith(incidents: incidents);
      } finally {
        _incidentsRequestInFlight = false;
      }
    }
  }

  Future<void> _triggerOverspeedAlertIfNeeded() async {
    if (!state.isNavigating || state.currentSpeedKph <= state.speedLimitKph) {
      return;
    }

    final now = DateTime.now();
    if (_lastOverspeedAlertAt != null &&
        now.difference(_lastOverspeedAlertAt!) <
            const Duration(seconds: 12)) {
      return;
    }

    _lastOverspeedAlertAt = now;
    await SystemSound.play(SystemSoundType.alert);
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 280);
    }
  }

  String _instructionForSelectedRoute(RouteOption option) {
    final destination = state.stops.isNotEmpty ? state.stops.last.label : 'destination';
    if (state.isNavigating) {
      return 'Continue on ${option.label} toward $destination';
    }
    return 'Preview ${option.label} toward $destination';
  }

  @override
  void dispose() {
    _liveUpdatesSubscription?.cancel();
    super.dispose();
  }
}

final navigationRepositoryProvider = Provider<NavigationRepository>(
  (ref) => NavigationRepository(),
);

final navigationControllerProvider =
    StateNotifierProvider<NavigationController, NavigationState>(
  (ref) => NavigationController(ref.watch(navigationRepositoryProvider)),
);
