import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

enum CairnCardVariant { standard, emeraldTint, deadlineTint, amberTint }

class CairnCard extends StatelessWidget {
  const CairnCard({
    super.key,
    required this.child,
    this.variant = CairnCardVariant.standard,
    this.padding = const EdgeInsets.all(CairnSpacing.cardPadding),
    this.onTap,
  });

  final Widget child;
  final CairnCardVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border) = switch (variant) {
      CairnCardVariant.standard => (CairnColors.surface, CairnColors.border),
      CairnCardVariant.emeraldTint => (
          CairnColors.emeraldTintBg,
          CairnColors.emeraldTintBorder,
        ),
      CairnCardVariant.deadlineTint => (
          CairnColors.surface,
          CairnColors.redCardBorder,
        ),
      CairnCardVariant.amberTint => (
          CairnColors.amberCardBg,
          CairnColors.amberBadgeBg,
        ),
    };

    final box = ClipRRect(
      borderRadius: BorderRadius.circular(CairnRadius.card),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                bg.withValues(alpha: 0.68),
                bg.withValues(alpha: 0.52),
                Color.lerp(bg, Colors.black, 0.08)!
                    .withValues(alpha: 0.70),
              ],
            ),
            borderRadius: BorderRadius.circular(CairnRadius.card),
            border: Border.all(
              color: Color.lerp(border, CairnColors.textPrimary, 0.28)!
                  .withValues(alpha: 0.92),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: CairnColors.primary.withValues(alpha: 0.055),
                blurRadius: 26,
                spreadRadius: -10,
                offset: const Offset(0, 12),
              ),
              const BoxShadow(
                color: Color(0x44000000),
                blurRadius: 24,
                spreadRadius: -7,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              child,
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          CairnColors.textPrimary.withValues(alpha: 0.26),
                          CairnColors.primary.withValues(alpha: 0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 18,
                right: 18,
                child: IgnorePointer(
                  child: Container(
                    height: 1,
                    color: CairnColors.textPrimary.withValues(alpha: 0.075),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CairnRadius.card),
        splashColor: CairnColors.primary.withValues(alpha: 0.08),
        highlightColor: CairnColors.primary.withValues(alpha: 0.035),
        child: box,
      ),
    );
  }
}

enum CairnBadgeTone { emerald, amber, red, blue, neutral }

class CairnBadge extends StatelessWidget {
  const CairnBadge({
    super.key,
    required this.label,
    this.tone = CairnBadgeTone.emerald,
    this.leading,
    this.outlined = false,
    this.onTap,
  });

  final String label;
  final CairnBadgeTone tone;
  final Widget? leading;
  final bool outlined;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color? borderColor) = switch (tone) {
      CairnBadgeTone.emerald => (
          CairnColors.emeraldBadgeBg,
          CairnColors.emeraldBadgeText,
          outlined ? CairnColors.emeraldTintBorder : null,
        ),
      CairnBadgeTone.amber => (
          CairnColors.amberBadgeBg,
          CairnColors.amberBadgeText,
          outlined ? CairnColors.amberBadgeText.withValues(alpha: 0.4) : null,
        ),
      CairnBadgeTone.red => (
          CairnColors.redBadgeBg,
          CairnColors.redBadgeText,
          outlined ? CairnColors.redCardBorder : null,
        ),
      CairnBadgeTone.blue => (
          CairnColors.blueBadgeBg,
          CairnColors.blueBadgeText,
          outlined ? CairnColors.blueBadgeText.withValues(alpha: 0.45) : null,
        ),
      CairnBadgeTone.neutral => (
          CairnColors.neutralBadgeBg,
          CairnColors.neutralBadgeText,
          outlined ? CairnColors.border : null,
        ),
    };

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CairnRadius.pill),
        border: borderColor != null
            ? Border.all(color: borderColor, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: CairnTypography.badge(color: fg),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CairnRadius.pill),
      child: pill,
    );
  }
}

class CairnProgressBar extends StatelessWidget {
  const CairnProgressBar({
    super.key,
    required this.value,
    this.color = CairnColors.primary,
    this.height = 7,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        height: height,
        width: constraints.maxWidth,
        decoration: BoxDecoration(
          color: CairnColors.surfaceElevated,
          borderRadius: BorderRadius.circular(CairnRadius.pill),
        ),
        alignment: Alignment.centerLeft,
        child: AnimatedContainer(
          duration: CairnMotion.reveal,
          curve: Curves.easeOutCubic,
          height: height,
          width: constraints.maxWidth * clamped,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(CairnRadius.pill),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.24),
                blurRadius: 9,
                spreadRadius: -3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CairnAvatar extends StatelessWidget {
  const CairnAvatar({
    super.key,
    required this.letter,
    required this.color,
    this.size = 38,
    this.borderColor,
  });

  final String letter;
  final Color color;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 1.5)
              : null,
        ),
        child: Text(
          letter.toUpperCase(),
          style: CairnTypography.subtitle(color: CairnColors.textPrimary)
              .copyWith(fontSize: size * 0.42, fontWeight: FontWeight.w700),
        ),
      );
}

class CairnAvatarStack extends StatelessWidget {
  const CairnAvatarStack({super.key, required this.members});

  final List<({String letter, Color color})> members;

  @override
  Widget build(BuildContext context) {
    const size = 24.0;
    const overlap = 16.0;
    final totalWidth =
        members.isEmpty ? 0.0 : size + (members.length - 1) * overlap;
    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < members.length; i++)
            Positioned(
              left: i * overlap,
              child: CairnAvatar(
                letter: members[i].letter,
                color: members[i].color,
                size: size,
                borderColor: CairnColors.surface,
              ),
            ),
        ],
      ),
    );
  }
}

class CairnSectionHeader extends StatelessWidget {
  const CairnSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: CairnTypography.sectionHeader(),
            ),
          ),
          if (actionLabel != null)
            InkWell(
              onTap: onActionTap,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  actionLabel!,
                  style: CairnTypography.badge(color: CairnColors.primary)
                      .copyWith(fontSize: 13.5),
                ),
              ),
            ),
        ],
      );
}

class CairnIconBox extends StatelessWidget {
  const CairnIconBox({
    super.key,
    required this.child,
    this.backgroundColor = CairnColors.surfaceElevated,
    this.size = CairnSpacing.iconBoxSize,
  });

  final Widget child;
  final Color backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(CairnRadius.md),
        ),
        child: child,
      );
}

class CairnNumberBadge extends StatelessWidget {
  const CairnNumberBadge({
    super.key,
    required this.number,
    this.emerald = false,
  });

  final int number;
  final bool emerald;

  @override
  Widget build(BuildContext context) => Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: emerald
              ? CairnColors.emeraldBadgeBg
              : CairnColors.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$number',
          style: CairnTypography.badge(
            color: emerald ? CairnColors.primary : CairnColors.textSecondary,
          ).copyWith(fontSize: 13),
        ),
      );
}

class CairnCircularScoreGauge extends StatelessWidget {
  const CairnCircularScoreGauge({
    super.key,
    required this.score,
    this.maxScore = 10,
    this.size = 96,
  });

  final double score;
  final double maxScore;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter:
              _ScoreRingPainter(progress: (score / maxScore).clamp(0.0, 1.0)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                score.toStringAsFixed(1),
                style: CairnTypography.heroNumber().copyWith(fontSize: 25),
              ),
              Text(
                'of ${maxScore.toInt()}',
                style: CairnTypography.label(color: CairnColors.textSecondary)
                    .copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      );
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.5;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final trackPaint = Paint()
      ..color = CairnColors.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, trackPaint);
    final activePaint = Paint()
      ..color = CairnColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
