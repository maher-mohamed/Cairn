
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
                              child: CustomPaint(
                                painter: _NavBarShadowPainter(
                                  centerX: animatedCenter,
                                ),
                                foregroundPainter: _NavBarBorderPainter(
                                  centerX: animatedCenter,
                                ),
                                child: ClipPath(
                                  clipper: _NavBarClipper(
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
                                        7,
                                        5,
                                        7,
                                        3,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            CairnColors.surfaceElevated
                                                .withValues(alpha: 0.94),
                                            CairnColors.surface
                                                .withValues(alpha: 0.90),
                                            CairnColors.background
                                                .withValues(alpha: 0.95),
                                          ],
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(
                                          CairnSpacing.bottomNavHeight / 2,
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
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: animatedCenter - 32,
                              top: -16,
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

/// Builds one continuous capsule with a wide, sloping cradle
/// for the active circular button.
class _NavBarPath {
  static Path build(Size size, double centerX) {
    const corner = 26.0;
    const halfWidth = 68.0;
    const depth = 38.0;

    final left = (centerX - halfWidth)
        .clamp(corner, size.width - corner)
        .toDouble();

    final right = (centerX + halfWidth)
        .clamp(corner, size.width - corner)
        .toDouble();

    final leftSpan = (centerX - left).clamp(0.0, halfWidth).toDouble();
    final rightSpan = (right - centerX).clamp(0.0, halfWidth).toDouble();

    return Path()
      ..moveTo(corner, 0)
      ..lineTo(left, 0)
      ..cubicTo(
        centerX - leftSpan * 0.72,
        0,
        centerX - leftSpan * 0.62,
        depth,
        centerX,
        depth,
      )
      ..cubicTo(
        centerX + rightSpan * 0.62,
        depth,
        centerX + rightSpan * 0.72,
        0,
        right,
        0,
      )
      ..lineTo(size.width - corner, 0)
      ..quadraticBezierTo(
        size.width,
        0,
        size.width,
        corner,
      )
      ..lineTo(size.width, size.height - corner)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - corner,
        size.height,
      )
      ..lineTo(corner, size.height)
      ..quadraticBezierTo(
        0,
        size.height,
        0,
        size.height - corner,
      )
      ..lineTo(0, corner)
      ..quadraticBezierTo(0, 0, corner, 0)
      ..close();
  }
}

class _NavBarClipper extends CustomClipper<Path> {
  const _NavBarClipper({required this.centerX});

  final double centerX;

  @override
  Path getClip(Size size) => _NavBarPath.build(size, centerX);

  @override
  bool shouldReclip(covariant _NavBarClipper oldClipper) =>
      oldClipper.centerX != centerX;
}

class _NavBarShadowPainter extends CustomPainter {
  const _NavBarShadowPainter({required this.centerX});

  final double centerX;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _NavBarPath.build(size, centerX);

    canvas.drawShadow(
      path,
      Colors.black.withValues(alpha: 0.34),
      18,
      true,
    );

    canvas.drawShadow(
      path,
      CairnColors.primary.withValues(alpha: 0.10),
      8,
      false,
    );
  }

  @override
  bool shouldRepaint(covariant _NavBarShadowPainter oldDelegate) =>
      oldDelegate.centerX != centerX;
}

class _NavBarBorderPainter extends CustomPainter {
  const _NavBarBorderPainter({required this.centerX});

  final double centerX;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _NavBarPath.build(size, centerX);

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          CairnColors.textPrimary.withValues(alpha: 0.28),
          CairnColors.textPrimary.withValues(alpha: 0.08),
          CairnColors.textPrimary.withValues(alpha: 0.18),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, border);
  }

  @override
  bool shouldRepaint(covariant _NavBarBorderPainter oldDelegate) =>
      oldDelegate.centerX != centerX;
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
          width: 64,
          height: 64,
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
                size: 28,
                color: CairnColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
