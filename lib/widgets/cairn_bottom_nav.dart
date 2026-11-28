import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Bottom navigation bar matching the 5-tab bar in `CAIRN · Reusable UI.png`
/// and all main app screens (`Home`, `Teams`, `Project`, `Learn`, `Profile`).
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
    _NavItemData(CairnTab.project, 'Project', Icons.playlist_add_check_rounded),
    _NavItemData(CairnTab.learn, 'Learn', Icons.menu_book_outlined),
    _NavItemData(CairnTab.profile, 'Profile', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CairnColors.surface,
        border: Border(
          top: BorderSide(color: CairnColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: CairnSpacing.bottomNavHeight,
          child: Row(
            children: _items.map((item) {
              final active = item.tab == currentTab;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelectTab(item.tab),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: 22,
                        color: active
                            ? CairnColors.primary
                            : CairnColors.textSecondary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: CairnTypography.navLabel(active: active),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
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
