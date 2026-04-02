import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';

class MapStyleVariant {
  const MapStyleVariant({
    required this.id,
    required this.initStyle,
    required this.providerLabel,
    required this.summary,
    this.isFallback = false,
  });

  final String id;
  final String initStyle;
  final String providerLabel;
  final String summary;
  final bool isFallback;
}

class AppConstants {
  static const appName = 'VietMotor';
  static const packageName = 'com.vietmotor.app';
  static const defaultCity = 'Ho Chi Minh City';
  static const minAndroidVersion = 'Android 10 / API 29';
  static const mapStyleAsset = 'assets/map/map_style_placeholder.json';
  static const customMapStyleUrl = String.fromEnvironment(
    'VIETMOTOR_MAP_STYLE_URL',
  );
  static const tomtomMapApiKey = String.fromEnvironment(
    'VIETMOTOR_TOMTOM_MAP_API_KEY',
  );

  static String get apiBaseUrl {
    const overridden = String.fromEnvironment('VIETMOTOR_API_BASE_URL');
    if (overridden.isNotEmpty) {
      return overridden;
    }

    if (Platform.isAndroid) {
      return 'http://10.0.2.2:4000';
    }

    return 'http://127.0.0.1:4000';
  }

  static List<MapStyleVariant> resolveMapStyleCandidates({
    required Brightness brightness,
    required Locale locale,
  }) {
    final candidates = <MapStyleVariant>[];
    final trimmedCustomUrl = customMapStyleUrl.trim();
    final trimmedTomTomKey = tomtomMapApiKey.trim();

    if (trimmedCustomUrl.isNotEmpty) {
      candidates.add(
        const MapStyleVariant(
          id: 'custom-style-url',
          initStyle: customMapStyleUrl,
          providerLabel: 'Custom',
          summary: 'External style URL',
        ),
      );
    }

    if (trimmedTomTomKey.isNotEmpty) {
      candidates.add(
        _buildTomTomStyle(
          apiKey: trimmedTomTomKey,
          brightness: brightness,
          languageCode: locale.languageCode,
        ),
      );
    }

    candidates.add(_buildOpenStreetMapStyle(brightness));
    return candidates;
  }

  static MapStyleVariant _buildTomTomStyle({
    required String apiKey,
    required Brightness brightness,
    required String languageCode,
  }) {
    final tone = brightness == Brightness.dark ? 'night' : 'main';
    final styleJson = jsonEncode({
      'version': 8,
      'name': 'vietmotor-tomtom-raster-$tone-$languageCode',
      'sources': {
        'tomtom': {
          'type': 'raster',
          'tiles': [
            'https://a.api.tomtom.com/map/1/tile/basic/$tone/{z}/{x}/{y}.png?view=Unified&language=$languageCode&key=$apiKey',
            'https://b.api.tomtom.com/map/1/tile/basic/$tone/{z}/{x}/{y}.png?view=Unified&language=$languageCode&key=$apiKey',
            'https://c.api.tomtom.com/map/1/tile/basic/$tone/{z}/{x}/{y}.png?view=Unified&language=$languageCode&key=$apiKey',
            'https://d.api.tomtom.com/map/1/tile/basic/$tone/{z}/{x}/{y}.png?view=Unified&language=$languageCode&key=$apiKey',
          ],
          'tileSize': 256,
          'maxzoom': 22,
          'attribution':
              'TomTom Maps. Copyright TomTom International BV, OpenStreetMap contributors.',
        },
      },
      'layers': [
        {
          'id': 'tomtom-raster',
          'type': 'raster',
          'source': 'tomtom',
          'minzoom': 0,
          'maxzoom': 22,
        },
      ],
    });

    return MapStyleVariant(
      id: 'tomtom-raster-$tone-$languageCode',
      initStyle: styleJson,
      providerLabel: 'TomTom',
      summary: brightness == Brightness.dark
          ? 'Night raster tiles'
          : 'Main raster tiles',
    );
  }

  static MapStyleVariant _buildOpenStreetMapStyle(Brightness brightness) {
    final backgroundColor =
        brightness == Brightness.dark ? '#0b1622' : '#dde8f4';
    final styleJson = jsonEncode({
      'version': 8,
      'name': 'vietmotor-osm-raster-${brightness.name}',
      'sources': {
        'osm': {
          'type': 'raster',
          'tiles': ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
          'tileSize': 256,
          'maxzoom': 19,
          'attribution': 'OpenStreetMap contributors',
        },
      },
      'layers': [
        {
          'id': 'background',
          'type': 'background',
          'paint': {
            'background-color': backgroundColor,
          },
        },
        {
          'id': 'osm-raster',
          'type': 'raster',
          'source': 'osm',
          'minzoom': 0,
          'maxzoom': 19,
          'paint': {
            'raster-saturation': brightness == Brightness.dark ? -0.35 : -0.08,
            'raster-contrast': brightness == Brightness.dark ? 0.18 : 0.1,
            'raster-brightness-min': brightness == Brightness.dark ? 0.1 : 0.2,
            'raster-brightness-max':
                brightness == Brightness.dark ? 0.7 : 0.98,
          },
        },
      ],
    });

    return MapStyleVariant(
      id: 'osm-raster-${brightness.name}',
      initStyle: styleJson,
      providerLabel: 'OpenStreetMap',
      summary: 'Built-in raster fallback',
      isFallback: true,
    );
  }
}
