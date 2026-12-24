import 'dart:math' as math;
import '../models/models.dart';

enum GameState { playing, paused, won, lost }

class Prism {
  double x, y, hue, pulse;
  Prism(this.x, this.y, this.hue, [this.pulse = 0]);
}

class Shard {
  double x, y, vx, vy, angle, spin;
  Shard(this.x, this.y, this.vx, this.vy, [this.angle = 0, this.spin = 0]);
}

class Particle {
  double x, y, vx, vy, life, maxLife, hue, size;
  Particle(this.x, this.y, this.vx, this.vy, this.life, this.maxLife,
      this.hue, this.size);
}

class ScorePopup {
  double x, y, life;
  String text;
  ScorePopup(this.x, this.y, this.life, this.text);
}

class TrailPoint {
  double x, y, life;
  TrailPoint(this.x, this.y, this.life);
}

class GameEngine {
  GameEngine({
    required this.level,
    int seed = 7,
    this.magnetRadius = 0.075,
    this.bonusHealth = 0,
    this.bonusSeconds = 0,
  })  : _rng = math.Random(seed),
        health = 3 + bonusHealth,
        maxHealth = 3 + bonusHealth,
        timeLeft = level.timeSeconds.toDouble() + bonusSeconds {
    _spawnInitial();
  }

  final LevelDef level;
  final double magnetRadius;
  final int bonusHealth;
  final int bonusSeconds;
  final math.Random _rng;

  final List<Prism> prisms = [];
  final List<Shard> shards = [];
  final List<Particle> particles = [];
  final List<ScorePopup> popups = [];
  final List<TrailPoint> trail = [];

  double playerX = 0.5, playerY = 0.72;
  double targetX = 0.5, targetY = 0.72;
  int score = 0, combo = 0, bestCombo = 0, collected = 0;
  int health;
  final int maxHealth;
  double timeLeft;
  double elapsed = 0, shake = 0, invulnerable = 0, comboTimer = 0;
  GameState state = GameState.playing;
  bool justHit = false, justCollected = false;

  void _spawnInitial() {
    final n = level.targetPrisms + 4;
    for (var i = 0; i < n; i++) {
      final p = _pos(minPlayerDist: 0.18);
      final hue = i * 360 / n + _rng.nextDouble() * 18;
      prisms.add(Prism(p.$1, p.$2, hue));
    }
    for (var i = 0; i < level.shardCount; i++) {
      _spawnShard();
    }
  }

  (double, double) _pos({double minPlayerDist = 0}) {
    var x = 0.08 + _rng.nextDouble() * 0.84;
    var y = 0.08 + _rng.nextDouble() * 0.84;
    if (minPlayerDist > 0) {
      for (var i = 0; i < 20; i++) {
        final dx = x - playerX, dy = y - playerY;
        if (dx * dx + dy * dy >= minPlayerDist * minPlayerDist) break;
        x = 0.08 + _rng.nextDouble() * 0.84;
        y = 0.08 + _rng.nextDouble() * 0.84;
      }
    }
    return (x, y);
  }

  void _spawnPrism() {
    final p = _pos(minPlayerDist: 0.18);
    prisms.add(Prism(p.$1, p.$2, _rng.nextDouble() * 360));
  }

  void _spawnShard() {
    final a = _rng.nextDouble() * math.pi * 2;
    final sp = level.shardSpeed.toDouble();
    final p = _pos();
    shards.add(Shard(p.$1, p.$2, math.cos(a) * sp, math.sin(a) * sp,
        _rng.nextDouble() * math.pi * 2, (_rng.nextDouble() - 0.5) * 5));
  }

  void setTarget(double x, double y) {
    targetX = x.clamp(0.04, 0.96).toDouble();
    targetY = y.clamp(0.04, 0.96).toDouble();
  }

  void pause() {
    if (state == GameState.playing) state = GameState.paused;
  }

  void resume() {
    if (state == GameState.paused) state = GameState.playing;
  }

  void _burst(double x, double y, int n, double hue) {
    for (var i = 0; i < n; i++) {
      final a = _rng.nextDouble() * math.pi * 2;
      final sp = 0.08 + _rng.nextDouble() * 0.22;
      particles.add(Particle(x, y, math.cos(a) * sp, math.sin(a) * sp, 0.5,
          0.5, hue + _rng.nextDouble() * 40 - 20, 0.004 + _rng.nextDouble() * 0.006));
    }
  }

  void update(double dt) {
    if (state != GameState.playing) return;
    if (dt > 0.05) dt = 0.05;
    justHit = false;
    justCollected = false;
    elapsed += dt;
    timeLeft -= dt;
    if (timeLeft <= 0) {
      timeLeft = 0;
      state = GameState.lost;
      return;
    }

    final k = 1 - math.exp(-10 * dt);
    playerX += (targetX - playerX) * k;
    playerY += (targetY - playerY) * k;

    trail.add(TrailPoint(playerX, playerY, 0.35));
    for (final t in trail) {
      t.life -= dt;
    }
    trail.removeWhere((t) => t.life <= 0);
    while (trail.length > 24) {
      trail.removeAt(0);
    }

    for (final s in shards) {
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.angle += s.spin * dt;
      if (s.x < 0.04) {
        s.x = 0.04;
        s.vx = s.vx.abs();
      }
      if (s.x > 0.96) {
        s.x = 0.96;
        s.vx = -s.vx.abs();
      }
      if (s.y < 0.04) {
        s.y = 0.04;
        s.vy = s.vy.abs();
      }
      if (s.y > 0.96) {
        s.y = 0.96;
        s.vy = -s.vy.abs();
      }
    }

    for (final p in prisms) {
      p.pulse += dt * 3;
      final dx = playerX - p.x, dy = playerY - p.y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d > 1e-6 && d < magnetRadius * 2.2) {
        final m = math.min(0.35 * dt, d);
        p.x += dx / d * m;
        p.y += dy / d * m;
      }
    }

    const collectR = 0.055;
    for (final p in prisms.toList()) {
      final dx = playerX - p.x, dy = playerY - p.y;
      if (dx * dx + dy * dy < collectR * collectR) {
        collected++;
        combo++;
        if (combo > bestCombo) bestCombo = combo;
        comboTimer = 2.5;
        final points = 10 * math.min<int>(combo, 8);
        score += points;
        popups.add(ScorePopup(p.x, p.y, 0.9, '+$points'));
        _burst(p.x, p.y, 14, p.hue);
        justCollected = true;
        prisms.remove(p);
        if (collected < level.targetPrisms) _spawnPrism();
      }
    }
    if (collected >= level.targetPrisms) state = GameState.won;

    if (state == GameState.playing) {
      comboTimer -= dt;
      if (comboTimer <= 0) {
        comboTimer = 0;
        combo = 0;
      }
    }

    if (state == GameState.playing && invulnerable <= 0) {
      const hitR = 0.05;
      for (final s in shards) {
        final dx = playerX - s.x, dy = playerY - s.y;
        if (dx * dx + dy * dy < hitR * hitR) {
          health--;
          combo = 0;
          comboTimer = 0;
          shake = 1;
          invulnerable = 1.2;
          justHit = true;
          _burst(playerX, playerY, 18, 0);
          if (health <= 0) {
            health = 0;
            state = GameState.lost;
          }
          break;
        }
      }
    }

    for (final p in particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 0.25 * dt;
      p.life -= dt;
    }
    particles.removeWhere((p) => p.life <= 0);

    for (final p in popups) {
      p.y -= 0.18 * dt;
      p.life -= dt;
    }
    popups.removeWhere((p) => p.life <= 0);

    shake = math.max(0, shake - dt * 2.2);
    invulnerable = math.max(0, invulnerable - dt);
  }

  int get stars {
    if (state != GameState.won) return 0;
    if (health >= maxHealth) return 3;
    if (health >= maxHealth - 1) return 2;
    return 1;
  }

  int get coinsEarned => state == GameState.won
      ? level.rewardCoins + score ~/ 25
      : score ~/ 50;

  double get progress => level.targetPrisms <= 0
      ? 1.0
      : (collected / level.targetPrisms).clamp(0.0, 1.0).toDouble();

  LevelResult toResult() => LevelResult(
        levelId: level.id,
        score: score,
        stars: stars,
        won: state == GameState.won,
        coinsEarned: coinsEarned,
        collected: collected,
        bestCombo: bestCombo,
      );
}
