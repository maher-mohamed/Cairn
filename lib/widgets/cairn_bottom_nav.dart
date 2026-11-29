import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import 'cairn_glass.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Floating, sculpted glass navigation for the main Cairn experience.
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
        padding: const EdgeInsets.fromLTRB(13, 0, 13, 0),
        child: SizedBox(
          height: CairnSpacing.bottomNavSlotHeight,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: CairnGlassPanel(
                padding: const EdgeInsets.all(3),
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
                                curve: Curves.easeOutQuart,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  gradient: active
                                      ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            CairnColors.primary
                                                .withValues(alpha: 0.25),
                                            CairnColors.primary
                                                .withValues(alpha: 0.10),
                                            CairnColors.surfaceElevated
                                                .withValues(alpha: 0.18),
                                          ],
                                        )
                                      : null,
                                  color: active
                                      ? null
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(17),
                                  border: active
                                      ? Border.all(
                                          color: CairnColors.primary
                                              .withValues(alpha: 0.34),
                                          width: 1,
                                        )
                                      : Border.all(
                                          color: Colors.transparent,
                                          width: 1,
                                        ),
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: CairnColors.primary
                                                .withValues(alpha: 0.20),
                                            blurRadius: 20,
                                            spreadRadius: -7,
                                            offset: const Offset(0, 5),
                                          ),
                                          BoxShadow(
                                            color: CairnColors.textPrimary
                                                .withValues(alpha: 0.08),
                                            blurRadius: 1,
                                            offset: const Offset(0, -1),
                                          ),
                                        ]
                                      : const [],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (active)
                                      Positioned(
                                        top: 0,
                                        left: 9,
                                        right: 9,
                                        child: IgnorePointer(
                                          child: Container(
                                            height: 1.5,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.transparent,
                                                  CairnColors.textPrimary
                                                      .withValues(alpha: 0.55),
                                                  CairnColors.primary
                                                      .withValues(alpha: 0.42),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedContainer(
                                          duration: CairnMotion.control,
                                          curve: Curves.easeOutBack,
                                          transform: Matrix4.translationValues(
                                            0,
                                            active ? -1.5 : 0,
                                            0,
                                          ),
                                          child: AnimatedScale(
                                            scale: active ? 1.16 : 1,
                                            duration: CairnMotion.control,
                                            curve: Curves.easeOutBack,
                                            child: Icon(
                                              item.icon,
                                              size: 21,
                                              color: active
                                                  ? CairnColors.primary
                                                  : CairnColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        AnimatedDefaultTextStyle(
                                          duration: CairnMotion.control,
                                          curve: Curves.easeOutQuart,
                                          style: CairnTypography.navLabel(
                                            active: active,
                                          ).copyWith(
                                            fontSize: 11,
                                            height: 1.1,
                                          ),
                                          child: Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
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
