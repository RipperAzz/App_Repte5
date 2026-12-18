import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../providers/dashboard_provider.dart';

/// Interactive scenario bar for Mock mode or live FastAPI telemetry simulation.
class DemoScenarioBar extends ConsumerWidget {
  const DemoScenarioBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoControllerProvider);
    final controller = ref.read(demoControllerProvider.notifier);

    return Card(
      color: const Color(0xFFF4F1F8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFD5CCE0), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.sensors_rounded,
                  size: 19,
                  color: AppTheme.primaryPlum,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    demoState.isMockMode
                        ? 'Simulador local (Mode Mock)'
                        : 'Simulador polsera -> FastAPI (En directe)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (demoState.isMockMode)
                  FilledButton.tonalIcon(
                    onPressed: controller.toggleAutoDemo,
                    icon: Icon(
                      demoState.isAutoDemoRunning
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                      size: 18,
                    ),
                    label: Text(
                      demoState.isAutoDemoRunning ? 'Aturar' : 'Auto-demo',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(40, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      textStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DemoScenario.values.map((scenario) {
                final selected =
                    demoState.isMockMode && demoState.selectedScenario == scenario;
                final label = switch (scenario) {
                  DemoScenario.normalGreen => 'Normal (Verd)',
                  DemoScenario.dehydrationAmber => 'Deshidratació (Blau)',
                  DemoScenario.criticalRed => 'Emergència (Vermell)',
                  DemoScenario.staleOffline => 'Bateria baixa (Àmbar)',
                };

                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) async {
                    if (demoState.isMockMode) {
                      controller.selectScenario(scenario);
                    } else {
                      try {
                        await controller.triggerLiveScenario(scenario);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Lectura "$label" enviada a FastAPI.'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error enviant lectura: $e')),
                          );
                        }
                      }
                    }
                  },
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppTheme.textPrimary,
                  ),
                  selectedColor: AppTheme.primaryPlum,
                  backgroundColor: Colors.white,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
