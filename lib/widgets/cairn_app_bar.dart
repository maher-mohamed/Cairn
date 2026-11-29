import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import 'cairn_logo.dart';

/// Clean edge-to-edge Cairn header with quiet, consistent actions.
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
    final topInset = MediaQuery.paddingOf(context).top;
    final compact = MediaQuery.sizeOf(context).width < 360;
    final logoSize = compact ? 23.0 : 25.0;
    final titleSize = compact ? 18.0 : 20.0;

    return SizedBox(
      height: CairnSpacing.appBarHeight + topInset,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, topInset + 4, 20, 0),
        child: Row(
          children: [
            if (showBack && canPop) ...[
              _BarAction(
                icon: Icons.arrow_back_rounded,
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                tooltip: 'Back',
              ),
              const SizedBox(width: 12),
            ],
            if (title == null) ...[
              if (centerBrand && !canPop) const Spacer(),
              CairnLogo(size: logoSize, showGlow: false),
              const SizedBox(width: 10),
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
                  style: CairnTypography.title().copyWith(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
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
          color: CairnColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(
                icon,
                size: 20,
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
          color: CairnColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 42,
              height: 42,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 21,
                    color: CairnColors.textPrimary,
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 10,
                      top: 9,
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
