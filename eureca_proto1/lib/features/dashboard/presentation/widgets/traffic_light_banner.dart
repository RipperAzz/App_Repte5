import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/enums/health_enums.dart';

/// Prominent high-contrast traffic-light status banner for `/home`.
class TrafficLightBanner extends StatelessWidget {
  const TrafficLightBanner({
    super.key,
    required this.status,
    required this.headline,
    required this.recommendation,
  });

  final HealthStatus status;
  final String headline;
  final String recommendation;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteFor(status);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: 'Estado general: ${status.displayLabel}. $headline. $recommendation',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.border, width: 2.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _TrafficLightIndicator(activeStatus: status),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status.displayLabel.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        headline,
                        style: textTheme.headlineMedium?.copyWith(
                          color: palette.foreground,
                          fontSize: 23,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: palette.border.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(palette.icon, color: palette.accent, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      recommendation,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrafficLightIndicator extends StatelessWidget {
  const _TrafficLightIndicator({required this.activeStatus});

  final HealthStatus activeStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LightDot(
            color: const Color(0xFFEA4335),
            active: activeStatus == HealthStatus.red,
          ),
          const SizedBox(height: 6),
          _LightDot(
            color: const Color(0xFFFBBC04),
            active: activeStatus == HealthStatus.amber,
          ),
          const SizedBox(height: 6),
          _LightDot(
            color: const Color(0xFF34A853),
            active: activeStatus == HealthStatus.green,
          ),
        ],
      ),
    );
  }
}

class _LightDot extends StatelessWidget {
  const _LightDot({required this.color, required this.active});

  final Color color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? color : color.withValues(alpha: 0.22),
        border: Border.all(
          color: active ? Colors.white : Colors.transparent,
          width: 2,
        ),
      ),
    );
  }
}
