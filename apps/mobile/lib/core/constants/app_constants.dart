import 'dart:io' show Platform;

import 'package:flutter/material.dart';

class AppConstants {
  static const appName = 'VietMotor';
  static const packageName = 'com.vietmotor.app';
  static const defaultCity = 'Ho Chi Minh City';
  static const minAndroidVersion = 'Android 10 / API 29';
  static const defaultMapStyleUrl = String.fromEnvironment(
    'VIETMOTOR_MAP_STYLE_URL',
    defaultValue: 'https://tiles.openfreemap.org/styles/positron',
  );
  static const defaultDarkMapStyleUrl = String.fromEnvironment(
    'VIETMOTOR_DARK_MAP_STYLE_URL',
    defaultValue: 'https://tiles.openfreemap.org/styles/dark',
  );

  static String mapStyleForBrightness(Brightness brightness) {
    const override = String.fromEnvironment('VIETMOTOR_MAP_STYLE_URL');
    if (override.isNotEmpty) {
      return override;
    }

    if (brightness == Brightness.dark) {
      return defaultDarkMapStyleUrl;
    }

    return defaultMapStyleUrl;
  }

  static String get apiBaseUrl {
    const overridden = String.fromEnvironment('VIETMOTOR_API_BASE_URL');
    if (overridden.isNotEmpty) {
      return overridden;
    }
    return '';
  }

  static bool get hasApiBaseUrl => apiBaseUrl.isNotEmpty;

  static String get defaultDevApiBaseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:4000';
    }
    return 'http://127.0.0.1:4000';
  }
}
