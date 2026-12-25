import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Custom-drawn geometric lotus-diamond brand crest.
class AureliaCrest extends StatelessWidget {
  const AureliaCrest({
    super.key,
    this.size = 44,
    this.color = AppColors.goldBright,
    this.strokeWidth = 1.6,
    this.spinProgress = 0.0,
  });

  final double size;
  final Color color;
  final double strokeWidth;
  final double spinProgress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CrestPainter(
        color: color,
        strokeWidth: strokeWidth,
        spin: spinProgress,
      ),
    );
  }
}

class _CrestPainter extends CustomPainter {
  _CrestPainter({
    required this.color,
    required this.strokeWidth,
    required this.spin,
  });

  final Color color;
  final double strokeWidth;
  final double spin;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(spin * math.pi * 0.25);

    // Outer subtle octagon halo
    final halo = Path();
    for (var i = 0; i < 8; i++) {
      final a = (i * math.pi / 4) - math.pi / 8;
      final p = Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        halo.moveTo(p.dx, p.dy);
      } else {
        halo.lineTo(p.dx, p.dy);
      }
    }
    halo.close();
    canvas.drawPath(
      halo,
      paint..color = color.withValues(alpha: 0.42),
    );

    // Inner brilliant diamond
    paint.color = color;
    final inner = Path()
      ..moveTo(0, -r * 0.72)
      ..lineTo(r * 0.56, 0)
      ..lineTo(0, r * 0.72)
      ..lineTo(-r * 0.56, 0)
      ..close();
    canvas.drawPath(inner, paint);

    // Lotus cross-facets
    final facet = Path()
      ..moveTo(-r * 0.36, -r * 0.36)
      ..lineTo(r * 0.36, r * 0.36)
      ..moveTo(r * 0.36, -r * 0.36)
      ..lineTo(-r * 0.36, r * 0.36);
    canvas.drawPath(facet, paint..strokeWidth = strokeWidth * 0.75);

    // Glowing center jewel
    canvas.drawCircle(
      Offset.zero,
      r * 0.14,
      Paint()..color = color,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_CrestPainter old) =>
      old.color != color || old.spin != spin || old.strokeWidth != strokeWidth;
}

/// Soft ambient drifting champagne gold dust particles for obsidian hero surfaces.
class GoldDustField extends StatefulWidget {
  const GoldDustField({super.key, this.particleCount = 26, this.opacity = 0.55});

  final int particleCount;
  final double opacity;

  @override
  State<GoldDustField> createState() => _GoldDustFieldState();
}

class _GoldDustFieldState extends State<GoldDustField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_DustSeed> _seeds;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    final rng = math.Random(42);
    _seeds = List.generate(
      widget.particleCount,
      (_) => _DustSeed(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 0.9 + rng.nextDouble() * 2.1,
        speed: 0.08 + rng.nextDouble() * 0.22,
        phase: rng.nextDouble() * math.pi * 2,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          painter: _DustPainter(
            seeds: _seeds,
            t: _controller.value,
            maxOpacity: widget.opacity,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _DustSeed {
  const _DustSeed({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
  });
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double phase;
}

class _DustPainter extends CustomPainter {
  _DustPainter({required this.seeds, required this.t, required this.maxOpacity});
  final List<_DustSeed> seeds;
  final double t;
  final double maxOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in seeds) {
      final dy = (s.y - t * s.speed * 2.0) % 1.0;
      final dx = s.x + math.sin(t * math.pi * 2 + s.phase) * 0.025;
      final twinkle = (0.35 + 0.65 * math.sin(t * math.pi * 4 + s.phase).abs());
      paint.color = AppColors.goldBright.withValues(alpha: maxOpacity * twinkle * 0.65);
      canvas.drawCircle(
        Offset(dx * size.width, dy * size.height),
        s.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.t != t;
}

/// Diagonal metallic shimmer sheen sweep over luxury cards & text.
class GoldShimmerSweep extends StatefulWidget {
  const GoldShimmerSweep({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 3400),
    this.intensity = 0.22,
    this.borderRadius = BorderRadius.zero,
  });

  final Widget child;
  final Duration duration;
  final double intensity;
  final BorderRadius borderRadius;

  @override
  State<GoldShimmerSweep> createState() => _GoldShimmerSweepState();
}

class _GoldShimmerSweepState extends State<GoldShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, _) {
                  final pos = -1.4 + _controller.value * 3.8;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(pos - 0.55, -0.4),
                        end: Alignment(pos + 0.55, 0.4),
                        colors: [
                          Colors.transparent,
                          AppColors.goldBright
                              .withValues(alpha: widget.intensity),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tactile spring-scale wrapper for buttons, cards, and chips.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.96,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v || widget.onTap == null) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.glide,
        child: widget.child,
      ),
    );
  }
}

/// Entrance reveal animation (fade + subtle upward glide) with optional stagger delay.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offsetY = 22,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _slide;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = CurvedAnimation(parent: _controller, curve: AppMotion.glide);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (!_disposed && mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, widget.offsetY * (1 - _slide.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Signature champagne gold gradient primary button.
class GoldGradientButton extends StatelessWidget {
  const GoldGradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isLoading = false,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !isLoading;
    return PressableScale(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.55,
        duration: AppMotion.fast,
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: enabled ? AppShadows.goldGlow : null,
          ),
          alignment: Alignment.center,
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.obsidian,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 19, color: AppColors.obsidian),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          maxLines: 1,
                          style: AppText.body(
                            15,
                            color: AppColors.obsidian,
                            weight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Pulsing emerald live dot indicator.
class PulsingLiveDot extends StatefulWidget {
  const PulsingLiveDot({super.key, this.color = AppColors.emeraldBright});
  final Color color;

  @override
  State<PulsingLiveDot> createState() => _PulsingLiveDotState();
}

class _PulsingLiveDotState extends State<PulsingLiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, _) => Container(
              width: 6 + 6 * _controller.value,
              height: 6 + 6 * _controller.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color
                    .withValues(alpha: (1 - _controller.value) * 0.6),
              ),
            ),
          ),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean sparkline trend chart rendered via CustomPainter.
class SparklineChart extends StatelessWidget {
  const SparklineChart({
    super.key,
    required this.values,
    this.lineColor = AppColors.goldBright,
    this.fillGradient = true,
    this.height = 56,
    this.showEndpoints = true,
  });

  final List<double> values;
  final Color lineColor;
  final bool fillGradient;
  final double height;
  final bool showEndpoints;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          lineColor: lineColor,
          fillGradient: fillGradient,
          showEndpoints: showEndpoints,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.values,
    required this.lineColor,
    required this.fillGradient,
    required this.showEndpoints,
  });

  final List<double> values;
  final Color lineColor;
  final bool fillGradient;
  final bool showEndpoints;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : (maxV - minV);
    const padY = 6.0;
    final usableH = size.height - padY * 2;

    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = padY + (1 - (values[i] - minV) / span) * usableH;
      pts.add(Offset(x, y));
    }

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final mid = Offset(
        (pts[i].dx + pts[i + 1].dx) / 2,
        (pts[i].dy + pts[i + 1].dy) / 2,
      );
      line.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    line.lineTo(pts.last.dx, pts.last.dy);

    if (fillGradient) {
      final fill = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              lineColor.withValues(alpha: 0.28),
              lineColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      );
    }

    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (showEndpoints) {
      final last = pts.last;
      canvas.drawCircle(
        last,
        5.5,
        Paint()..color = lineColor.withValues(alpha: 0.28),
      );
      canvas.drawCircle(last, 3.0, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.values != values || old.lineColor != lineColor;
}

/// Editorial section heading with optional "See all" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.dark = false,
  });

  final String eyebrow;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: AppText.overline(
                  size: 10,
                  color: dark ? AppColors.goldBright : AppColors.goldDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppText.display(
                  22,
                  color: dark ? AppColors.inkOnDark : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          PressableScale(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: AppText.body(
                      12.5,
                      color: dark ? AppColors.goldBright : AppColors.goldDeep,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: dark ? AppColors.goldBright : AppColors.goldDeep,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Wishlist heart button with spring pop animation.
class WishlistHeartButton extends StatelessWidget {
  const WishlistHeartButton({
    super.key,
    required this.active,
    required this.onTap,
    this.size = 34,
  });

  final bool active;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      scale: 0.85,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.ivory.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: AppShadows.soft,
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: Icon(
            active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(active),
            size: size * 0.52,
            color: active ? AppColors.ruby : AppColors.inkMuted,
          ),
        ),
      ),
    );
  }
}

/// Celebratory modal dialog with animated gold ring burst on login / purchase / SIP enrollment.
Future<void> showLuxurySuccessSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String detailLabel,
  required String detailValue,
  String ctaLabel = 'Continue Exploring',
  IconData icon = Icons.verified_rounded,
}) {
  HapticFeedback.mediumImpact();
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => _SuccessSheetContent(
      title: title,
      subtitle: subtitle,
      detailLabel: detailLabel,
      detailValue: detailValue,
      ctaLabel: ctaLabel,
      icon: icon,
    ),
  );
}

class _SuccessSheetContent extends StatefulWidget {
  const _SuccessSheetContent({
    required this.title,
    required this.subtitle,
    required this.detailLabel,
    required this.detailValue,
    required this.ctaLabel,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String detailLabel;
  final String detailValue;
  final String ctaLabel;
  final IconData icon;

  @override
  State<_SuccessSheetContent> createState() => _SuccessSheetContentState();
}

class _SuccessSheetContentState extends State<_SuccessSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        gradient: AppColors.obsidianGradient,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
        boxShadow: AppShadows.lifted,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, _) {
              final p = Curves.easeOutBack.transform(_controller.value);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: (1 - _controller.value).clamp(0.0, 1.0) * 0.65,
                    child: Container(
                      width: 64 + 62 * _controller.value,
                      height: 64 + 62 * _controller.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldBright, width: 2),
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: p.clamp(0.1, 1.15),
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldGradient,
                        boxShadow: AppShadows.goldGlow,
                      ),
                      child: Icon(
                        widget.icon,
                        size: 34,
                        color: AppColors.obsidian,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: AppText.display(25, color: AppColors.inkOnDark),
          ),
          const SizedBox(height: 8),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: AppText.body(13.5, color: AppColors.inkOnDarkMuted),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.obsidianCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.obsidianBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.detailLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(13, color: AppColors.inkOnDarkMuted),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      widget.detailValue,
                      style: AppText.price(16, color: AppColors.goldBright),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          GoldGradientButton(
            label: widget.ctaLabel,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Safe asset image helper that renders a refined luxury placeholder if an asset is missing.
class JewelleryImage extends StatelessWidget {
  const JewelleryImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String assetPath;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => Container(
        decoration: const BoxDecoration(gradient: AppColors.cardGoldGlow),
        alignment: Alignment.center,
        child: const AureliaCrest(size: 46, color: AppColors.gold),
      ),
    );
  }
}

/// Subtle snack toast styled to match Aurelia's obsidian/gold aesthetic.
void showLuxuryToast(BuildContext context, String message, {IconData icon = Icons.check_circle_rounded}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.obsidianRaised,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      duration: const Duration(milliseconds: 2200),
      content: Row(
        children: [
          Icon(icon, color: AppColors.goldBright, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppText.body(13, color: AppColors.inkOnDark, weight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ),
  );
}
