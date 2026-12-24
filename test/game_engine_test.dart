import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_game/game/game_engine.dart';
import 'package:lumen_game/game/levels.dart';

void main() {
  group('GameEngine', () {
    test('spawns prisms and shards', () {
      final e = GameEngine(level: kLevels.first, seed: 3);
      expect(e.prisms, isNotEmpty);
      expect(e.shards, isNotEmpty);
    });

    test('collecting a prism increments collected, score and combo', () {
      final e = GameEngine(level: kLevels.first, seed: 3);
      final p = e.prisms.first;
      e.playerX = p.x;
      e.playerY = p.y;
      e.setTarget(p.x, p.y);
      e.shards.clear();
      e.update(0.016);
      expect(e.collected, 1);
      expect(e.score, greaterThan(0));
      expect(e.combo, 1);
    });

    test('shard hit reduces health by one', () {
      final e = GameEngine(level: kLevels.first, seed: 3);
      e.playerX = 0.5;
      e.playerY = 0.72;
      e.invulnerable = 0;
      for (final p in e.prisms) {
        p.x = 0.05;
        p.y = 0.05;
      }
      final s = e.shards.first;
      s.x = e.playerX;
      s.y = e.playerY;
      e.update(0.016);
      expect(e.health, e.maxHealth - 1);
    });

    test('collecting the final prism wins the level', () {
      final e = GameEngine(level: kLevels.first, seed: 3);
      e.collected = kLevels.first.targetPrisms - 1;
      final p = e.prisms.first;
      e.playerX = p.x;
      e.playerY = p.y;
      e.setTarget(p.x, p.y);
      e.shards.clear();
      e.update(0.016);
      expect(e.state, GameState.won);
    });

    test('running out of time loses the level', () {
      final e = GameEngine(level: kLevels.first, seed: 3);
      e.timeLeft = 0.01;
      e.update(0.02);
      expect(e.state, GameState.lost);
    });

    test('pause freezes the timer', () {
      final e = GameEngine(level: kLevels.first, seed: 3);
      e.pause();
      final t = e.timeLeft;
      e.update(1);
      expect(e.timeLeft, t);
    });
  });
}
