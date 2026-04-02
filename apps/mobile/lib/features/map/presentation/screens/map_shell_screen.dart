import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/map_surface.dart';
import '../../../../shared/widgets/overlay_panel.dart';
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

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      readOnly: true,
                      onTap: () => context.push('/search'),
                      decoration: InputDecoration(
                        hintText: l10n.text('search'),
                        prefixIcon: const Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 430;
                    final routeSummary = state.stops.isEmpty
                        ? l10n.text('routeFallback')
                        : state.routeSummary;
                    final warnings = (state.selectedRoute?.warnings.isNotEmpty ?? false)
                        ? state.selectedRoute!.warnings
                        : state.incidents;

                    return MapSurface(
                      routePoints: state.selectedRoute?.points ?? const [],
                      incidents: state.incidents,
                      stops: state.stops,
                      currentLocation: state.currentLocation,
                      child: Stack(
                        children: [
                          Positioned(
                            right: 18,
                            top: 18,
                            child: SpeedPanel(
                              currentSpeedKph: state.currentSpeedKph,
                              speedLimitKph: state.speedLimitKph,
                              compact: true,
                            ),
                          ),
                          Positioned(
                            left: 18,
                            top: compact ? 116 : 18,
                            right: compact ? 18 : 188,
                            child: OverlayPanel(
                              padding: const EdgeInsets.all(16),
                              radius: 22,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.text('routePreview'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    routeSummary,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: const Color(0xFF5F6368)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 18,
                            right: 18,
                            bottom: 18,
                            child: OverlayPanel(
                              padding: const EdgeInsets.all(18),
                              radius: 28,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.text('previewRoutes'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(fontWeight: FontWeight.w800),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: state.stops.length >= 3
                                            ? controller.optimizeStops
                                            : null,
                                        icon: const Icon(Icons.auto_fix_high),
                                        label: Text(l10n.text('optimizeStops')),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    height: 156,
                                    child: state.routeOptions.isEmpty
                                        ? Center(
                                            child: Text(
                                              l10n.text('routeFallback'),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: const Color(0xFF5F6368),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          )
                                        : ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            itemBuilder: (context, index) {
                                              final option = state.routeOptions[index];
                                              return RouteOptionCard(
                                                option: option,
                                                selected:
                                                    state.selectedRouteId == option.id,
                                                onTap: () =>
                                                    controller.selectRoute(option.id),
                                              );
                                            },
                                            separatorBuilder: (_, __) =>
                                                const SizedBox(width: 12),
                                            itemCount: state.routeOptions.length,
                                          ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (warnings.isNotEmpty)
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: warnings
                                          .map(
                                            (incident) => Chip(
                                              avatar: CircleAvatar(
                                                backgroundColor: incident.color,
                                                radius: 6,
                                              ),
                                              label: Text(incident.title),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  if (warnings.isNotEmpty) const SizedBox(height: 14),
                                  if (state.isLoading)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 14),
                                      child: LinearProgressIndicator(),
                                    ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed: state.selectedRoute == null
                                          ? null
                                          : () {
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
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              NavigationBar(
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
            ],
          ),
        ),
      ),
    );
  }
}
