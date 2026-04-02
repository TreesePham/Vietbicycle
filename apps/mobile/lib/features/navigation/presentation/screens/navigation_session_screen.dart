import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/map_surface.dart';
import '../../../../shared/widgets/overlay_panel.dart';
import '../../../../shared/widgets/speed_panel.dart';
import '../../../navigation/application/navigation_controller.dart';

class NavigationSessionScreen extends ConsumerStatefulWidget {
  const NavigationSessionScreen({super.key});

  @override
  ConsumerState<NavigationSessionScreen> createState() =>
      _NavigationSessionScreenState();
}

class _NavigationSessionScreenState
    extends ConsumerState<NavigationSessionScreen> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(navigationControllerProvider);
    final controller = ref.read(navigationControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 430;

                    return MapSurface(
                      routePoints: state.selectedRoute?.points ?? const [],
                      incidents: state.incidents,
                      stops: state.stops,
                      currentLocation: state.currentLocation,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 18,
                            right: 18,
                            top: 18,
                            child: OverlayPanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.text('nextTurn').toUpperCase(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.1,
                                          color: const Color(0xFF5F6368),
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    state.nextInstruction,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            right: 18,
                            bottom: 18,
                            child: SpeedPanel(
                              currentSpeedKph: state.currentSpeedKph,
                              speedLimitKph: state.speedLimitKph,
                              compact: true,
                            ),
                          ),
                          Positioned(
                            left: 18,
                            right: compact ? 18 : 188,
                            bottom: compact ? 140 : 18,
                            child: OverlayPanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.text('activeAlerts').toUpperCase(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 10),
                                  if (state.incidents.isEmpty)
                                    Text(
                                      l10n.text('cleanRide'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: const Color(0xFF5F6368),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ...state.incidents.map(
                                    (incident) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 5,
                                            backgroundColor: incident.color,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              '${incident.title} · ${incident.detail}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium,
                                            ),
                                          ),
                                        ],
                                      ),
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
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        controller.stopNavigation();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.close),
                      label: Text(l10n.text('endSession')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: state.incidents.any(
                        (incident) => incident.rerouteRecommended,
                      )
                          ? () => controller.optimizeStops()
                          : null,
                      icon: const Icon(Icons.alt_route),
                      label: Text(l10n.text('autoReroute')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
