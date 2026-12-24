import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'game_engine.dart';
import '../theme/lumen_theme.dart';

/// Paints the luminous prism arena: pearl floor, rings, prisms, shards,
/// particles, the player orb and floating score popups.
class ArenaPainter extends CustomPainter {
  const ArenaPainter({
    required this.engine,
    required this.skinColor,
    required this.tick,
  });

  final GameEngine engine;
  final Color skinColor;
  final double tick;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = LumenColors.ink;
    final violet = LumenColors.violet;
    final coral = LumenColors.coral;
    final mist = LumenColors.mist;

    canvas.save();
    canvas.translate(
      math.sin(tick * 40) * engine.shake * 6,
      math.cos(tick * 40) * engine.shake * 6,
    );

    // Pearl arena floor.
    final arena = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(24),
    );
    canvas.drawRRect(
      arena,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, mist],
        ).createShader(Offset.zero & size),
    );

    // Concentric rings.
    final center = size.center(Offset.zero);
    final minSide = math.min(size.width, size.height);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = violet.withValues(alpha: .10);
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, minSide * .11 * i, ringPaint);
    }

    // Dot grid.
    final dotPaint = Paint()..color = ink.withValues(alpha: .05);
    for (double x = 28; x < size.width; x += 28) {
      for (double y = 28; y < size.height; y += 28) {
        canvas.drawCircle(Offset(x, y), 1.4, dotPaint);
      }
    }

    // Arena border.
    canvas.drawRRect(
      arena,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = violet.withValues(alpha: .25),
    );

    // Trail.
    for (final t in engine.trail) {
      final life = t.life.clamp(0.0, 1.0).toDouble();
      canvas.drawCircle(
        Offset(t.x * size.width, t.y * size.height),
        10 * life + 2,
        Paint()..color = skinColor.withValues(alpha: life * .35),
      );
    }

    // Prisms.
    for (final p in engine.prisms) {
      final c = Offset(p.x * size.width, p.y * size.height);
      final s = 15 + math.sin(p.pulse) * 2;
      final col = HSVColor.fromAHSV(1, p.hue, .75, .95).toColor();
      canvas.drawCircle(c, s * 1.8, Paint()..color = col.withValues(alpha: .18));
      final diamond = Path()
        ..moveTo(c.dx, c.dy - s)
        ..lineTo(c.dx + s * .62, c.dy)
        ..lineTo(c.dx, c.dy + s)
        ..lineTo(c.dx - s * .62, c.dy)
        ..close();
      canvas.drawPath(diamond, Paint()..color = col);
      final facet = Path()
        ..moveTo(c.dx, c.dy - s)
        ..lineTo(c.dx, c.dy + s)
        ..lineTo(c.dx - s * .62, c.dy)
        ..close();
      canvas.drawPath(
        facet,
        Paint()..color = HSVColor.fromAHSV(1, p.hue, .85, .62).toColor(),
      );
      canvas.drawCircle(
        Offset(c.dx - s * .18, c.dy - s * .3),
        1.6,
        Paint()..color = Colors.white,
      );
    }

    // Shards.
    final shardFill = Paint()..color = ink;
    final shardStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = coral.withValues(alpha: .85);
    for (final sh in engine.shards) {
      final c = Offset(sh.x * size.width, sh.y * size.height);
      final path = Path();
      for (var i = 0; i < 16; i++) {
        final r = i.isEven ? 15.0 : 6.5;
        final a = sh.angle + i * math.pi / 8;
        final dx = c.dx + math.cos(a) * r;
        final dy = c.dy + math.sin(a) * r;
        if (i == 0) {
          path.moveTo(dx, dy);
        } else {
          path.lineTo(dx, dy);
        }
      }
      path.close();
      canvas.drawPath(path, shardFill);
      canvas.drawPath(path, shardStroke);
    }

    // Particles.
    for (final p in engine.particles) {
      final ratio = p.maxLife <= 0
          ? 0.0
          : (p.life / p.maxLife).clamp(0.0, 1.0).toDouble();
      final col = HSVColor.fromAHSV(1, p.hue, .8, 1).toColor();
      final c = Offset(p.x * size.width, p.y * size.height);
      canvas.drawCircle(c, p.size * 2, Paint()..color = col.withValues(alpha: ratio * .25));
      canvas.drawCircle(c, p.size, Paint()..color = col.withValues(alpha: ratio));
    }

    // Player orb.
    final pc = Offset(engine.playerX * size.width, engine.playerY * size.height);
    final invulnerable = engine.invulnerable > 0;
    final alpha = invulnerable
        ? (.45 + .35 * math.sin(tick * 24)).clamp(0.0, 1.0).toDouble()
        : 1.0;
    canvas.drawCircle(
      pc,
      34,
      Paint()
        ..shader = RadialGradient(
          colors: [
            skinColor.withValues(alpha: .35),
            skinColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: pc, radius: 34)),
    );
    final orbRect = Rect.fromCircle(center: pc, radius: 17);
    canvas.drawCircle(
      pc,
      17,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.4),
          radius: .9,
          colors: [
            Color.lerp(skinColor, Colors.white, .25)!.withValues(alpha: alpha),
            Colors.white.withValues(alpha: alpha),
          ],
        ).createShader(orbRect),
    );
    canvas.drawCircle(
      Offset(pc.dx - 5, pc.dy - 6),
      4,
      Paint()..color = Colors.white.withValues(alpha: .85 * alpha),
    );
    canvas.drawCircle(
      pc,
      17,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: .9 * alpha),
    );

    // Score popups.
    for (final p in engine.popups) {
      final a = p.life.clamp(0.0, 1.0).toDouble();
      final tp = TextPainter(
        text: TextSpan(
          text: p.text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            letterSpacing: .3,
            color: ink.withValues(alpha: a),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          p.x * size.width - tp.width / 2,
          p.y * size.height - 18 - (1 - a) * 26,
        ),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) => true;
}
