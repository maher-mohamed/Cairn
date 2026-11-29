import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import 'cairn_logo.dart';

/// Top navigation bar matching the two variants in `CAIRN · Reusable UI.png`:
/// 1) Brand bar: optional back button, centered/left Cairn logo + wordmark, optional bell.
/// 2) Screen title bar: optional back button, serif screen title, optional bell.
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
    final canPop = showBack || Navigator.of(context).canPop();

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: CairnSpacing.screenHorizontal),
          decoration: BoxDecoration(
            color: CairnColors.background.withValues(alpha: 0.76),
            border: Border(
              bottom: BorderSide(
                color: CairnColors.borderSubtle.withValues(alpha: 0.72),
              ),
            ),
          ),
          child: Row(
        children: [
          if (showBack && centerBrand) ...[
            _BackButton(onPressed: onBack ?? () => Navigator.of(context).maybePop()),
            const Spacer(),
            const CairnLogo(size: 26),
            const SizedBox(width: 10),
            Text('Cairn', style: CairnTypography.brandTitle(size: 22)),
            const Spacer(),
            if (showBell)
              _BellButton(
                hasUnread: hasUnreadNotifications,
                onTap: onBellTap,
              )
            else
              const SizedBox(width: 32),
          ] else if (title == null) ...[
            if (showBack && canPop) ...[
              _BackButton(onPressed: onBack ?? () => Navigator.of(context).maybePop()),
              const SizedBox(width: 10),
            ],
            const CairnLogo(size: 26),
            const SizedBox(width: 10),
            Text('Cairn', style: CairnTypography.brandTitle(size: 22)),
            const Spacer(),
            if (showBell)
              _BellButton(
                hasUnread: hasUnreadNotifications,
                onTap: onBellTap,
              ),
          ] else ...[
            if (showBack && canPop) ...[
              _BackButton(onPressed: onBack ?? () => Navigator.of(context).maybePop()),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title!,
                style: CairnTypography.title(color: CairnColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (showBell)
              _BellButton(
                hasUnread: hasUnreadNotifications,
                onTap: onBellTap,
              ),
          ],
        ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(10),
      child: const Padding(
        padding: EdgeInsets.all(6),
        child: Icon(
          Icons.chevron_left_rounded,
          size: 24,
          color: CairnColors.textPrimary,
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.hasUnread, this.onTap});

  final bool hasUnread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 23,
              color: CairnColors.textPrimary,
            ),
            if (hasUnread)
              Positioned(
                right: 1,
                top: 0,
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: const BoxDecoration(
                    color: CairnColors.notificationDot,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
