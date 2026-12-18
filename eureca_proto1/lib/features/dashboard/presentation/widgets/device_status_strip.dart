import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/dashboard_snapshot_model.dart';

/// Displays bracelet connectivity, battery, measuredAt, and receivedAt times.
class DeviceStatusStrip extends StatelessWidget {
  const DeviceStatusStrip({super.key, required this.device});

  final DeviceStatusModel device;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final measuredLocal = device.lastMeasuredAt.toLocal();
    final syncedLocal = device.lastSyncedAt.toLocal();
    final stale = device.isStale();

    return Card(
      color: AppTheme.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  device.online ? Icons.watch_rounded : Icons.watch_off_rounded,
                  color: device.online
                      ? AppTheme.greenPalette.accent
                      : AppTheme.redPalette.accent,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    device.online
                        ? 'Pulsera conectada vía satélite / red'
                        : 'Pulsera sin conexión reciente',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: device.batteryPct <= 20
                        ? AppTheme.amberPalette.background
                        : AppTheme.unknownPalette.badgeBackground,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        device.batteryPct <= 20
                            ? Icons.battery_alert_rounded
                            : Icons.battery_5_bar_rounded,
                        size: 16,
                        color: device.batteryPct <= 20
                            ? AppTheme.amberPalette.accent
                            : AppTheme.textPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${device.batteryPct}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _TimeBadge(
                  icon: Icons.sensors_rounded,
                  label: 'Medido por pulsera: ${timeFormat.format(measuredLocal)}',
                  highlightWarning: stale,
                ),
                _TimeBadge(
                  icon: Icons.cloud_done_rounded,
                  label: 'Recibido en servidor: ${timeFormat.format(syncedLocal)}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeBadge extends StatelessWidget {
  const _TimeBadge({
    required this.icon,
    required this.label,
    this.highlightWarning = false,
  });

  final IconData icon;
  final String label;
  final bool highlightWarning;

  @override
  Widget build(BuildContext context) {
    final color = highlightWarning
        ? AppTheme.amberPalette.foreground
        : AppTheme.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: highlightWarning ? FontWeight.w700 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
