import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/trends_provider.dart';
import '../widgets/trend_chart_card.dart';
import '../widgets/window_selector.dart';

/// Historical trends screen (`/trends`) with 24h / 7d / 30d window selector.
class TrendsScreen extends ConsumerWidget {
  const TrendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(selectedTrendWindowProvider);
    final metric = ref.watch(selectedTrendMetricProvider);
    final historyAsync = ref.watch(historyProvider(window));

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
      children: [
        const Text(
          'Evolució biomètrica',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Analitza les tendències de temperatura, pols, respiració i BioZ.',
          style: TextStyle(
            fontSize: 13.5,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        WindowSelector(
          selected: window,
          onSelected: (next) =>
              ref.read(selectedTrendWindowProvider.notifier).select(next),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TrendMetricKind.values.map((kind) {
            final selected = kind == metric;
            return ChoiceChip(
              label: Text(kind.label),
              selected: selected,
              onSelected: (_) =>
                  ref.read(selectedTrendMetricProvider.notifier).select(kind),
              selectedColor: AppTheme.primaryPlum,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        historyAsync.when(
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (err, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'No s’ha pogut carregar l’històric',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(err.toString()),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(historyProvider(window)),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
          data: (readings) => TrendChartCard(
            readings: readings,
            metric: metric,
            window: window,
          ),
        ),
      ],
    );
  }
}
