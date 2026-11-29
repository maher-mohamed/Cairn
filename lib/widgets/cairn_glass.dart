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
            top: -150,
            right: -110,
            child: _GlowOrb(
              size: 330,
              color: CairnColors.primary.withValues(alpha: 0.105),
            ),
          ),
          Positioned(
            top: 310,
            left: -210,
            child: _GlowOrb(
              size: 300,
              color: CairnColors.avatarBlue.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            bottom: -220,
            right: -100,
            child: _GlowOrb(
              size: 340,
              color: CairnColors.primary.withValues(alpha: 0.055),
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
          imageFilter: ImageFilter.blur(sigmaX: 42, sigmaY: 42),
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
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (tint ?? CairnColors.surfaceElevated).withValues(alpha: 0.72),
                  CairnColors.surface.withValues(alpha: 0.52),
                  CairnColors.surface.withValues(alpha: 0.72),
                ],
              ),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: CairnColors.textPrimary.withValues(alpha: 0.14),
              ),
              boxShadow: [
                BoxShadow(
                  color: CairnColors.primary.withValues(alpha: 0.055),
                  blurRadius: 28,
                  spreadRadius: -12,
                  offset: const Offset(0, 12),
                ),
                const BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 22,
                  offset: Offset(0, 10),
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
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            CairnColors.textPrimary.withValues(alpha: 0.22),
                            CairnColors.primary.withValues(alpha: 0.12),
                            CairnColors.textPrimary.withValues(alpha: 0.015),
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

class CairnReveal extends StatefulWidget {
  const CairnReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = CairnMotion.reveal,
    this.offset = 22,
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
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.offset / 100),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  ));
  late final Animation<double> _scale = Tween<double>(
    begin: 0.975,
    end: 1,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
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
