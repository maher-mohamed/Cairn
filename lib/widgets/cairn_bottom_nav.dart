import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_typography.dart';
import 'cairn_glass.dart';

enum CairnTab { home, teams, project, learn, profile }

/// A compact floating glass navigation sized for phone screens.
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
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 7),
        child: SizedBox(
          // Keep the Scaffold bottom slot intrinsic; an unconstrained Center
          // here can expand vertically and cover the page content.
          height: 60,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: CairnGlassPanel(
                padding: const EdgeInsets.all(3),
                radius: 21,
                child: SizedBox(
                  height: 54,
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
                              borderRadius: BorderRadius.circular(16),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 230),
                                curve: Curves.easeOutCubic,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? CairnColors.primary
                                          .withValues(alpha: 0.12)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  border: active
                                      ? Border.all(
                                          color: CairnColors.primary
                                              .withValues(alpha: 0.17),
                                          width: 0.8,
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: active ? 1.04 : 1,
                                      duration:
                                          const Duration(milliseconds: 230),
                                      curve: Curves.easeOutCubic,
                                      child: Icon(
                                        item.icon,
                                        size: 20,
                                        color: active
                                            ? CairnColors.primary
                                            : CairnColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AnimatedDefaultTextStyle(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      style: CairnTypography.navLabel(
                                        active: active,
                                      ).copyWith(fontSize: 10.5, height: 1.1),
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
