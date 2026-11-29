import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Liquid-glass navigation with a raised, circular Home destination.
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
              child: SizedBox(
                height: CairnSpacing.bottomNavSlotHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ClipPath(
                        clipper: _HomeNotchClipper(),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                          child: Container(
                            height: CairnSpacing.bottomNavHeight,
                            padding: const EdgeInsets.fromLTRB(7, 5, 7, 3),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  CairnColors.surfaceElevated.withValues(alpha: 0.92),
                                  CairnColors.surface.withValues(alpha: 0.88),
                                  CairnColors.background.withValues(alpha: 0.94),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(CairnRadius.floatingBar),
                              border: Border.all(
                                color: CairnColors.textPrimary.withValues(alpha: 0.15),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.42),
                                  blurRadius: 24,
                                  spreadRadius: -8,
                                  offset: const Offset(0, 11),
                                ),
                                BoxShadow(
                                  color: CairnColors.textPrimary.withValues(alpha: 0.055),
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
                                const SizedBox(width: 66),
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
                    Positioned(
                      top: 0,
                      child: _CenterNavAction(
                        active: currentTab == CairnTab.home,
                        onTap: () => onSelectTab(CairnTab.home),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Carves a smooth circular recess so the center destination appears to
/// emerge from the glass bar instead of sitting on top of a flat pill.
class _HomeNotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final center = size.width / 2;
    const notchHalfWidth = 39.0;
    const notchDepth = 25.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(center - notchHalfWidth - 12, 0)
      ..cubicTo(
        center - notchHalfWidth + 4, 0,
        center - notchHalfWidth + 1, notchDepth,
        center, notchDepth,
      )
      ..cubicTo(
        center + notchHalfWidth - 1, notchDepth,
        center + notchHalfWidth - 4, 0,
        center + notchHalfWidth + 12, 0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _HomeNotchClipper oldClipper) => false;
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
            child: AnimatedContainer(
              duration: CairnMotion.control,
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: active
                    ? CairnColors.primary.withValues(alpha: 0.075)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: active ? 1.08 : 1,
                    duration: CairnMotion.control,
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      icon,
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
                    style: CairnTypography.navLabel(active: active).copyWith(
                      fontSize: 10.5,
                      height: 1.1,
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
      );
}

class _CenterNavAction extends StatelessWidget {
  const _CenterNavAction({
    required this.active,
    required this.onTap,
  });

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: active,
        label: 'Home',
        child: Tooltip(
          message: 'Home',
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedScale(
              scale: active ? 1.06 : 1,
              duration: CairnMotion.control,
              curve: Curves.easeOutCubic,
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: active
                        ? const [
                            Color(0xFFB4F1DF),
                            CairnColors.primary,
                            Color(0xFF268B72),
                          ]
                        : const [
                            Color(0xFF75CDB4),
                            Color(0xFF399F84),
                            Color(0xFF1C6857),
                          ],
                    stops: const [0, 0.48, 1],
                  ),
                  border: Border.all(
                    color: CairnColors.textPrimary.withValues(
                      alpha: active ? 0.62 : 0.38,
                    ),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CairnColors.primary.withValues(
                        alpha: active ? 0.34 : 0.22,
                      ),
                      blurRadius: active ? 21 : 16,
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
                      Icons.home_rounded,
                      size: 26,
                      color: CairnColors.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
