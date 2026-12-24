
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import '../state/game_store.dart';
import '../models/models.dart';
import '../game/levels.dart';
import '../game/game_engine.dart';
import '../game/arena_painter.dart';

const Color _coral = Color(0xFFFF6B6B);
const Color _violet = Color(0xFF7C4DFF);
const Color _pink = Color(0xFFFF4FA3);
const Color _ink = Color(0xFF1B1B2F);
const Color _muted = Color(0xFF6B6B85);
const LinearGradient _prismGrad = LinearGradient(colors: <Color>[Color(0xFF7C4DFF), Color(0xFFFF4FA3)]);

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.store, required this.level});

  final GameStore store;
  final LevelDef level;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameEngine engine;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _tick = 0;
  bool _reported = false;
  bool _hapticFlip = false;
  int _bestCombo = 0;
  LevelResult? _result;

  @override
  void initState() {
    super.initState();
    engine = _makeEngine();
    _ticker = createTicker(_onTick)..start();
  }

  GameEngine _makeEngine() => GameEngine(
        level: widget.level,
        seed: widget.level.id * 31 + 7,
        magnetRadius: widget.store.magnetRadius,
        bonusHealth: widget.store.bonusHealth,
        bonusSeconds: widget.store.bonusSeconds,
      );

  void _onTick(Duration elapsed) {
    if (!mounted) return;
    var dt = (elapsed - _last).inMicroseconds / 1000000.0;
    _last = elapsed;
    if (dt < 0) dt = 0;
    if (dt > 0.05) dt = 0.05;

    engine.update(dt);
    _tick += dt;
    if (engine.combo > _bestCombo) _bestCombo = engine.combo;

    final haptics = widget.store.profile.haptics;
    if (haptics && engine.justHit) HapticFeedback.mediumImpact();
    if (haptics && engine.justCollected) {
      _hapticFlip = !_hapticFlip;
      if (_hapticFlip) HapticFeedback.lightImpact();
    }

    final ended = engine.state == GameState.won || engine.state == GameState.lost;
    if (ended && !_reported) {
      _reported = true;
      _result = engine.toResult();
      widget.store.completeLevel(_result!);
      _ticker.stop();
    }
    setState(() {});
  }

  void _restart() {
    setState(() {
      engine = _makeEngine();
      _reported = false;
      _result = null;
      _bestCombo = 0;
      _last = Duration.zero;
      _tick = 0;
    });
    if (!_ticker.isActive) _ticker.start();
  }

  void _togglePause() {
    setState(() {
      if (engine.state == GameState.paused) {
        engine.resume();
      } else if (engine.state == GameState.playing) {
        engine.pause();
      }
    });
  }

  void _goal(double dx, double dy, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final x = (dx / size.width).clamp(0.0, 1.0);
    final y = (dy / size.height).clamp(0.0, 1.0);
    engine.setTarget(x, y);
  }

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  LevelDef? _nextLevel() {
    final i = kLevels.indexWhere((l) => l.id == widget.level.id);
    if (i < 0 || i + 1 >= kLevels.length) return null;
    final n = kLevels[i + 1];
    return widget.store.isLevelUnlocked(n.id) ? n : null;
  }

  void _next(LevelDef next) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(store: widget.store, level: next),
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = engine.state;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LumenBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _topBar(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _hud(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _arena(),
                    ),
                  ),
                ],
              ),
              if (s == GameState.paused) _pausedOverlay(),
              if (s == GameState.won) _wonOverlay(),
              if (s == GameState.lost) _lostOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded, color: _ink),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.level.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  widget.level.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Pause',
            icon: Icon(
              engine.state == GameState.paused
                  ? Icons.play_arrow_rounded
                  : Icons.pause_rounded,
              color: _ink,
            ),
            onPressed: _togglePause,
          ),
        ],
      ),
    );
  }

  Widget _hud() {
    final secs = engine.timeLeft.ceil();
    final target = engine.progress > 0
        ? (engine.collected / engine.progress).round()
        : engine.collected;
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Score',
                          style: TextStyle(color: _muted, fontSize: 11)),
                      AnimatedCounter(
                        value: engine.score,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                if (engine.combo >= 3)
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: 1),
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _pink.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'x${engine.combo}',
                        style: const TextStyle(
                          color: _pink,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(
                    engine.maxHealth,
                    (i) => Icon(
                      Icons.favorite_rounded,
                      size: 18,
                      color: i < engine.health
                          ? _coral
                          : _ink.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (secs < 10 ? _coral : _violet).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_rounded,
                          size: 15, color: secs < 10 ? _coral : _violet),
                      const SizedBox(width: 4),
                      Text(
                        '${secs}s',
                        style: TextStyle(
                          color: secs < 10 ? _coral : _violet,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.diamond_rounded, size: 15, color: _violet),
                const SizedBox(width: 6),
                Text(
                  '${engine.collected}/$target',
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: engine.progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: _ink.withValues(alpha: 0.08),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(_violet),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _arena() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _goal(d.localPosition.dx, d.localPosition.dy, size),
            onPanStart: (d) => _goal(d.localPosition.dx, d.localPosition.dy, size),
            onPanUpdate: (d) => _goal(d.localPosition.dx, d.localPosition.dy, size),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  size: size,
                  painter: ArenaPainter(
                    engine: engine,
                    skinColor: Color(widget.store.equippedSkinColorValue),
                    tick: _tick,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 14,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 600),
                    opacity: _tick > 3 ? 0 : 1,
                    child: const Text(
                      'Drag to guide your light',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sheet({required Widget child}) {
    return Positioned.fill(
      child: Container(
        color: Colors.white.withValues(alpha: 0.55),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pausedOverlay() {
    return _sheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pause_circle_rounded, size: 52, color: _violet),
          const SizedBox(height: 10),
          const Text(
            'Paused',
            style: TextStyle(
                color: _ink, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          PrismButton(
            label: 'Resume',
            icon: Icons.play_arrow_rounded,
            gradient: _prismGrad,
            onTap: _togglePause,
          ),
          const SizedBox(height: 10),
          GhostButton(
            label: 'Restart',
            icon: Icons.refresh_rounded,
            onTap: _restart,
          ),
          const SizedBox(height: 10),
          GhostButton(
            label: 'Home',
            icon: Icons.home_rounded,
            onTap: _home,
          ),
        ],
      ),
    );
  }

  Widget _wonOverlay() {
    final next = _nextLevel();
    final stars = _result?.stars ?? engine.stars;
    final coins = _result?.coinsEarned ?? engine.coinsEarned;
    final score = _result?.score ?? engine.score;
    return _sheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: _prismGrad,
            ),
            child: const Icon(Icons.emoji_events_rounded,
                color: Colors.white, size: 40),
          ),
          const SizedBox(height: 12),
          const Text(
            'Level Complete!',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: _ink, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          StarRow(stars: stars, size: 36),
          const SizedBox(height: 14),
          Text(
            '$score',
            style: const TextStyle(
                color: _ink, fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const Text('points',
              style: TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 5),
                    Text(
                      '+$coins coins',
                      style: const TextStyle(
                        color: Color(0xFFB45309),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _pink.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded, size: 16, color: _pink),
                    const SizedBox(width: 4),
                    Text(
                      'Best combo x$_bestCombo',
                      style: const TextStyle(
                        color: _pink,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (next != null) ...[
            PrismButton(
              label: 'Next Level',
              icon: Icons.arrow_forward_rounded,
              gradient: _prismGrad,
              onTap: () => _next(next),
            ),
            const SizedBox(height: 10),
          ],
          GhostButton(
            label: 'Replay',
            icon: Icons.refresh_rounded,
            onTap: _restart,
          ),
          const SizedBox(height: 10),
          GhostButton(
            label: 'Home',
            icon: Icons.home_rounded,
            onTap: _home,
          ),
        ],
      ),
    );
  }

  Widget _lostOverlay() {
    final score = _result?.score ?? engine.score;
    return _sheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.dark_mode_rounded, size: 52, color: _muted),
          const SizedBox(height: 10),
          const Text(
            'The light faded',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: _ink, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Score $score  •  ${engine.collected} lights gathered',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          PrismButton(
            label: 'Retry',
            icon: Icons.refresh_rounded,
            gradient: _prismGrad,
            onTap: _restart,
          ),
          const SizedBox(height: 10),
          GhostButton(
            label: 'Home',
            icon: Icons.home_rounded,
            onTap: _home,
          ),
        ],
      ),
    );
  }
}
