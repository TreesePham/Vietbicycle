import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../features/navigation/domain/navigation_models.dart';

class RouteOptionCard extends StatelessWidget {
  const RouteOptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final RouteOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = selected ? Colors.white : const Color(0xFF1A73E8);
    final warningCount = option.warnings.length;
    final routeFootnote = warningCount == 0
        ? l10n.text('balancedRoute')
        : option.warnings.any((warning) => warning.rerouteRecommended)
        ? l10n.text('avoidSlowdowns')
        : l10n.text('monitorAlerts');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1A73E8) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? const Color(0xFF1A73E8)
                : const Color(0xFFDADCE0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.16)
                    : const Color(0xFFE8F0FE),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                warningCount == 0
                    ? l10n.text('cleanRide')
                    : '$warningCount ${l10n.text('routeWarnings')}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              option.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: selected ? Colors.white : const Color(0xFF1F1F1F),
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              option.durationText,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${option.distanceText} · ${option.delayText}',
              style: TextStyle(
                color: selected ? Colors.white70 : const Color(0xFF5F6368),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.alt_route_rounded,
                  size: 18,
                  color: selected ? Colors.white70 : const Color(0xFF5F6368),
                ),
                const SizedBox(width: 6),
                Text(
                  routeFootnote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: selected ? Colors.white70 : const Color(0xFF5F6368),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
