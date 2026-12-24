import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/lumen_theme.dart';

class LumenBackground extends StatelessWidget {
  const LumenBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
        color: LumenColors.pearl,
        child: Stack(children: [
          const Positioned(top: -90, left: -70, child: _Glow(color: LumenColors.violet, size: 280)),
          const Positioned(bottom: -100, right: -80, child: _Glow(color: LumenColors.cyan, color2: LumenColors.pink, size: 300)),
          const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _PrismFieldPainter()))),
          child,
        ]),
      );
}

class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82), borderRadius: radius, border: Border.all(color: LumenColors.line),
        boxShadow: [BoxShadow(color: LumenColors.shadow.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(borderRadius: radius, child: Material(color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: radius, child: Padding(padding: padding, child: child)))),
    );
  }
}

class PrismButton extends StatefulWidget {
  const PrismButton({super.key, required this.label, this.icon, required this.onTap,
      this.gradient = LumenColors.prismGradient, this.expand = true});
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Gradient gradient;
  final bool expand;
  @override
  State<PrismButton> createState() => _PrismButtonState();
}

class _PrismButtonState extends State<PrismButton> {
  bool _pressed = false;
  void _press(bool v) { if (_pressed != v) setState(() => _pressed = v); }
  @override
  Widget build(BuildContext context) {
    final icon = widget.icon;
    final label = Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.2));
    return LayoutBuilder(builder: (context, constraints) {
      final bool canExpand = widget.expand && constraints.maxWidth.isFinite;
      return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: widget.onTap,
        onTapDown: (_) => _press(true), onTapUp: (_) => _press(false), onTapCancel: () => _press(false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0, duration: const Duration(milliseconds: 130), curve: Curves.easeOut,
          child: Container(
            width: canExpand ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
            decoration: BoxDecoration(
              gradient: widget.gradient, borderRadius: BorderRadius.circular(999),
              boxShadow: [BoxShadow(color: LumenColors.violet.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            child: Row(
              mainAxisSize: canExpand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, color: Colors.white, size: 18), const SizedBox(width: 8)],
                if (canExpand) Expanded(child: label) else label,
              ],
            ),
          ),
        ),
      );
    });
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, this.icon, required this.onTap});
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    final icon = this.icon;
    return Material(
      color: Colors.white, shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: LumenColors.line)),
      child: InkWell(
        onTap: onTap, borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 18, color: LumenColors.ink), const SizedBox(width: 8)],
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: LumenColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    );
  }
}

class CurrencyPill extends StatelessWidget {
  const CurrencyPill({super.key, required this.icon, required this.amount, required this.color});
  final IconData icon;
  final int amount;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LumenColors.line),
            boxShadow: [BoxShadow(color: LumenColors.shadow.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 28, height: 28, decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.16)),
              child: Icon(icon, size: 16, color: color)),
          const SizedBox(width: 8),
          AnimatedCounter(value: amount, style: const TextStyle(color: LumenColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      );
}

class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({super.key, required this.value, this.style});
  final int value;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: value), duration: const Duration(milliseconds: 600), curve: Curves.easeOut,
        builder: (_, v, _) => Text('$v', style: style),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(title, style: const TextStyle(color: LumenColors.ink, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.2)),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(color: LumenColors.inkSoft, fontSize: 13, height: 1.3, fontWeight: FontWeight.w500)),
        ],
      ])),
      if (trailing != null) ...[const SizedBox(width: 12), trailing],
    ]);
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 20});
  final int stars;
  final double size;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) {
        final filled = i < stars;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: filled ? 0.55 : 1.0, end: 1.0), duration: const Duration(milliseconds: 420), curve: Curves.easeOutBack,
          builder: (_, s, child) => Transform.scale(scale: s, child: child),
          child: Padding(padding: const EdgeInsets.only(right: 2),
              child: Icon(filled ? Icons.star_rounded : Icons.star_border_rounded, size: size,
                  color: filled ? LumenColors.starBright : LumenColors.starDim)),
        );
      }));
}

class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.delayMs = 0});
  final Widget child;
  final int delayMs;
  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    if (widget.delayMs <= 0) {
      _controller.forward();
    } else {
      Future.delayed(Duration(milliseconds: widget.delayMs), () { if (mounted) _controller.forward(); });
    }
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _curve, child: widget.child,
        builder: (_, child) => Opacity(opacity: _curve.value,
            child: Transform.translate(offset: Offset(0, 14 * (1 - _curve.value)), child: child)),
      );
}

class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.color, this.size = 44});
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size, height: size,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(size * 0.3),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.08)]),
            border: Border.all(color: color.withValues(alpha: 0.18))),
        child: Icon(icon, color: color, size: size * 0.5),
      );
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.progress, required this.size, required this.color, required this.child});
  final double progress;
  final double size;
  final Color color;
  final Widget child;
  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _RingPainter(progress: progress, color: color, track: LumenColors.line),
        child: SizedBox(width: size, height: size, child: Center(child: child)),
      );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, this.color2, required this.size});
  final Color color;
  final Color? color2;
  final double size;
  @override
  Widget build(BuildContext context) {
    final second = color2;
    return IgnorePointer(child: Container(width: size, height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [
      color.withValues(alpha: 0.14),
      if (second != null) second.withValues(alpha: 0.10),
      color.withValues(alpha: 0.0),
    ]))));
  }
}

class _PrismFieldPainter extends CustomPainter {
  const _PrismFieldPainter();
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final paint = Paint();
    for (var i = 0; i < 16; i++) {
      final fx = ((i * 37) % 97) / 97, fy = ((i * 53) % 89) / 89, side = 7.0 + (i % 4) * 3.5;
      paint.color = (i.isEven ? LumenColors.violet : LumenColors.cyan).withValues(alpha: 0.06);
      canvas.save();
      canvas.translate(size.width * fx, size.height * fy);
      canvas.rotate(math.pi / 4 + (i % 5) * math.pi / 18);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side), paint);
      canvas.restore();
    }
  }
  @override
  bool shouldRepaint(covariant _PrismFieldPainter oldDelegate) => false;
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.color, required this.track});
  final double progress;
  final Color color;
  final Color track;
  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final base = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..color = track;
    canvas.drawCircle(center, radius, base);
    final p = progress.clamp(0.0, 1.0).toDouble();
    if (p <= 0) return;
    final arc = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round..color = color;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * p, false, arc);
  }
  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}
