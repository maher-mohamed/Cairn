import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

/// Solid mint/emerald primary CTA button (`#5FC3A8` background, `#0E1012` serif text).
class CairnPrimaryButton extends StatelessWidget {
  const CairnPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.height = CairnSpacing.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: CairnColors.primary,
          foregroundColor: CairnColors.onPrimary,
          disabledBackgroundColor: CairnColors.primary.withValues(alpha: 0.45),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CairnRadius.button),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CairnTypography.button(color: CairnColors.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined dark secondary button (`#0E1012` / `#171A1E`, `#292F34` border).
class CairnSecondaryButton extends StatelessWidget {
  const CairnSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.textColor = CairnColors.textSecondary,
    this.height = CairnSpacing.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Color textColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: CairnColors.background,
          foregroundColor: textColor,
          side: const BorderSide(color: CairnColors.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CairnRadius.button),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CairnTypography.button(color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft dark-emerald full-width button (`#182D29` fill, `#5FC3A8` text),
/// used for "Book session", "Apply with my team", "Back to building".
class CairnSoftButton extends StatelessWidget {
  const CairnSoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: CairnColors.emeraldSoftButton,
          foregroundColor: CairnColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CairnRadius.button),
          ),
        ),
        child: Text(
          label,
          style: CairnTypography.button(color: CairnColors.primary),
        ),
      ),
    );
  }
}

/// Outlined emerald pill CTA (`Study with AI`, `Simpler please`).
class CairnOutlinePillButton extends StatelessWidget {
  const CairnOutlinePillButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: CairnColors.emeraldTintBg,
        foregroundColor: CairnColors.primary,
        side: const BorderSide(color: CairnColors.emeraldTintBorder, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: CairnTypography.button(color: CairnColors.primary).copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// OAuth provider card tile (`GitHub`, `Google`) used on Sign Up & Sign In.
class CairnOAuthTile extends StatelessWidget {
  const CairnOAuthTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CairnRadius.card),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CairnColors.surface,
          borderRadius: BorderRadius.circular(CairnRadius.card),
          border: Border.all(color: CairnColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: CairnColors.primary),
            const SizedBox(height: 12),
            Text(
              label,
              style: CairnTypography.title(color: CairnColors.textPrimary)
                  .copyWith(fontSize: 15.5),
            ),
          ],
        ),
      ),
    );
  }
}
