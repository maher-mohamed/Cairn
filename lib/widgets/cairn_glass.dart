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
            top: -170,
            right: -120,
            child: _GlowOrb(
              size: 370,
              color: CairnColors.primary.withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            top: 280,
            left: -220,
            child: _GlowOrb(
              size: 340,
              color: CairnColors.avatarBlue.withValues(alpha: 0.15),
            ),
          ),
          Positioned(
            bottom: -230,
            right: -110,
            child: _GlowOrb(
              size: 380,
              color: CairnColors.primary.withValues(alpha: 0.085),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -190,
            child: _GlowOrb(
              size: 270,
              color: CairnColors.avatarPurple.withValues(alpha: 0.075),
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
          imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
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

/// Shared multi-layer glass surface used throughout Cairn.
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
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                base.withValues(alpha: 0.62),
                CairnColors.surface.withValues(alpha: 0.38),
                CairnColors.surface.withValues(alpha: 0.54),
                base.withValues(alpha: 0.30),
              ],
              stops: const [0, 0.34, 0.72, 1],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: CairnColors.textPrimary.withValues(alpha: 0.20),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: CairnColors.primary.withValues(alpha: 0.10),
                blurRadius: 34,
                spreadRadius: -10,
                offset: const Offset(0, 14),
              ),
              const BoxShadow(
                color: Color(0x66000000),
                blurRadius: 28,
                spreadRadius: -8,
                offset: Offset(0, 16),
              ),
              BoxShadow(
                color: CairnColors.textPrimary.withValues(alpha: 0.035),
                blurRadius: 2,
                spreadRadius: 0,
                offset: const Offset(0, -1),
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
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          CairnColors.textPrimary.withValues(alpha: 0.30),
                          CairnColors.primary.withValues(alpha: 0.22),
                          CairnColors.textPrimary.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.18, 0.5, 0.82, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -34,
                left: 18,
                right: 18,
                child: IgnorePointer(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      gradient: RadialGradient(
                        colors: [
                          CairnColors.textPrimary.withValues(alpha: 0.075),
                          CairnColors.textPrimary.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 20,
                right: 20,
                child: IgnorePointer(
                  child: Container(
                    height: 1,
                    color: CairnColors.textPrimary.withValues(alpha: 0.07),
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

class CairnReveal extends StatefulWidget {
  const CairnReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = CairnMotion.reveal,
    this.offset = 18,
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
    begin: 0.965,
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
