import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnTab { home, teams, project, learn, profile }

/// A restrained floating tab bar with a compact moving active capsule.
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
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              height: CairnSpacing.bottomNavHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(CairnRadius.floatingBar),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.34),
                    blurRadius: 28,
                    spreadRadius: -12,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CairnRadius.floatingBar),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: CairnColors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(CairnRadius.floatingBar),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.085),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        _item(CairnTab.project, 'Projects', Icons.grid_view_rounded),
                        _item(CairnTab.teams, 'Teams', Icons.people_outline_rounded),
                        _item(CairnTab.home, 'Home', Icons.home_rounded),
                        _item(CairnTab.learn, 'Learn', Icons.auto_stories_outlined),
                        _item(CairnTab.profile, 'Profile', Icons.person_outline_rounded),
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

  Widget _item(CairnTab tab, String label, IconData icon) {
    final active = currentTab == tab;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: Tooltip(
          message: label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onSelectTab(tab),
              borderRadius: BorderRadius.circular(22),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                decoration: BoxDecoration(
                  color: active
                      ? CairnColors.primary.withValues(alpha: 0.13)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  border: active
                      ? Border.all(
                          color: CairnColors.primary.withValues(alpha: 0.20),
                          width: 1,
                        )
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    AnimatedScale(
                      scale: active ? 1.04 : 1,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        icon,
                        size: 19,
                        color: active
                            ? CairnColors.primary
                            : CairnColors.textMuted,
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      child: active
                          ? Row(
                              children: [
                                const SizedBox(width: 5),
                                Text(
                                  label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: CairnTypography.navLabel(active: true).copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: CairnColors.textPrimary,
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox(width: 0, height: 0),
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
