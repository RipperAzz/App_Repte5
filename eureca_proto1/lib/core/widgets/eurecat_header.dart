import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Shared Eurecat dark-plum gradient header matching the UI mockups.
class EurecatHeader extends StatelessWidget {
  const EurecatHeader({
    super.key,
    this.isAuthHeader = false,
    this.isProfileActive = false,
    this.onProfileTap,
    this.activeMainTabIndex,
    this.onMainTabSelected,
  });

  final bool isAuthHeader;
  final bool isProfileActive;
  final VoidCallback? onProfileTap;

  /// 0 = Malalties, 1 = Esports, 2 = La meva salut, null = outside 3-tab view
  final int? activeMainTabIndex;
  final ValueChanged<int>? onMainTabSelected;

  @override
  Widget build(BuildContext context) {
    if (isAuthHeader) {
      return Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                        children: [
                          TextSpan(
                            text: 'eureca',
                            style: TextStyle(color: Color(0xFF845EF7)),
                          ),
                          TextSpan(
                            text: 't',
                            style: TextStyle(color: Color(0xFFE599F7)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'BETTER TO PREDICT AND\nTO CORRECT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(Icons.circle, size: 6, color: AppTheme.goldTag),
                    SizedBox(width: 8),
                    Text(
                      'EL TEU ESPAI DE SALUT',
                      style: TextStyle(
                        color: AppTheme.goldTag,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Eurecat',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'EL TEU ESPAI DE SALUT',
                          style: TextStyle(
                            color: AppTheme.goldTag,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: onProfileTap,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isProfileActive ? 12 : 9,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: isProfileActive ? 0.16 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.account_circle_outlined,
                            color: Colors.white,
                            size: 19,
                          ),
                          if (isProfileActive) ...[
                            const SizedBox(width: 7),
                            const Text(
                              'El meu perfil',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onMainTabSelected != null)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: AppTheme.divider, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _TopTabPill(
                  label: 'Malalties',
                  selected: activeMainTabIndex == 0,
                  onTap: () => onMainTabSelected!(0),
                ),
                const SizedBox(width: 6),
                _TopTabPill(
                  label: 'Esports',
                  selected: activeMainTabIndex == 1,
                  onTap: () => onMainTabSelected!(1),
                ),
                const SizedBox(width: 6),
                _TopTabPill(
                  label: 'La meva salut',
                  selected: activeMainTabIndex == 2,
                  onTap: () => onMainTabSelected!(2),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TopTabPill extends StatelessWidget {
  const _TopTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppTheme.sagePill : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppTheme.sageText : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
