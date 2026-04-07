import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import '../../core/constants/app_constants.dart';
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
  MapController? _controller;

  @override
  void didUpdateWidget(covariant MapSurface oldWidget) {
    super.didUpdateWidget(oldWidget);

    final routeChanged = oldWidget.routePoints.length != widget.routePoints.length;
    final locationChanged =
        oldWidget.currentLocation?.latitude != widget.currentLocation?.latitude ||
        oldWidget.currentLocation?.longitude != widget.currentLocation?.longitude;

    if (routeChanged || locationChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncCamera(animated: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapStyle = AppConstants.mapStyleForBrightness(
      Theme.of(context).brightness,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: [
          Positioned.fill(
            child: MapLibreMap(
              key: ValueKey(mapStyle),
              options: MapOptions(
                initStyle: mapStyle,
                initCenter: _initialCenter(),
                initZoom: widget.routePoints.length >= 2 ? 12.8 : 13.8,
                maxZoom: 18,
                minZoom: 8,
                androidMode: AndroidPlatformViewMode.hc,
                androidTextureMode: false,
                androidForegroundLoadColor: Theme.of(context).scaffoldBackgroundColor,
              ),
              onMapCreated: (controller) {
                _controller = controller;
                _syncCamera(animated: false);
              },
              onStyleLoaded: (_) => _syncCamera(animated: false),
              layers: _buildLayers(),
              children: const [
                MapCompass(),
                MapScalebar(),
                SourceAttribution(),
                MapControlButtons(
                  showTrackLocation: true,
                  padding: EdgeInsets.only(right: 14, bottom: 140),
                ),
              ],
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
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
