import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';
import 'overlay_panel.dart';

class SpeedPanel extends StatelessWidget {
  const SpeedPanel({
    super.key,
    required this.currentSpeedKph,
    required this.speedLimitKph,
    this.compact = false,
  });

  final double currentSpeedKph;
  final int speedLimitKph;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final overSpeed = currentSpeedKph > speedLimitKph;
    final l10n = AppLocalizations.of(context);
    final accent = overSpeed ? const Color(0xFFD93025) : const Color(0xFF1A73E8);

    return SizedBox(
      width: compact ? 152 : 176,
      child: OverlayPanel(
        padding: EdgeInsets.all(compact ? 14 : 18),
        radius: compact ? 22 : 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.text('currentSpeed').toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: const Color(0xFF5F6368),
                  ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currentSpeedKph.toStringAsFixed(0),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: accent,
                        height: 0.95,
                      ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'km/h',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: const Color(0xFF5F6368),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${l10n.text('speedLimit')} $speedLimitKph km/h',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
