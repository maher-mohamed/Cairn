
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Floating liquid-glass navigation with a smoothly animated active cradle.
class CairnBottomNav extends StatelessWidget {
  const CairnBottomNav({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
  });

  final CairnTab currentTab;
  final ValueChanged<CairnTab> onSelectTab;

  int get _selectedIndex => switch (currentTab) {
    CairnTab.project => 0,
    CairnTab.teams => 1,
    CairnTab.home => 2,
    CairnTab.learn => 3,
    CairnTab.profile => 4,
  };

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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / 5;
                  final selectedCenter =
                      itemWidth * (_selectedIndex + 0.5);

                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: selectedCenter),
                    duration: const Duration(milliseconds: 460),
                    curve: Curves.easeInOutCubic,
                    builder: (context, animatedCenter, _) {
                      return SizedBox(
                        height: CairnSpacing.bottomNavSlotHeight,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.30),
                                      blurRadius: 24,
                                      spreadRadius: -8,
                                      offset: const Offset(0, 10),
                                    ),
                                    BoxShadow(
                                      color: CairnColors.primary.withValues(alpha: 0.08),
                                      blurRadius: 18,
                                      spreadRadius: -5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                                    child: Container(
                                      height: CairnSpacing.bottomNavHeight,
                                      padding: const EdgeInsets.fromLTRB(7, 5, 7, 3),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            CairnColors.surfaceElevated.withValues(alpha: 0.94),
                                            CairnColors.surface.withValues(alpha: 0.90),
                                            CairnColors.background.withValues(alpha: 0.95),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: CairnColors.textPrimary.withValues(alpha: 0.14),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: _NavItem(
                                              label: 'Projects',
                                              icon: Icons.grid_view_rounded,
                                              active: currentTab ==
                                                  CairnTab.project,
                                              onTap: () => onSelectTab(
                                                CairnTab.project,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _NavItem(
                                              label: 'Teams',
                                              icon:
                                              Icons.people_outline_rounded,
                                              active:
                                              currentTab == CairnTab.teams,
                                              onTap: () => onSelectTab(
                                                CairnTab.teams,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _NavItem(
                                              label: 'Home',
                                              icon: Icons.home_rounded,
                                              active:
                                              currentTab == CairnTab.home,
                                              onTap: () => onSelectTab(
                                                CairnTab.home,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _NavItem(
                                              label: 'Learn',
                                              icon:
                                              Icons.auto_stories_outlined,
                                              active:
                                              currentTab == CairnTab.learn,
                                              onTap: () => onSelectTab(
                                                CairnTab.learn,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _NavItem(
                                              label: 'Profile',
                                              icon:
                                              Icons.person_outline_rounded,
                                              active:
                                              currentTab == CairnTab.profile,
                                              onTap: () => onSelectTab(
                                                CairnTab.profile,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: animatedCenter - 27,
                              top: -10,
                              child: _FloatingNavAction(
                                tab: currentTab,
                                onTap: () => onSelectTab(currentTab),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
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
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: active,
    label: label,
    child: Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox.expand(
          child: AnimatedContainer(
            duration: CairnMotion.control,
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: active
                ? const SizedBox.shrink()
                : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: CairnColors.textSecondary,
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: CairnMotion.control,
                  curve: Curves.easeOutCubic,
                  style: CairnTypography.navLabel(active: false)
                      .copyWith(
                    fontSize: 10.5,
                    height: 1.1,
                    color: CairnColors.textSecondary,
                  ),
                  child: Text(
                    label,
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
}

class _FloatingNavAction extends StatelessWidget {
  const _FloatingNavAction({
    required this.tab,
    required this.onTap,
  });

  final CairnTab tab;
  final VoidCallback onTap;

  String get _label => switch (tab) {
    CairnTab.project => 'Projects',
    CairnTab.teams => 'Teams',
    CairnTab.home => 'Home',
    CairnTab.learn => 'Learn',
    CairnTab.profile => 'Profile',
  };

  IconData get _icon => switch (tab) {
    CairnTab.project => Icons.grid_view_rounded,
    CairnTab.teams => Icons.people_outline_rounded,
    CairnTab.home => Icons.home_rounded,
    CairnTab.learn => Icons.auto_stories_outlined,
    CairnTab.profile => Icons.person_outline_rounded,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: true,
    label: _label,
    child: Tooltip(
      message: _label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFB4F1DF),
                CairnColors.primary,
                Color(0xFF268B72),
              ],
              stops: [0, 0.48, 1],
            ),
            border: Border.all(
              color: CairnColors.textPrimary.withValues(alpha: 0.70),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: CairnColors.primary.withValues(alpha: 0.40),
                blurRadius: 24,
                spreadRadius: -2,
                offset: const Offset(0, 7),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.40),
                blurRadius: 14,
                spreadRadius: -5,
                offset: const Offset(0, 9),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.26),
                blurRadius: 1,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 4,
                left: 10,
                right: 10,
                child: IgnorePointer(
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.36),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Icon(
                _icon,
                size: 24,
                color: CairnColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
