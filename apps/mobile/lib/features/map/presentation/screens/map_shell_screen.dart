import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/map_surface.dart';
import '../../../../shared/widgets/route_option_card.dart';
import '../../../../shared/widgets/speed_panel.dart';
import '../../../navigation/application/navigation_controller.dart';

class MapShellScreen extends ConsumerWidget {
  const MapShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(navigationControllerProvider);
    final controller = ref.read(navigationControllerProvider.notifier);
    final selectedWarnings = state.selectedRoute?.warnings ?? state.incidents;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MapSurface(
              routePoints: state.selectedRoute?.points ?? const [],
              incidents: state.incidents,
              stops: state.stops,
              currentLocation: state.currentLocation,
              child: const SizedBox.shrink(),
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 14,
                  left: 14,
                  right: 14,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/search'),
                          child: AbsorbPointer(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: l10n.text('search'),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.96),
                                prefixIcon: const Icon(Icons.search),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.96),
                          foregroundColor: const Color(0xFF3C4043),
                        ),
                        onPressed: () => context.push('/settings'),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 86,
                  left: 14,
                  right: 158,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.text('routePreview'),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.routeSummary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF5F6368),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 86,
                  right: 14,
                  child: SpeedPanel(
                    currentSpeedKph: state.currentSpeedKph,
                    speedLimitKph: state.speedLimitKph,
                    compact: true,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 98,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.97),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 44,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xFFDADCE0),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.text('previewRoutes'),
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: controller.optimizeStops,
                                icon: const Icon(Icons.auto_fix_high),
                                label: Text(l10n.text('optimizeStops')),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 112,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                final option = state.routeOptions[index];
                                return RouteOptionCard(
                                  option: option,
                                  selected: state.selectedRouteId == option.id,
                                  onTap: () => controller.selectRoute(option.id),
                                );
                              },
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemCount: state.routeOptions.length,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (selectedWarnings.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: selectedWarnings
                                  .map(
                                    (incident) => ActionChip(
                                      backgroundColor: const Color(0xFFF8F9FA),
                                      side: BorderSide.none,
                                      avatar: CircleAvatar(
                                        radius: 5,
                                        backgroundColor: incident.color,
                                      ),
                                      label: Text(incident.title),
                                      onPressed: () {},
                                    ),
                                  )
                                  .toList(),
                            ),
                          if (state.isLoading)
                            const Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: LinearProgressIndicator(),
                            ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: const Color(0xFF1A73E8),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                controller.startNavigation();
                                context.push('/navigation');
                              },
                              icon: const Icon(Icons.navigation_rounded),
                              label: Text(l10n.text('startTrip')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: NavigationBar(
                      backgroundColor: Colors.white.withValues(alpha: 0.96),
                      indicatorColor: const Color(0xFFD2E3FC),
                      selectedIndex: 0,
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.map_outlined),
                          label: l10n.text('map'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.bookmarks_outlined),
                          label: l10n.text('savedPlaces'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.route_outlined),
                          label: l10n.text('tripHistory'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.settings_outlined),
                          label: l10n.text('settings'),
                        ),
                      ],
                      onDestinationSelected: (index) {
                        if (index == 1) context.push('/places');
                        if (index == 2) context.push('/trips');
                        if (index == 3) context.push('/settings');
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
