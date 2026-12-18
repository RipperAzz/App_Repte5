import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/user_profile_model.dart';

/// Card showing a caregiver contact and alert notification preferences.
class CaregiverCard extends StatelessWidget {
  const CaregiverCard({
    super.key,
    required this.caregiver,
    required this.sharingEnabled,
    required this.onToggleAmber,
    required this.onToggleRed,
    required this.onRemove,
  });

  final CaregiverContactModel caregiver;
  final bool sharingEnabled;
  final ValueChanged<bool> onToggleAmber;
  final ValueChanged<bool> onToggleRed;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFD3E3FD),
                  foregroundColor: AppTheme.primaryBlue,
                  child: const Icon(Icons.person_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(caregiver.name, style: textTheme.titleMedium),
                      Text(
                        '${caregiver.relation} · ${caregiver.phoneOrEmail}',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Eliminar contacto',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const Divider(height: 20),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Avisos de precaución (Ámbar)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              value: caregiver.receiveAmberAlerts,
              onChanged: sharingEnabled ? onToggleAmber : null,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Alertas críticas (Rojo)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              value: caregiver.receiveRedAlerts,
              onChanged: sharingEnabled ? onToggleRed : null,
            ),
          ],
        ),
      ),
    );
  }
}
