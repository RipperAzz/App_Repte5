import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/data/models/biometric_reading_model.dart';
import '../../../dashboard/domain/enums/health_enums.dart';
import '../providers/trends_provider.dart';

/// Clean `fl_chart` graph showing personal baseline band and historical readings.
class TrendChartCard extends StatelessWidget {
  const TrendChartCard({
    super.key,
    required this.readings,
    required this.metric,
    required this.window,
  });

  final List<BiometricReadingModel> readings;
  final TrendMetricKind metric;
  final TrendWindow window;

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('No hay lecturas disponibles para este periodo.'),
          ),
        ),
      );
    }

    final spots = List<FlSpot>.generate(
      readings.length,
      (i) => FlSpot(i.toDouble(), metric.extractValue(readings[i])),
    );

    final allValues = [
      ...spots.map((s) => s.y),
      metric.normalMin,
      metric.normalMax,
      metric.baseline,
    ];
    final minVal = allValues.reduce(math.min);
    final maxVal = allValues.reduce(math.max);
    final padding = math.max(0.5, (maxVal - minVal) * 0.2);
    final minY = minVal - padding;
    final maxY = maxVal + padding;
    final latest = readings.last;
    final latestVal = metric.extractValue(latest);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metric.label,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tu línea base habitual: ${_format(metric.baseline)} ${metric.unit}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${_format(latestVal)} ${metric.unit}',
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _LegendDot(
                  color: AppTheme.primaryBlue,
                  label: 'Medición pulsera',
                ),
                const SizedBox(width: 16),
                _LegendDot(
                  color: AppTheme.greenPalette.accent,
                  label: 'Franja habitual',
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 230,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: math.max(1, readings.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  clipData: const FlClipData.all(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: Color(0xFFE2E8F0),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      left: BorderSide(color: AppTheme.divider),
                      bottom: BorderSide(color: AppTheme.divider),
                    ),
                  ),
                  rangeAnnotations: RangeAnnotations(
                    horizontalRangeAnnotations: [
                      HorizontalRangeAnnotation(
                        y1: metric.normalMin,
                        y2: metric.normalMax,
                        color: AppTheme.greenPalette.accent.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ],
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: metric.baseline,
                        color: AppTheme.greenPalette.accent,
                        strokeWidth: 2,
                        dashArray: const [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          style: TextStyle(
                            color: AppTheme.greenPalette.foreground,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                          labelResolver: (_) => 'Línea base',
                        ),
                      ),
                    ],
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 46,
                        getTitlesWidget: (value, meta) {
                          if (value == meta.min || value == meta.max) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            _format(value),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: math.max(1, (readings.length / 4).floorToDouble()),
                        getTitlesWidget: (value, _) {
                          final index = value.round();
                          if (index < 0 || index >= readings.length) {
                            return const SizedBox.shrink();
                          }
                          final dt = readings[index].measuredAt.toLocal();
                          final text = window == TrendWindow.h24
                              ? DateFormat('HH:mm').format(dt)
                              : DateFormat('dd/MM').format(dt);
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              text,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: AppTheme.primaryBlue,
                      barWidth: 3.5,
                      dotData: FlDotData(
                        show: readings.length <= 28,
                        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                          radius: 3,
                          color: AppTheme.primaryBlue,
                          strokeWidth: 1.5,
                          strokeColor: Colors.white,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Última lectura medida a las ${DateFormat('HH:mm').format(latest.measuredAt.toLocal())} '
              '(recibida a las ${DateFormat('HH:mm').format(latest.receivedAt.toLocal())}).',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  String _format(double value) {
    return metric == TrendMetricKind.temperature
        ? value.toStringAsFixed(1)
        : value.toStringAsFixed(0);
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
