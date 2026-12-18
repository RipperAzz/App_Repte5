import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/dashboard_snapshot_model.dart';
import '../../data/models/metric_summary_model.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/demo_scenario_bar.dart';
import '../widgets/device_status_strip.dart';
import '../widgets/metric_card.dart';

/// Main `La meva salut` screen matching `Estat actual de salut` mockup + live FastAPI telemetry.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dashboardProvider);
    final user = ref.watch(authProvider).value?.user;

    return snapshotAsync.when(
      loading: () => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Carregant estat de salut...'),
          ],
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 50,
                color: AppTheme.redPalette.accent,
              ),
              const SizedBox(height: 12),
              Text(
                'No s’ha pogut carregar l’estat de salut',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    ref.read(demoControllerProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
      data: (snapshot) => _HomeContent(
        snapshot: snapshot,
        diseases: user?.diseases ?? const [],
        sports: user?.sports ?? const [],
        onRefresh: () => ref.read(demoControllerProvider.notifier).refresh(),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.snapshot,
    required this.diseases,
    required this.sports,
    required this.onRefresh,
  });

  final DashboardSnapshotModel snapshot;
  final List<String> diseases;
  final List<String> sports;
  final VoidCallback onRefresh;

  MetricSummaryModel? _findMetric(String key) {
    for (final m in snapshot.metrics) {
      if (m.key == key) return m;
    }
    return null;
  }

  List<String> _buildConditionsSummary() {
    final items = <String>[...diseases];
    if (sports.isEmpty) {
      items.add('Ets molt sedentari');
    }
    if (items.isEmpty) {
      items.add('Cap afecció marcada; continua registrant la teva activitat.');
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteFor(snapshot.overallStatus);
    final tempMetric = _findMetric('temp_c');
    final hrMetric = _findMetric('hr_bpm');
    final otherMetrics = snapshot.metrics
        .where((m) => m.key != 'temp_c' && m.key != 'hr_bpm')
        .toList();
    final conditions = _buildConditionsSummary();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estat actual de salut',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Consulta els teus indicadors de salut en un sol lloc.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Actualitzar lectures',
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (snapshot.fromCache) ...[
          _NoticeStrip(
            icon: Icons.offline_pin_rounded,
            text: 'Mostrant últimes dades desades sense connexió.',
            palette: AppTheme.unknownPalette,
          ),
          const SizedBox(height: 10),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border, width: 1.4),
          ),
          child: Row(
            children: [
              Icon(palette.icon, color: palette.accent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      snapshot.headline,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.foreground,
                      ),
                    ),
                    Text(
                      snapshot.recommendation,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.foreground.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.badgeBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  snapshot.overallStatus.displayLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: palette.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (snapshot.activeAlert != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.paletteFor(snapshot.activeAlert!.severity).background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.paletteFor(snapshot.activeAlert!.severity).border,
                width: 1.6,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snapshot.activeAlert!.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        snapshot.activeAlert!.message,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => context.go('/alerts'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(44, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Veure avisos'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        // "Possibles afeccions" card matching Screenshot 2
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.warningCardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.warningCardBorder, width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.warningBadgeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: AppTheme.warningText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Possibles afeccions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warningText,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warningBadgeBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Important',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warningText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Són exemples orientatius, no resultats personals ni un diagnòstic.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.warningText,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warningCardBorder),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < conditions.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            const Text(
                              '•',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.warningText,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                conditions[i],
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.warningText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < conditions.length - 1)
                        const Divider(
                          height: 1,
                          color: AppTheme.warningCardBorder,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Primary 2-column cards: Temperatura & Ritme cardíac (Screenshot 2)
        Row(
          children: [
            Expanded(
              child: _CompactVitalCard(
                icon: Icons.thermostat_rounded,
                iconBg: const Color(0xFFF3F1EA),
                iconColor: const Color(0xFF4F7980),
                title: 'Temperatura',
                valueText: tempMetric != null
                    ? '${tempMetric.value.toStringAsFixed(1)} °C'
                    : '-- °C',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _CompactVitalCard(
                icon: Icons.favorite_border_rounded,
                iconBg: const Color(0xFFF1EBF4),
                iconColor: AppTheme.primaryPlum,
                title: 'Ritme cardíac',
                valueText: hrMetric != null
                    ? '${hrMetric.value.toStringAsFixed(0)} bpm'
                    : '-- bpm',
              ),
            ),
          ],
        ),
        if (otherMetrics.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Altres indicadors de la polsera',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...otherMetrics.map(
            (metric) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MetricCard(metric: metric),
            ),
          ),
        ],
        const SizedBox(height: 4),
        DeviceStatusStrip(device: snapshot.device),
        const SizedBox(height: 14),
        const DemoScenarioBar(),
      ],
    );
  }
}

class _CompactVitalCard extends StatelessWidget {
  const _CompactVitalCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.valueText,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String valueText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valueText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.sageText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeStrip extends StatelessWidget {
  const _NoticeStrip({
    required this.icon,
    required this.text,
    required this.palette,
  });

  final IconData icon;
  final String text;
  final StatusPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: palette.foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: palette.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
