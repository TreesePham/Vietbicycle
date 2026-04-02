import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('vi'),
    Locale('en'),
  ];

  static const delegate = _AppLocalizationsDelegate();

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'map': 'Map',
      'search': 'Search',
      'startTrip': 'Start trip',
      'previewRoutes': 'Preview routes',
      'recentSearches': 'Recent searches',
      'savedPlaces': 'Saved places',
      'tripHistory': 'Trip history',
      'settings': 'Settings',
      'activeIncidents': 'Active incidents',
      'currentSpeed': 'Current speed',
      'speedLimit': 'Speed limit',
      'keepAwake': 'Keep screen awake during navigation',
      'pushNotifications': 'Push notifications',
      'language': 'Language',
      'theme': 'Theme',
      'navigationReady': 'Navigation ready',
      'routePreview': 'Route preview',
      'quickStops': 'Quick stops',
      'optimizeStops': 'Optimize stops',
      'nextTurn': 'Next turn',
      'activeAlerts': 'Active alerts',
      'endSession': 'End session',
      'autoReroute': 'Auto reroute ready',
      'savedPlacesTitle': 'Saved places',
      'tripHistoryTitle': 'Trip history',
      'searchHint': 'Ben Thanh, gas station, parking...',
      'routeFallback': 'No route selected yet',
      'mapLoading': 'Loading map tiles',
      'mapFallbackActive': 'Fallback map is active',
      'mapReady': 'Map ready',
      'mapProvider': 'Map provider',
      'routeWarnings': 'Route warnings',
      'mapPoweredBy': 'Powered by',
      'cleanRide': 'Clean ride',
      'balancedRoute': 'Balanced route',
      'avoidSlowdowns': 'Avoids slowdowns',
      'monitorAlerts': 'Monitor alerts',
    },
    'vi': {
      'map': 'Bản đồ',
      'search': 'Tìm kiếm',
      'startTrip': 'Bắt đầu hành trình',
      'previewRoutes': 'Xem trước tuyến',
      'recentSearches': 'Tìm kiếm gần đây',
      'savedPlaces': 'Địa điểm đã lưu',
      'tripHistory': 'Lịch sử chuyến đi',
      'settings': 'Cài đặt',
      'activeIncidents': 'Cảnh báo đang hoạt động',
      'currentSpeed': 'Tốc độ hiện tại',
      'speedLimit': 'Giới hạn tốc độ',
      'keepAwake': 'Giữ màn hình sáng khi dẫn đường',
      'pushNotifications': 'Thông báo đẩy',
      'language': 'Ngôn ngữ',
      'theme': 'Giao diện',
      'navigationReady': 'Sẵn sàng dẫn đường',
      'routePreview': 'Xem trước tuyến đường',
      'quickStops': 'Điểm dừng nhanh',
      'optimizeStops': 'Tối ưu điểm dừng',
      'nextTurn': 'Hướng rẽ tiếp theo',
      'activeAlerts': 'Cảnh báo đang hoạt động',
      'endSession': 'Kết thúc chuyến đi',
      'autoReroute': 'Sẵn sàng đổi tuyến',
      'savedPlacesTitle': 'Địa điểm đã lưu',
      'tripHistoryTitle': 'Lịch sử chuyến đi',
      'searchHint': 'Bến Thành, cây xăng, bãi giữ xe...',
      'routeFallback': 'Chưa có tuyến đường nào được chọn',
      'mapLoading': 'Đang tải lớp bản đồ',
      'mapFallbackActive': 'Đang dùng lớp bản đồ dự phòng',
      'mapReady': 'Bản đồ đã sẵn sàng',
      'mapProvider': 'Nhà cung cấp bản đồ',
      'routeWarnings': 'Cảnh báo trên tuyến',
      'mapPoweredBy': 'Nền bản đồ',
      'cleanRide': 'Tuyến sạch',
      'balancedRoute': 'Tuyến cân bằng',
      'avoidSlowdowns': 'Ưu tiên tránh chậm',
      'monitorAlerts': 'Theo dõi cảnh báo',
    },
  };

  String text(String key) =>
      _localizedValues[locale.languageCode]?[key] ??
      _localizedValues['en']![key] ??
      key;

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );

    return localizations ?? AppLocalizations(const Locale('en'));
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'vi'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}
