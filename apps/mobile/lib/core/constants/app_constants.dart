import 'dart:io' show Platform;

class AppConstants {
  static const appName = 'VietMotor';
  static const packageName = 'com.vietmotor.app';
  static const defaultCity = 'Ho Chi Minh City';
  static const minAndroidVersion = 'Android 10 / API 29';
  static const mapStyleAsset = 'assets/map/map_style_placeholder.json';
  static const defaultMapStyleUrl = String.fromEnvironment(
    'VIETMOTOR_MAP_STYLE_URL',
    defaultValue: 'https://demotiles.maplibre.org/style.json',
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
}
