import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/health_alert_model.dart';

/// Displays one chronological health alert with plain-language guidance and ACK button.
class AlertListCard extends StatelessWidget {
  const AlertListCard({
    super.key,
    required this.alert,
    required this.onAcknowledge,
  });

  final HealthAlertModel alert;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteFor(alert.severity);
    final textTheme = Theme.of(context).textTheme;
    final dateFmt = DateFormat('dd/MM HH:mm');

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: alert.acknowledged ? AppTheme.divider : palette.border,
          width: alert.acknowledged ? 1.5 : 2.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: palette.badgeBackground,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(palette.icon, size: 16, color: palette.accent),
                      const SizedBox(width: 6),
                      Text(
                        alert.category.displayLabel,
                        style: TextStyle(
                          color: palette.foreground,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  dateFmt.format(alert.measuredAt.toLocal()),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(alert.title, style: textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(alert.message, style: textTheme.bodyLarge),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Qué hacer: ${alert.recommendation}',
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (alert.notifiedCaregiver)
                        _MetaChip(
                          icon: Icons.support_agent_rounded,
                          label: 'Cuidador avisado',
                          color: AppTheme.primaryBlue,
                        ),
                      _MetaChip(
                        icon: Icons.schedule_rounded,
                        label:
                            'Recibido ${DateFormat('HH:mm').format(alert.receivedAt.toLocal())}',
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (alert.acknowledged)
                  Chip(
                    avatar: Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.greenPalette.accent,
                      size: 18,
                    ),
                    label: const Text(
                      'Confirmado',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    backgroundColor: AppTheme.greenPalette.background,
                  )
                else
                  FilledButton(
                    onPressed: onAcknowledge,
                    child: const Text('Entendido'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
