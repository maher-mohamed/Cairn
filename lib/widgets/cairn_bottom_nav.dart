import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Liquid-glass navigation with a floating indicator that follows the
/// currently selected destination.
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
                  final selectedCenter = itemWidth * (_selectedIndex + 0.5);

                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: selectedCenter),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeInOutCubicEmphasized,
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
                              child: ClipPath(
                                clipper: _ActiveNotchClipper(
                                  centerX: animatedCenter,
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 24,
                                    sigmaY: 24,
                                  ),
                                  child: Container(
                                    height: CairnSpacing.bottomNavHeight,
                                    padding: const EdgeInsets.fromLTRB(
                                      7, 5, 7, 3,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          CairnColors.surfaceElevated
                                              .withValues(alpha: 0.92),
                                          CairnColors.surface
                                              .withValues(alpha: 0.88),
                                          CairnColors.background
                                              .withValues(alpha: 0.94),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        CairnRadius.floatingBar,
                                      ),
                                      border: Border.all(
                                        color: CairnColors.textPrimary
                                            .withValues(alpha: 0.15),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.42,
                                          ),
                                          blurRadius: 24,
                                          spreadRadius: -8,
                                          offset: const Offset(0, 11),
                                        ),
                                        BoxShadow(
                                          color: CairnColors.textPrimary
                                              .withValues(alpha: 0.055),
                                          blurRadius: 1,
                                          offset: const Offset(0, -1),
                                        ),
                                      ],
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
                                            icon: Icons.people_outline_rounded,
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
                                            icon: Icons.auto_stories_outlined,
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
                                            icon: Icons.person_outline_rounded,
                                            active:
                                                currentTab == CairnTab.profile,
                                            onTap: () => onSelectTab(
                                              CairnTab.profile,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: animatedCenter - 29,
                              top: 0,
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

/// A broad, tangent-like recess that follows the floating active destination.
class _ActiveNotchClipper extends CustomClipper<Path> {
  const _ActiveNotchClipper({required this.centerX});

  final double centerX;

  @override
  Path getClip(Size size) {
    const corner = 26.0;
    const halfWidth = 35.0;
    const shoulder = 3.0;
    const depth = 24.0;
    final left = centerX - halfWidth;
    final right = centerX + halfWidth;

    return Path()
      ..moveTo(corner, 0)
      ..lineTo(left - shoulder, 0)
      ..cubicTo(
        left + 2, 0,
        left + 4, depth,
        centerX, depth,
      )
      ..cubicTo(
        right - 4, depth,
        right - 2, 0,
        right + shoulder, 0,
      )
      ..lineTo(size.width - corner, 0)
      ..quadraticBezierTo(size.width, 0, size.width, corner)
      ..lineTo(size.width, size.height - corner)
      ..quadraticBezierTo(
        size.width, size.height,
        size.width - corner, size.height,
      )
      ..lineTo(corner, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - corner)
      ..lineTo(0, corner)
      ..quadraticBezierTo(0, 0, corner, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ActiveNotchClipper oldClipper) =>
      oldClipper.centerX != centerX;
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
                alignment: active
                    ? const Alignment(0, 0.78)
                    : Alignment.center,
                padding: EdgeInsets.only(top: active ? 17 : 0),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!active) ...[
                      Icon(
                        icon,
                        size: 21,
                        color: CairnColors.textSecondary,
                      ),
                      const SizedBox(height: 3),
                    ],
                    AnimatedDefaultTextStyle(
                      duration: CairnMotion.control,
                      curve: Curves.easeOutCubic,
                      style: CairnTypography.navLabel(active: active).copyWith(
                        fontSize: 10.5,
                        height: 1.1,
                        color: active
                            ? CairnColors.primary
                            : CairnColors.textSecondary,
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
              width: 58,
              height: 58,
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
                  color: CairnColors.textPrimary.withValues(alpha: 0.62),
                  width: 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: CairnColors.primary.withValues(alpha: 0.34),
                    blurRadius: 21,
                    spreadRadius: -3,
                    offset: const Offset(0, 6),
                  ),
                  const BoxShadow(
                    color: Color(0x70000000),
                    blurRadius: 12,
                    spreadRadius: -5,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.24),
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
                    left: 9,
                    right: 9,
                    child: IgnorePointer(
                      child: Container(
                        height: 15,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.34),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    _icon,
                    size: 26,
                    color: CairnColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
