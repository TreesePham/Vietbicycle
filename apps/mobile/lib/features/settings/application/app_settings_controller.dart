import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettingsState {
  const AppSettingsState({
    required this.themeMode,
    required this.locale,
    required this.keepScreenAwake,
    required this.pushNotificationsEnabled,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final bool keepScreenAwake;
  final bool pushNotificationsEnabled;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? keepScreenAwake,
    bool? pushNotificationsEnabled,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      pushNotificationsEnabled:
          pushNotificationsEnabled ?? this.pushNotificationsEnabled,
    );
  }
}

class AppSettingsController extends StateNotifier<AppSettingsState> {
  AppSettingsController()
      : super(
          const AppSettingsState(
            themeMode: ThemeMode.system,
            locale: Locale('vi'),
            keepScreenAwake: true,
            pushNotificationsEnabled: true,
          ),
        );

  void setThemeMode(ThemeMode value) {
    state = state.copyWith(themeMode: value);
  }

  void setLocale(Locale value) {
    state = state.copyWith(locale: value);
  }

  void toggleKeepScreenAwake(bool value) {
    state = state.copyWith(keepScreenAwake: value);
  }

  void togglePushNotifications(bool value) {
    state = state.copyWith(pushNotificationsEnabled: value);
  }
}

final appSettingsControllerProvider =
    StateNotifierProvider<AppSettingsController, AppSettingsState>(
  (ref) => AppSettingsController(),
);
