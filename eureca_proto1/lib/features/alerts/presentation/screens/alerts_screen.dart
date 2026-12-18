import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/alerts_provider.dart';
import '../widgets/alert_list_card.dart';

/// Chronological health alerts screen (`/alerts`) with "Entendido" ACK action.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsProvider);

    return alertsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'No s’han pogut carregar els avisos',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(err.toString()),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(alertsProvider.notifier).refresh(),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
      data: (alerts) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Avisos i notificacions',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Confirma els avisos per aturar l’escalament automàtic al 112.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Actualitzar avisos',
                  onPressed: () => ref.read(alertsProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (alerts.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: const Center(
                  child: Text(
                    'No tens avisos registrats.',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
                  ),
                ),
              )
            else
              ...alerts.map(
                (alert) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AlertListCard(
                    alert: alert,
                    onAcknowledge: () => ref
                        .read(alertsProvider.notifier)
                        .acknowledgeAlert(alert.id),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
