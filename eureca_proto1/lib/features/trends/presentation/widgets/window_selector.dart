import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/domain/enums/health_enums.dart';

/// Accessible segmented selector for 24h / 7d / 30d history windows.
class WindowSelector extends StatelessWidget {
  const WindowSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final TrendWindow selected;
  final ValueChanged<TrendWindow> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TrendWindow>(
      segments: TrendWindow.values
          .map(
            (w) => ButtonSegment<TrendWindow>(
              value: w,
              label: Text(
                w.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          )
          .toList(),
      selected: {selected},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          onSelected(selection.first);
        }
      },
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTheme.primaryBlue;
          }
          return Colors.white;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return AppTheme.textPrimary;
        }),
      ),
    );
  }
}
