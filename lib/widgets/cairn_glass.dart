import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_motion.dart';

class CairnAmbientBackground extends StatelessWidget {
  const CairnAmbientBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: CairnColors.background),
          Positioned(
            top: -210,
            right: -180,
            child: _GlowOrb(
              size: 430,
              color: CairnColors.primary.withValues(alpha: 0.075),
            ),
          ),
          Positioned(
            bottom: -260,
            left: -220,
            child: _GlowOrb(
              size: 440,
              color: CairnColors.avatarBlue.withValues(alpha: 0.075),
            ),
          ),
          child,
        ],
      );
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 64, sigmaY: 64),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color, color.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );
}

/// Selective frosted surface. Most content cards should remain crisp and opaque.
class CairnGlassPanel extends StatelessWidget {
  const CairnGlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(CairnSpacing.cardPadding),
    this.radius = CairnRadius.panel,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final base = tint ?? CairnColors.surfaceElevated;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: base.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.09),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 24,
                spreadRadius: -10,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: CairnColors.primary.withValues(alpha: 0.025),
                blurRadius: 18,
                spreadRadius: -10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class CairnReveal extends StatefulWidget {
  const CairnReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = CairnMotion.reveal,
    this.offset = 14,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  State<CairnReveal> createState() => _CairnRevealState();
}

class _CairnRevealState extends State<CairnReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutQuart,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.offset / 100),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutQuart,
  ));
  late final Animation<double> _scale = Tween<double>(
    begin: 0.985,
    end: 1,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  ));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _opacity,
        child: SlideTransition(
          position: _slide,
          child: ScaleTransition(scale: _scale, child: widget.child),
        ),
      );
}
