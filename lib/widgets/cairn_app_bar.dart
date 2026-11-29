import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_typography.dart';
import 'cairn_logo.dart';

/// Compact, responsive glass header shared by Cairn screens.
class CairnTopBar extends StatelessWidget {
  const CairnTopBar.brand({
    super.key,
    this.showBack = false,
    this.onBack,
    this.centerBrand = false,
    this.showBell = true,
    this.hasUnreadNotifications = true,
    this.onBellTap,
  }) : title = null;

  const CairnTopBar.title({
    super.key,
    required String this.title,
    this.showBack = false,
    this.onBack,
    this.showBell = true,
    this.hasUnreadNotifications = true,
    this.onBellTap,
  }) : centerBrand = false;

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final bool centerBrand;
  final bool showBell;
  final bool hasUnreadNotifications;
  final VoidCallback? onBellTap;

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: CairnColors.background.withValues(alpha: 0.82),
            border: Border(
              bottom: BorderSide(
                color: CairnColors.textPrimary.withValues(alpha: 0.07),
                width: 0.7,
              ),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 360;
              final logoSize = compact ? 21.0 : 23.0;
              final titleSize = compact ? 18.0 : 19.0;

              if (centerBrand && canPop) {
                return Row(
                  children: [
                    _BarAction(
                      icon: Icons.chevron_left_rounded,
                      onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      tooltip: 'Back',
                    ),
                    const Spacer(),
                    CairnLogo(size: logoSize),
                    const SizedBox(width: 8),
                    Text(
                      'Cairn',
                      style: CairnTypography.brandTitle(size: titleSize),
                    ),
                    const Spacer(),
                    if (showBell)
                      _BellButton(
                        hasUnread: hasUnreadNotifications,
                        onTap: onBellTap,
                      )
                    else
                      const SizedBox(width: 36),
                  ],
                );
              }

              if (title == null) {
                return Row(
                  children: [
                    if (canPop) ...[
                      _BarAction(
                        icon: Icons.chevron_left_rounded,
                        onTap: onBack ?? () => Navigator.of(context).maybePop(),
                        tooltip: 'Back',
                      ),
                      const SizedBox(width: 8),
                    ],
                    CairnLogo(size: logoSize),
                    const SizedBox(width: 8),
                    Text(
                      'Cairn',
                      style: CairnTypography.brandTitle(size: titleSize),
                    ),
                    const Spacer(),
                    if (showBell)
                      _BellButton(
                        hasUnread: hasUnreadNotifications,
                        onTap: onBellTap,
                      ),
                  ],
                );
              }

              return Row(
                children: [
                  if (canPop) ...[
                    _BarAction(
                      icon: Icons.chevron_left_rounded,
                      onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CairnTypography.title(
                        color: CairnColors.textPrimary,
                      ).copyWith(
                        fontSize: titleSize,
                        height: 1.15,
                      ),
                    ),
                  ),
                  if (showBell) ...[
                    const SizedBox(width: 8),
                    _BellButton(
                      hasUnread: hasUnreadNotifications,
                      onTap: onBellTap,
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BarAction extends StatelessWidget {
  const _BarAction({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: CairnColors.surfaceElevated.withValues(alpha: 0.68),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: CairnColors.textPrimary.withValues(alpha: 0.07),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                icon,
                size: 21,
                color: CairnColors.textPrimary,
              ),
            ),
          ),
        ),
      );
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.hasUnread, this.onTap});

  final bool hasUnread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'Notifications',
        child: Material(
          color: CairnColors.surfaceElevated.withValues(alpha: 0.68),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: CairnColors.textPrimary.withValues(alpha: 0.07),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 20,
                    color: CairnColors.textPrimary,
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 8,
                      top: 7,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: CairnColors.notificationDot,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}
