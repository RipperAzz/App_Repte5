import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/metric_summary_model.dart';
import '../../domain/enums/health_enums.dart';

/// Displays one biological parameter with personal baseline comparison.
class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.metric});

  final MetricSummaryModel metric;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteFor(metric.status);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: metric.status == HealthStatus.green
              ? AppTheme.divider
              : palette.border,
          width: metric.status == HealthStatus.green ? 1.5 : 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.border.withValues(alpha: 0.5)),
              ),
              child: Icon(_iconForKey(metric.key), color: palette.accent, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(metric.label, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    _baselineSummary(metric),
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _primaryValueText(metric),
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: palette.badgeBackground,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: palette.border.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    metric.status.displayLabel,
                    style: TextStyle(
                      color: palette.foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForKey(String key) {
    return switch (key) {
      'temp_c' => Icons.thermostat_rounded,
      'hr_bpm' => Icons.favorite_rounded,
      'resp_rpm' => Icons.air_rounded,
      'activity_level' => Icons.directions_walk_rounded,
      'dehydration_index' => Icons.water_drop_rounded,
      _ => Icons.monitor_heart_rounded,
    };
  }

  String _primaryValueText(MetricSummaryModel m) {
    if (m.displayValue != null && m.displayValue!.isNotEmpty) {
      return m.displayValue!;
    }
    final formatted = _formatNumber(m.value, m.key);
    return m.unit.isEmpty ? formatted : '$formatted ${m.unit}';
  }

  String _baselineSummary(MetricSummaryModel m) {
    if (m.key == 'activity_level') {
      return 'Actividad habitual: ligera';
    }
    if (m.key == 'dehydration_index') {
      final valuePct = m.value.toStringAsFixed(0);
      final basePct = m.baseline.toStringAsFixed(0);
      return 'Índice: $valuePct% (habitual $basePct%)';
    }
    final base = _formatNumber(m.baseline, m.key);
    final sign = m.delta >= 0 ? '+' : '';
    final delta = _formatNumber(m.delta, m.key);
    return 'Habitual: $base ${m.unit} ($sign$delta)';
  }

  String _formatNumber(double val, String key) {
    if (key == 'temp_c') {
      return val.toStringAsFixed(1);
    }
    return val.toStringAsFixed(0);
  }
}
