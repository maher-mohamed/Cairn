import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_typography.dart';
import 'cairn_glass.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Floating glass navigation with a soft animated active state.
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
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: CairnGlassPanel(
          padding: EdgeInsets.zero,
          radius: 25,
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
                children: _items.map((item) {
                  final active = item.tab == currentTab;
                  return Expanded(
                    child: InkWell(
                      onTap: () => onSelectTab(item.tab),
                      borderRadius: BorderRadius.circular(19),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? CairnColors.primary.withValues(alpha: 0.13)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(19),
                          border: active
                              ? Border.all(
                                  color: CairnColors.primary
                                      .withValues(alpha: 0.16),
                                )
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: active ? 1.08 : 1,
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutBack,
                              child: Icon(
                                item.icon,
                                size: 21,
                                color: active
                                    ? CairnColors.primary
                                    : CairnColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 220),
                              style: CairnTypography.navLabel(active: active),
                              child: Text(item.label),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      );
}

class _NavItemData {
  const _NavItemData(this.tab, this.label, this.icon);
  final CairnTab tab;
  final String label;
  final IconData icon;
}
