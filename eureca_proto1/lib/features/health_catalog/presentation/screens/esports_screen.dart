import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// 17-option sports selector matching the `Esports` 2-column mockup.
class EsportsScreen extends ConsumerWidget {
  const EsportsScreen({super.key});

  static const List<String> leftSports = [
    'Córrer',
    'Caminar',
    'Saltar',
    'Ciclisme',
    'Futbol',
    'Bàsquet',
    'Bàdminton',
    'Tennis',
    'Pàdel',
  ];

  static const List<String> rightSports = [
    'Natació',
    'Handbol',
    'Voleibol',
    'Esquí',
    'Snowboard',
    'Gimnàstica',
    'Arts marcials',
    'Esports de motor',
  ];

  Future<void> _toggleSport(
    BuildContext context,
    WidgetRef ref,
    List<String> current,
    String sport,
    bool selected,
  ) async {
    final next = List<String>.from(current);
    final idx = next.indexWhere((s) => s.toLowerCase() == sport.toLowerCase());
    if (selected && idx == -1) {
      next.add(sport);
    } else if (!selected && idx != -1) {
      next.removeAt(idx);
    }

    try {
      await ref.read(authProvider.notifier).updateUserProfile(sports: next);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error desant esports: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value?.user;
    final selectedSports = user?.sports ?? const <String>[];

    bool isChecked(String label) =>
        selectedSports.any((s) => s.toLowerCase() == label.toLowerCase());

    final rowCount = leftSports.length;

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
                    'Esports',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Marca les activitats físiques que practiques.',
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
                '17 opcions',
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
              for (var i = 0; i < rowCount; i++) ...[
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _SportCell(
                          label: leftSports[i],
                          checked: isChecked(leftSports[i]),
                          onChanged: (val) => _toggleSport(
                            context,
                            ref,
                            selectedSports,
                            leftSports[i],
                            val,
                          ),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: i < rightSports.length
                            ? _SportCell(
                                label: rightSports[i],
                                checked: isChecked(rightSports[i]),
                                onChanged: (val) => _toggleSport(
                                  context,
                                  ref,
                                  selectedSports,
                                  rightSports[i],
                                  val,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
                if (i < rowCount - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SportCell extends StatelessWidget {
  const _SportCell({
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 22,
              height: 22,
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
