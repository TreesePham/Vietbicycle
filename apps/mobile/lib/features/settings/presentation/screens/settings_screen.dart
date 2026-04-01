import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/app_settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appSettingsControllerProvider);
    final controller = ref.read(appSettingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Theme'),
                  subtitle: const Text('Day, night, or system'),
                  trailing: DropdownButton<ThemeMode>(
                    value: state.themeMode,
                    onChanged: (value) {
                      if (value != null) controller.setThemeMode(value);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Language'),
                  subtitle: const Text('Vietnamese or English'),
                  trailing: DropdownButton<Locale>(
                    value: state.locale,
                    onChanged: (value) {
                      if (value != null) controller.setLocale(value);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: Locale('vi'),
                        child: Text('Tiếng Việt'),
                      ),
                      DropdownMenuItem(
                        value: Locale('en'),
                        child: Text('English'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: state.keepScreenAwake,
                  onChanged: controller.toggleKeepScreenAwake,
                  title: const Text('Keep screen awake'),
                  subtitle: const Text('Required for active navigation mode'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: state.pushNotificationsEnabled,
                  onChanged: controller.togglePushNotifications,
                  title: const Text('Push notifications'),
                  subtitle: const Text('FCM-ready alerts for incidents and reroutes'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

