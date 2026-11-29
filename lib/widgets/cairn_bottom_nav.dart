import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Cairn's inset liquid-glass bottom navigation.
class CairnBottomNav extends StatelessWidget {
  const CairnBottomNav({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
  });

  final CairnTab currentTab;
  final ValueChanged<CairnTab> onSelectTab;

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
              child: Container(
                height: CairnSpacing.bottomNavHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 22,
                      spreadRadius: -9,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: CairnColors.primary.withValues(alpha: 0.055),
                      blurRadius: 18,
                      spreadRadius: -8,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            CairnColors.surfaceElevated.withValues(alpha: 0.84),
                            CairnColors.surface.withValues(alpha: 0.78),
                            CairnColors.background.withValues(alpha: 0.86),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.11),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavItem(
                              label: 'Projects',
                              icon: Icons.grid_view_rounded,
                              active: currentTab == CairnTab.project,
                              onTap: () => onSelectTab(CairnTab.project),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              label: 'Teams',
                              icon: Icons.people_outline_rounded,
                              active: currentTab == CairnTab.teams,
                              onTap: () => onSelectTab(CairnTab.teams),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              label: 'Home',
                              icon: Icons.home_rounded,
                              active: currentTab == CairnTab.home,
                              onTap: () => onSelectTab(CairnTab.home),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              label: 'Learn',
                              icon: Icons.auto_stories_outlined,
                              active: currentTab == CairnTab.learn,
                              onTap: () => onSelectTab(CairnTab.learn),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              label: 'Profile',
                              icon: Icons.person_outline_rounded,
                              active: currentTab == CairnTab.profile,
                              onTap: () => onSelectTab(CairnTab.profile),
                            ),
                          ),
                        ],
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: SizedBox.expand(
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeInOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: active ? 9 : 2,
                  vertical: active ? 7 : 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: active
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.23),
                            CairnColors.primary.withValues(alpha: 0.20),
                            CairnColors.primary.withValues(alpha: 0.10),
                          ],
                          stops: const [0, 0.48, 1],
                        )
                      : null,
                  border: active
                      ? Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 1,
                        )
                      : null,
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: CairnColors.primary.withValues(alpha: 0.17),
                            blurRadius: 13,
                            spreadRadius: -5,
                            offset: const Offset(0, 3),
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.10),
                            blurRadius: 5,
                            spreadRadius: -2,
                            offset: const Offset(0, -1),
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (active)
                        Positioned.fill(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      if (active)
                        Positioned(
                          top: 0,
                          left: 8,
                          right: 8,
                          child: IgnorePointer(
                            child: Container(
                              height: 12,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.25),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeInOutCubic,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: active ? 18 : 21,
                              color: active
                                  ? CairnColors.primary
                                  : CairnColors.textSecondary,
                            ),
                            if (active) ...[
                              const SizedBox(width: 5),
                              Text(
                                label,
                                maxLines: 1,
                                softWrap: false,
                                style: CairnTypography.navLabel(active: true)
                                    .copyWith(
                                  fontSize: 10,
                                  height: 1.1,
                                  fontWeight: FontWeight.w700,
                                  color: CairnColors.textPrimary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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
