import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../navigation/application/navigation_controller.dart';

class SavedPlacesScreen extends ConsumerWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedPlaces = ref.watch(navigationControllerProvider).savedPlaces;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('savedPlacesTitle'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: savedPlaces.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final place = savedPlaces[index];
          return ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            leading: CircleAvatar(
              child: Icon(
                place.kind == 'home'
                    ? Icons.home_outlined
                    : place.kind == 'work'
                        ? Icons.work_outline
                        : Icons.place_outlined,
              ),
            ),
            title: Text(place.label),
            subtitle: Text(place.address),
            trailing: const Icon(Icons.chevron_right),
          );
        },
      ),
    );
  }
}
