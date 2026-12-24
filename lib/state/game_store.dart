import 'package:flutter/foundation.dart';

import '../data/backend_client.dart';
import '../game/levels.dart';
import '../models/models.dart';

/// Central app state for LUMEN Prism Arena.
///
/// Owns the player's [PlayerProfile], the cached leaderboard and every
/// mutation that should be persisted through [BackendClient].
/// Widgets listen via [ChangeNotifier].
class GameStore extends ChangeNotifier {
  GameStore({BackendClient? backend}) : backend = backend ?? BackendClient();

  final BackendClient backend;

  PlayerProfile profile = PlayerProfile();
  List<LeaderboardEntry> leaderboard = [];
  bool ready = false;
  String? lastUnlockedAchievement;

  int totalCollected = 0;
  int totalWins = 0;

  bool get backendOnline => backend.online;

  // ---------------------------------------------------------------------------
  // Boot / sync
  // ---------------------------------------------------------------------------

  Future<void> init() async {
    final remote = await backend.fetchProfile();
    if (remote != null) profile = remote;
    leaderboard =
        await backend.fetchLeaderboard() ?? LocalData.seedLeaderboard(profile);
    ready = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Derived stats
  // ---------------------------------------------------------------------------

  int get totalStars =>
      profile.levelStars.values.fold<int>(0, (sum, s) => sum + s);

  int get totalScore =>
      profile.levelBest.values.fold<int>(0, (sum, s) => sum + s);

  bool isLevelUnlocked(int id) =>
      id <= 1 || (profile.levelStars[id - 1] ?? 0) > 0;

  ShopItem? itemById(String id) {
    for (final item in kShopItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  bool _owns(String id) => profile.ownedItems.contains(id);

  int get equippedSkinColorValue =>
      itemById(profile.equippedSkin)?.colorValue ?? 0xFF7C5CFF;

  double get magnetRadius => _owns('up_magnet') ? 0.115 : 0.075;

  int get bonusHealth => _owns('up_shield') ? 1 : 0;

  int get bonusSeconds => _owns('up_time') ? 10 : 0;

  /// True when the daily gift has not yet been claimed today.
  bool get dailyAvailable => profile.dailyClaimDate != _todayKey();

  // ---------------------------------------------------------------------------
  // Daily reward
  // ---------------------------------------------------------------------------

  Future<int> claimDaily() async {
    if (!dailyAvailable) return 0;
    final coins = (await backend.claimDaily()) ?? 120;
    profile.coins += coins;
    profile.dailyClaimDate = _todayKey();
    _afterChange();
    return coins;
  }

  // ---------------------------------------------------------------------------
  // Shop
  // ---------------------------------------------------------------------------

  /// Returns `null` on success, or a human-readable reason on failure.
  String? buyItem(ShopItem item) {
    if (_owns(item.id)) return 'Already owned';
    if (profile.coins < item.priceCoins || profile.gems < item.priceGems) {
      return 'Not enough currency';
    }
    profile.coins -= item.priceCoins;
    profile.gems -= item.priceGems;
    profile.ownedItems.add(item.id);
    if (item.kind == 'skin') profile.equippedSkin = item.id;
    backend.buy(item.id);
    _checkAchievements();
    _afterChange();
    return null;
  }

  void equipSkin(String id) {
    final item = itemById(id);
    if (item == null || item.kind != 'skin' || !_owns(id)) return;
    if (profile.equippedSkin == id) return;
    profile.equippedSkin = id;
    _afterChange();
  }

  // ---------------------------------------------------------------------------
  // Gameplay results
  // ---------------------------------------------------------------------------

  void completeLevel(LevelResult r) {
    profile.coins += r.coinsEarned;
    totalCollected += r.collected;
    if (r.won) {
      totalWins++;
      final prevStars = profile.levelStars[r.levelId] ?? 0;
      if (r.stars > prevStars) profile.levelStars[r.levelId] = r.stars;
    }
    final prevBest = profile.levelBest[r.levelId] ?? 0;
    if (r.score > prevBest) profile.levelBest[r.levelId] = r.score;
    backend.submitResult(r, profile.name);
    leaderboard = LocalData.seedLeaderboard(profile);
    _checkAchievements(combo: r.bestCombo);
    _afterChange();
  }

  // ---------------------------------------------------------------------------
  // Settings & reset
  // ---------------------------------------------------------------------------

  void setName(String n) {
    profile.name = n;
    _afterChange();
  }

  void setSound(bool v) {
    profile.sound = v;
    _afterChange();
  }

  void setMusic(bool v) {
    profile.music = v;
    _afterChange();
  }

  void setHaptics(bool v) {
    profile.haptics = v;
    _afterChange();
  }

  void resetProgress() {
    profile = PlayerProfile();
    totalCollected = 0;
    totalWins = 0;
    lastUnlockedAchievement = null;
    leaderboard = LocalData.seedLeaderboard(profile);
    _afterChange();
  }

  // ---------------------------------------------------------------------------
  // Achievements
  // ---------------------------------------------------------------------------

  int get _lastLevelId => kLevels.fold<int>(
      0, (maxId, level) => level.id > maxId ? level.id : maxId);

  void _checkAchievements({int combo = 0}) {
    final purchases = profile.ownedItems.length - 1;
    final champion =
        (profile.levelStars[_lastLevelId] ?? 0) > 0 ? 1 : 0;

    int valueFor(String metric) {
      switch (metric) {
        case 'wins':
          return totalWins;
        case 'collected':
          return totalCollected;
        case 'combo':
          return combo;
        case 'stars':
          return totalStars;
        case 'purchases':
          return purchases < 0 ? 0 : purchases;
        case 'champion':
          return champion;
        default:
          return 0;
      }
    }

    for (final a in kAchievements) {
      if (profile.achievements.contains(a.id)) continue;
      if (valueFor(a.metric) >= a.target) {
        profile.achievements.add(a.id);
        lastUnlockedAchievement = a.title;
        profile.gems += 2;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _afterChange() {
    notifyListeners();
    backend.saveProfile(profile);
  }

  static String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }
}
