import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Medical conditions checklist matching the `Malalties` mockup.
class MalaltiesScreen extends ConsumerWidget {
  const MalaltiesScreen({super.key});

  static const List<String> _primaryConditions = [
    'Asma',
    'Cardiopaties congènites',
    'Risc cardiovascular',
  ];

  static const List<String> _allergySubConditions = [
    'Al·lèrgies respiratòries',
    'Al·lèrgies alimentàries',
    'Altres',
  ];

  Future<void> _toggleCondition(
    BuildContext context,
    WidgetRef ref,
    List<String> current,
    String item,
    bool selected,
  ) async {
    final next = List<String>.from(current);
    final existingIdx = next.indexWhere(
      (e) => e.toLowerCase() == item.toLowerCase(),
    );
    if (selected && existingIdx == -1) {
      next.add(item);
    } else if (!selected && existingIdx != -1) {
      next.removeAt(existingIdx);
    }

    try {
      await ref.read(authProvider.notifier).updateUserProfile(diseases: next);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error desant malalties: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value?.user;
    final selectedDiseases = user?.diseases ?? const <String>[];

    bool isChecked(String label) =>
        selectedDiseases.any((d) => d.toLowerCase() == label.toLowerCase());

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
                    'Malalties',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Marca les condicions de salut que corresponguin.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.sagePill,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '7 opcions',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.sageText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider, width: 1.2),
          ),
          child: Column(
            children: [
              for (var i = 0; i < _primaryConditions.length; i++) ...[
                _ConditionRow(
                  label: _primaryConditions[i],
                  checked: isChecked(_primaryConditions[i]),
                  onChanged: (val) => _toggleCondition(
                    context,
                    ref,
                    selectedDiseases,
                    _primaryConditions[i],
                    val,
                  ),
                ),
                const Divider(height: 1),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Al·lèrgia crònica',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              for (var i = 0; i < _allergySubConditions.length; i++) ...[
                _ConditionRow(
                  label: _allergySubConditions[i],
                  indented: true,
                  checked: isChecked(_allergySubConditions[i]),
                  onChanged: (val) => _toggleCondition(
                    context,
                    ref,
                    selectedDiseases,
                    _allergySubConditions[i],
                    val,
                  ),
                ),
                if (i < _allergySubConditions.length - 1)
                  const Divider(height: 1, indent: 26),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ConditionRow extends StatelessWidget {
  const _ConditionRow({
    required this.label,
    required this.checked,
    required this.onChanged,
    this.indented = false,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final bool indented;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: EdgeInsets.fromLTRB(indented ? 26 : 16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: checked,
                onChanged: (val) => onChanged(val ?? false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
