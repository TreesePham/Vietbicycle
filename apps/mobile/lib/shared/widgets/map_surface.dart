import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../features/navigation/domain/navigation_models.dart';

class MapSurface extends StatefulWidget {
  const MapSurface({
    super.key,
    required this.child,
    this.routePoints = const [],
    this.incidents = const [],
    this.stops = const [],
    this.currentLocation,
  });

  final Widget child;
  final List<NavigationPoint> routePoints;
  final List<IncidentNotice> incidents;
  final List<RouteStop> stops;
  final NavigationPoint? currentLocation;

  @override
  State<MapSurface> createState() => _MapSurfaceState();
}

class _MapSurfaceState extends State<MapSurface> {
  static const _styleLoadTimeout = Duration(seconds: 7);

  MapController? _controller;
  Timer? _styleTimeout;
  int _activeStyleIndex = 0;
  bool _styleLoaded = false;
  bool _didFallback = false;
  String? _styleSignature;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncStyleCandidates(resetToPrimary: true);
  }

  @override
  void didUpdateWidget(covariant MapSurface oldWidget) {
    super.didUpdateWidget(oldWidget);

    final routeChanged = oldWidget.routePoints.length != widget.routePoints.length;
    final locationChanged =
        oldWidget.currentLocation?.latitude != widget.currentLocation?.latitude ||
        oldWidget.currentLocation?.longitude != widget.currentLocation?.longitude;

    if (_styleLoaded && (routeChanged || locationChanged)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncCamera(animated: true));
    }
  }

  @override
  void dispose() {
    _styleTimeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styleCandidates = _styleCandidates(context);
    final activeStyleIndex = _activeStyleIndex >= styleCandidates.length
        ? 0
        : _activeStyleIndex;
    final activeStyle = styleCandidates[activeStyleIndex];
    final fallbackWasExpected = activeStyle.isFallback && styleCandidates.length == 1;
    final showStatusBanner =
        !_styleLoaded || _didFallback || (activeStyle.isFallback && !fallbackWasExpected);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: [
          Positioned.fill(
            child: MapLibreMap(
              key: ValueKey(activeStyle.id),
              options: MapOptions(
                initStyle: activeStyle.initStyle,
                initCenter: _initialCenter(),
                initZoom: widget.routePoints.length >= 2 ? 12.8 : 13.8,
                maxZoom: 18,
                minZoom: 8,
              ),
              onMapCreated: (controller) {
                _controller = controller;
                _styleLoaded = false;
                _startStyleTimeout();
              },
              onStyleLoaded: (_) => _handleStyleLoaded(),
              layers: _buildLayers(),
              children: const [
                MapCompass(),
                MapScalebar(),
                SourceAttribution(),
                MapControlButtons(
                  showTrackLocation: true,
                  padding: EdgeInsets.only(right: 14, bottom: 220),
                ),
              ],
            ),
          ),
          if (showStatusBanner)
            Positioned(
              top: 18,
              left: 18,
              right: 18,
              child: Align(
                alignment: Alignment.topCenter,
                child: _MapStatusBanner(
                  providerLabel: activeStyle.providerLabel,
                  summary: !_styleLoaded
                      ? l10n.text('mapLoading')
                      : (activeStyle.isFallback && !fallbackWasExpected) || _didFallback
                      ? l10n.text('mapFallbackActive')
                      : l10n.text('mapReady'),
                ),
              ),
            ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }

  List<MapStyleVariant> _styleCandidates(BuildContext context) {
    final candidates = AppConstants.resolveMapStyleCandidates(
      brightness: Theme.of(context).brightness,
      locale: Localizations.localeOf(context),
    );

    return candidates;
  }

  void _syncStyleCandidates({required bool resetToPrimary}) {
    final candidates = _styleCandidates(context);
    final signature = candidates.map((candidate) => candidate.id).join('|');
    if (_styleSignature == signature) {
      if (_activeStyleIndex >= candidates.length) {
        _activeStyleIndex = 0;
      }
      return;
    }

    _styleSignature = signature;
    _styleTimeout?.cancel();
    _controller = null;
    _styleLoaded = false;
    _didFallback = false;

    if (resetToPrimary || _activeStyleIndex >= candidates.length) {
      _activeStyleIndex = 0;
    }
  }

  void _startStyleTimeout() {
    _styleTimeout?.cancel();
    _styleTimeout = Timer(_styleLoadTimeout, _handleStyleTimeout);
  }

  void _handleStyleTimeout() {
    if (!mounted || _styleLoaded) {
      return;
    }

    final candidates = _styleCandidates(context);
    if (_activeStyleIndex < candidates.length - 1) {
      setState(() {
        _activeStyleIndex += 1;
        _controller = null;
        _styleLoaded = false;
        _didFallback = true;
      });
      return;
    }

    setState(() {
      _didFallback = true;
    });
  }

  void _handleStyleLoaded() {
    _styleTimeout?.cancel();
    if (!mounted) {
      return;
    }

    setState(() {
      _styleLoaded = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _syncCamera(animated: false));
  }

  Geographic _initialCenter() {
    final point =
        widget.currentLocation ??
        (widget.routePoints.isNotEmpty ? widget.routePoints.first : null) ??
        const NavigationPoint(latitude: 10.7769, longitude: 106.7009);

    return Geographic(lat: point.latitude, lon: point.longitude);
  }

  List<Layer> _buildLayers() {
    final layers = <Layer>[];

    if (widget.routePoints.length >= 2) {
      layers.add(
        PolylineLayer(
          polylines: [
            Feature(
              id: 'active-route',
              geometry: LineString.from(
                widget.routePoints.map(
                  (point) => Geographic(lat: point.latitude, lon: point.longitude),
                ),
              ),
            ),
          ],
          color: const Color(0xFF1A73E8),
          width: 6,
        ),
      );
    }

    final originPoints = widget.stops
        .where((stop) => stop.kind == 'origin')
        .map((stop) => _featureForPoint(stop.id, stop.coordinates))
        .toList();
    final waypointPoints = widget.stops
        .where((stop) => stop.kind == 'waypoint')
        .map((stop) => _featureForPoint(stop.id, stop.coordinates))
        .toList();
    final destinationPoints = widget.stops
        .where((stop) => stop.kind == 'destination')
        .map((stop) => _featureForPoint(stop.id, stop.coordinates))
        .toList();

    if (originPoints.isNotEmpty) {
      layers.add(
        CircleLayer(
          points: originPoints,
          radius: 7,
          color: const Color(0xFF34A853),
          strokeWidth: 2,
          strokeColor: Colors.white,
        ),
      );
    }

    if (waypointPoints.isNotEmpty) {
      layers.add(
        CircleLayer(
          points: waypointPoints,
          radius: 6,
          color: const Color(0xFFFBBC04),
          strokeWidth: 2,
          strokeColor: Colors.white,
        ),
      );
    }

    if (destinationPoints.isNotEmpty) {
      layers.add(
        CircleLayer(
          points: destinationPoints,
          radius: 7,
          color: const Color(0xFFD93025),
          strokeWidth: 2,
          strokeColor: Colors.white,
        ),
      );
    }

    for (final incident in widget.incidents) {
      layers.add(
        CircleLayer(
          points: [_featureForPoint(incident.id, incident.coordinates)],
          radius: 7,
          color: incident.color,
          strokeWidth: 2,
          strokeColor: Colors.white,
        ),
      );
    }

    if (widget.currentLocation != null) {
      layers.add(
        CircleLayer(
          points: [_featureForPoint('current-location', widget.currentLocation!)],
          radius: 8,
          color: const Color(0xFF1A73E8),
          strokeWidth: 3,
          strokeColor: Colors.white,
        ),
      );
    }

    return layers;
  }

  Feature<Point> _featureForPoint(String id, NavigationPoint point) {
    return Feature(
      id: id,
      geometry: Point(
        Geographic(lat: point.latitude, lon: point.longitude),
      ),
    );
  }

  Future<void> _syncCamera({required bool animated}) async {
    final controller = _controller;
    if (controller == null) {
      return;
    }

    if (widget.routePoints.length >= 2) {
      final bounds = LngLatBounds.fromPoints(
        widget.routePoints
            .map((point) => Geographic(lat: point.latitude, lon: point.longitude))
            .toList(),
      );

      await controller.fitBounds(
        bounds: bounds,
        nativeDuration: animated
            ? const Duration(milliseconds: 900)
            : Duration.zero,
        padding: const EdgeInsets.fromLTRB(64, 120, 64, 220),
      );
      return;
    }

    if (widget.currentLocation != null) {
      await controller.animateCamera(
        center: Geographic(
          lat: widget.currentLocation!.latitude,
          lon: widget.currentLocation!.longitude,
        ),
        zoom: 15.2,
        nativeDuration: animated
            ? const Duration(milliseconds: 700)
            : Duration.zero,
      );
    }
  }
}

class _MapStatusBanner extends StatelessWidget {
  const _MapStatusBanner({
    required this.providerLabel,
    required this.summary,
  });

  final String providerLabel;
  final String summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 10,
            height: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF7CFC8A),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '$providerLabel · $summary',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
