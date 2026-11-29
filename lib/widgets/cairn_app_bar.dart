import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import 'cairn_logo.dart';

/// Edge-to-edge glass header shared across Cairn screens.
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
    // SafeArea(top: false) is used by Cairn pages so the glass header can
    // occupy the status-bar region while its controls remain below the inset.
    final topInset = MediaQuery.paddingOf(context).top;
    final compact = MediaQuery.sizeOf(context).width < 360;
    final logoSize = compact ? 22.0 : 24.0;
    final titleSize = compact ? 18.0 : 19.0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          height: CairnSpacing.appBarHeight + topInset,
          padding: EdgeInsets.fromLTRB(16, topInset, 16, 0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                CairnColors.surfaceElevated.withValues(alpha: 0.62),
                CairnColors.surface.withValues(alpha: 0.34),
                CairnColors.background.withValues(alpha: 0.20),
              ],
              stops: const [0, 0.52, 1],
            ),
            boxShadow: [
              BoxShadow(
                color: CairnColors.primary.withValues(alpha: 0.045),
                blurRadius: 26,
                spreadRadius: -14,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Row(
            children: [
              if (showBack && canPop) ...[
                _BarAction(
                  icon: Icons.chevron_left_rounded,
                  onTap: onBack ?? () => Navigator.of(context).maybePop(),
                  tooltip: 'Back',
                ),
                const SizedBox(width: 9),
              ],
              if (title == null) ...[
                if (centerBrand && !canPop) const Spacer(),
                CairnLogo(size: logoSize, showGlow: true),
                const SizedBox(width: 9),
                Text(
                  'Cairn',
                  style: CairnTypography.brandTitle(size: titleSize),
                ),
                const Spacer(),
              ] else ...[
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
              ],
              if (showBell) ...[
                if (title == null) const SizedBox(width: 8),
                _BellButton(
                  hasUnread: hasUnreadNotifications,
                  onTap: onBellTap,
                ),
              ],
            ],
              ),
              Positioned(
                top: topInset,
                left: 18,
                right: 18,
                child: IgnorePointer(
                  child: Container(
                    height: 1.2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          CairnColors.textPrimary.withValues(alpha: 0.18),
                          CairnColors.primary.withValues(alpha: 0.15),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
          color: CairnColors.surfaceElevated.withValues(alpha: 0.38),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(
              color: CairnColors.textPrimary.withValues(alpha: 0.10),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                icon,
                size: 23,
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
          color: CairnColors.surfaceElevated.withValues(alpha: 0.38),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(
              color: CairnColors.textPrimary.withValues(alpha: 0.10),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 21,
                    color: CairnColors.textPrimary,
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 9,
                      top: 8,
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
