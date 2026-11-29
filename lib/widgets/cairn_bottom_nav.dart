import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// Dark frosted-glass navigation with a raised central action.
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CairnRadius.floatingBar),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    height: CairnSpacing.bottomNavHeight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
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
                      borderRadius:
                          BorderRadius.circular(CairnRadius.floatingBar),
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
                            label: 'Home',
                            icon: Icons.home_outlined,
                            active: currentTab == CairnTab.home,
                            onTap: () => onSelectTab(CairnTab.home),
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
                        SizedBox(
                          width: 54,
                          child: _CenterNavAction(
                            active: currentTab == CairnTab.project,
                            onTap: () => onSelectTab(CairnTab.project),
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
  Widget build(BuildContext context) => Center(
        child: Semantics(
          button: true,
          selected: active,
          label: 'Project',
          child: Tooltip(
            message: 'Project',
            child: GestureDetector(
              onTap: onTap,
              child: AnimatedScale(
                scale: active ? 1.04 : 1,
                duration: CairnMotion.control,
                curve: Curves.easeOutCubic,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: active
                          ? const [
                              Color(0xFF9CE7D1),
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
                        alpha: active ? 0.56 : 0.34,
                      ),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: CairnColors.primary.withValues(
                          alpha: active ? 0.30 : 0.18,
                        ),
                        blurRadius: active ? 18 : 13,
                        spreadRadius: -4,
                        offset: const Offset(0, 5),
                      ),
                      const BoxShadow(
                        color: Color(0x70000000),
                        blurRadius: 11,
                        spreadRadius: -5,
                        offset: Offset(0, 7),
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.22),
                        blurRadius: 1,
                        offset: const Offset(0, -1),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 3,
                        left: 7,
                        right: 7,
                        child: IgnorePointer(
                          child: Container(
                            height: 13,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.30),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.grid_view_rounded,
                        size: 22,
                        color: CairnColors.textPrimary,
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

