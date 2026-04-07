import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';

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
    final edgeInsets = compact
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
        : const EdgeInsets.all(18);
    final borderRadius = compact ? 20.0 : 24.0;
    final speedStyle = compact
        ? Theme.of(context).textTheme.headlineLarge
        : Theme.of(context).textTheme.displayMedium;
    final unitBottomPadding = compact ? 4.0 : 10.0;

    return Container(
      padding: edgeInsets,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: overSpeed ? const Color(0xFFD93025) : Colors.transparent,
          width: 1.5,
        ),
      ),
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
          SizedBox(height: compact ? 6 : 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currentSpeedKph.toStringAsFixed(0),
                style: speedStyle?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: overSpeed
                          ? const Color(0xFFD93025)
                          : const Color(0xFF1A73E8),
                    ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: EdgeInsets.only(bottom: unitBottomPadding),
                child: Text(
                  'km/h',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF5F6368),
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 6 : 10),
          Text(
            '${l10n.text('speedLimit')} $speedLimitKph km/h',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF5F6368),
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
