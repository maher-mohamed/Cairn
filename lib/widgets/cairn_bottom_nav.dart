import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// A restrained floating glass navigation with a soft, dimensional edge.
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CairnRadius.floatingBar),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          CairnColors.surfaceElevated.withValues(alpha: 0.88),
                          CairnColors.surface.withValues(alpha: 0.91),
                          CairnColors.background.withValues(alpha: 0.96),
                        ],
                      ),
                      borderRadius:
                          BorderRadius.circular(CairnRadius.floatingBar),
                      border: Border.all(
                        color: CairnColors.textPrimary.withValues(alpha: 0.12),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.38),
                          blurRadius: 22,
                          spreadRadius: -8,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: CairnColors.primary.withValues(alpha: 0.045),
                          blurRadius: 18,
                          spreadRadius: -10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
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
                                  borderRadius: BorderRadius.circular(17),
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
                                              .withValues(alpha: 0.12)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(16),
                                      border: active
                                          ? Border.all(
                                              color: CairnColors.primary
                                                  .withValues(alpha: 0.20),
                                              width: 0.8,
                                            )
                                          : null,
                                      boxShadow: active
                                          ? [
                                              BoxShadow(
                                                color: CairnColors.primary
                                                    .withValues(alpha: 0.075),
                                                blurRadius: 10,
                                                spreadRadius: -5,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : const [],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedScale(
                                          scale: active ? 1.08 : 1,
                                          duration: CairnMotion.control,
                                          curve: Curves.easeOutCubic,
                                          child: Icon(
                                            item.icon,
                                            size: 21,
                                            color: active
                                                ? CairnColors.primary
                                                : CairnColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        AnimatedDefaultTextStyle(
                                          duration: CairnMotion.control,
                                          curve: Curves.easeOutCubic,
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
