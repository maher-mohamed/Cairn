import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import 'cairn_glass.dart';

enum CairnTab { home, teams, project, learn, profile }

/// A full-size floating glass navigation sized for everyday phone use.
class CairnBottomNav extends StatelessWidget {
  const CairnBottomNav({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
  });

  final CairnTab currentTab;
  final ValueChanged<CairnTab> onSelectTab;

  static const _items = <_NavItemData>[
    _NavItemData(CairnTab.home, 'Home', Icons.home_outlined),
    _NavItemData(CairnTab.teams, 'Teams', Icons.people_outline_rounded),
    _NavItemData(CairnTab.project, 'Project', Icons.grid_view_rounded),
    _NavItemData(CairnTab.learn, 'Learn', Icons.auto_stories_outlined),
    _NavItemData(CairnTab.profile, 'Profile', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 0, 13, 8),
        child: SizedBox(
          height: CairnSpacing.bottomNavSlotHeight,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: CairnGlassPanel(
                padding: const EdgeInsets.all(4),
                radius: CairnRadius.floatingBar,
                child: SizedBox(
                  height: CairnSpacing.bottomNavHeight,
                  child: Row(
                    children: _items.map((item) {
                      final active = item.tab == currentTab;
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: active,
                          label: item.label,
                          child: Tooltip(
                            message: item.label,
                            child: InkWell(
                              onTap: () => onSelectTab(item.tab),
                              borderRadius: BorderRadius.circular(19),
                              child: AnimatedContainer(
                                duration: CairnMotion.control,
                                curve: Curves.easeOutCubic,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? CairnColors.primary
                                          .withValues(alpha: 0.14)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(19),
                                  border: active
                                      ? Border.all(
                                          color: CairnColors.primary
                                              .withValues(alpha: 0.22),
                                          width: 0.9,
                                        )
                                      : null,
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: CairnColors.primary
                                                .withValues(alpha: 0.09),
                                            blurRadius: 16,
                                            spreadRadius: -6,
                                          ),
                                        ]
                                      : const [],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: active ? 1.12 : 1,
                                      duration: CairnMotion.control,
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        item.icon,
                                        size: 22,
                                        color: active
                                            ? CairnColors.primary
                                            : CairnColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    AnimatedDefaultTextStyle(
                                      duration: CairnMotion.fast,
                                      style: CairnTypography.navLabel(
                                        active: active,
                                      ).copyWith(fontSize: 11.5, height: 1.1),
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData(this.tab, this.label, this.icon);
  final CairnTab tab;
  final String label;
  final IconData icon;
}
