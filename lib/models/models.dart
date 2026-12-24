// LUMEN — Prism Arena data models.
// Pure Dart: no Flutter imports, so it is safe to use in tests, isolates
// and on-device storage.

const String kDefaultSkin = 'skin_aurora';
const String kDefaultPlayerName = 'Precious';
const int kDefaultCoins = 350;
const int kDefaultGems = 12;

/// Everything persisted about the one local player.
class PlayerProfile {
  PlayerProfile({
    this.name = kDefaultPlayerName,
    this.coins = kDefaultCoins,
    this.gems = kDefaultGems,
    Map<int, int>? levelStars,
    Map<int, int>? levelBest,
    Set<String>? ownedItems,
    this.equippedSkin = kDefaultSkin,
    Set<String>? achievements,
    this.dailyClaimDate,
    this.sound = true,
    this.music = true,
    this.haptics = true,
  })  : levelStars = levelStars ?? <int, int>{},
        levelBest = levelBest ?? <int, int>{},
        ownedItems = ownedItems ?? <String>{kDefaultSkin},
        achievements = achievements ?? <String>{};

  String name;
  int coins;
  int gems;

  /// level id -> stars earned (0..3).
  Map<int, int> levelStars;

  /// level id -> best score.
  Map<int, int> levelBest;

  /// ids of shop items the player owns (skins + upgrades).
  Set<String> ownedItems;

  String equippedSkin;

  /// ids of unlocked achievements.
  Set<String> achievements;

  /// Local date key (yyyy-MM-dd) of the last claimed daily gift.
  String? dailyClaimDate;

  bool sound;
  bool music;
  bool haptics;

  int get totalStars =>
      levelStars.values.fold<int>(0, (int sum, int v) => sum + v);

  /// True when the item is owned, or is the skin currently worn.
  bool owns(String itemId) =>
      ownedItems.contains(itemId) || equippedSkin == itemId;

  /// Lenient parser: any missing or malformed field falls back to its default.
  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    const Set<String> defaultOwned = <String>{kDefaultSkin};
    final Object? rawDate = json['dailyClaimDate'];
    return PlayerProfile(
      name: _asString(json['name'], kDefaultPlayerName),
      coins: _asInt(json['coins'], kDefaultCoins),
      gems: _asInt(json['gems'], kDefaultGems),
      levelStars: _intMap(json['levelStars']),
      levelBest: _intMap(json['levelBest']),
      ownedItems: _stringSet(json['ownedItems'], defaultOwned),
      equippedSkin: _asString(json['equippedSkin'], kDefaultSkin),
      achievements: _stringSet(json['achievements'], const <String>{}),
      dailyClaimDate:
          rawDate is String && rawDate.trim().isNotEmpty ? rawDate.trim() : null,
      sound: _asBool(json['sound'], true),
      music: _asBool(json['music'], true),
      haptics: _asBool(json['haptics'], true),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'coins': coins,
        'gems': gems,
        'levelStars': _intMapToJson(levelStars),
        'levelBest': _intMapToJson(levelBest),
        'ownedItems': ownedItems.toList()..sort(),
        'equippedSkin': equippedSkin,
        'achievements': achievements.toList()..sort(),
        'dailyClaimDate': dailyClaimDate,
        'sound': sound,
        'music': music,
        'haptics': haptics,
      };
}

/// Catalogue entry for a skin or an upgrade in the shop.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    this.priceCoins = 0,
    this.priceGems = 0,
    required this.kind,
    required this.colorValue,
    required this.iconName,
  });

  final String id;
  final String name;
  final String description;
  final int priceCoins;
  final int priceGems;

  /// 'skin' or 'upgrade'.
  final String kind;

  /// ARGB value, converted to a Color in the UI layer.
  final int colorValue;
  final String iconName;

  bool get isSkin => kind == 'skin';
  bool get isUpgrade => kind == 'upgrade';
  bool get costsGems => priceGems > 0;
  bool get isFree => priceCoins <= 0 && priceGems <= 0;
}

/// One unlockable goal tracked against a profile metric.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.metric,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final String iconName;

  /// Profile metric the goal watches, e.g. 'wins', 'prisms', 'combo', 'stars'.
  final String metric;
  final int target;
}

/// Row in the local leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.score,
    required this.level,
    this.isPlayer = false,
  });

  final String name;
  final int score;
  final int level;
  final bool isPlayer;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      name: _asString(json['name'], 'Player'),
      score: _asInt(json['score'], 0),
      level: _asInt(json['level'], 1),
      isPlayer: _asBool(json['isPlayer'], false),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'score': score,
        'level': level,
        'isPlayer': isPlayer,
      };
}

/// Static definition of a playable arena level.
class LevelDef {
  const LevelDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.targetPrisms,
    required this.timeSeconds,
    required this.shardCount,
    required this.shardSpeed,
    required this.paletteIndex,
    required this.rewardCoins,
  });

  final int id;
  final String name;
  final String subtitle;
  final int targetPrisms;
  final int timeSeconds;
  final int shardCount;

  /// Base drifting speed of obstacles, in logical pixels per frame step.
  final double shardSpeed;
  final int paletteIndex;
  final int rewardCoins;
}

/// Outcome of one finished level run.
class LevelResult {
  const LevelResult({
    required this.levelId,
    required this.score,
    required this.stars,
    required this.won,
    this.coinsEarned = 0,
    this.collected = 0,
    this.bestCombo = 0,
  });

  final int levelId;
  final int score;

  /// 0..3.
  final int stars;
  final bool won;
  final int coinsEarned;
  final int collected;
  final int bestCombo;

  factory LevelResult.fromJson(Map<String, dynamic> json) {
    return LevelResult(
      levelId: _asInt(json['levelId'], 1),
      score: _asInt(json['score'], 0),
      stars: _clampInt(_asInt(json['stars'], 0), 0, 3),
      won: _asBool(json['won'], false),
      coinsEarned: _asInt(json['coinsEarned'], 0),
      collected: _asInt(json['collected'], 0),
      bestCombo: _asInt(json['bestCombo'], 0),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'levelId': levelId,
        'score': score,
        'stars': stars,
        'won': won,
        'coinsEarned': coinsEarned,
        'collected': collected,
        'bestCombo': bestCombo,
      };
}

// ─── Parsing helpers ────────────────────────────────────────────────────────

int _clampInt(int value, int low, int high) {
  if (value < low) return low;
  if (value > high) return high;
  return value;
}

int _asInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

bool _asBool(Object? value, bool fallback) =>
    value is bool ? value : fallback;

String _asString(Object? value, String fallback) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return fallback;
}

/// Accepts either `{"3": 2}` or `{3: 2}` and drops anything unusable.
Map<int, int> _intMap(Object? raw) {
  final Map<int, int> out = <int, int>{};
  if (raw is Map) {
    raw.forEach((Object? key, Object? value) {
      final int? k = key is int ? key : int.tryParse('$key');
      final int? v = value is int
          ? value
          : (value is num
              ? value.toInt()
              : int.tryParse('$value'));
      if (k != null && v != null) out[k] = v;
    });
  }
  return out;
}

/// Writes int-keyed maps as `{"3": 2}` with keys in ascending order.
Map<String, int> _intMapToJson(Map<int, int> map) {
  final Map<String, int> out = <String, int>{};
  final List<int> keys = map.keys.toList()..sort();
  for (final int key in keys) {
    out['$key'] = map[key] ?? 0;
  }
  return out;
}

/// Reads a list (or map of flags) of strings; uses [fallback] only when the
/// field is absent or has an unusable shape.
Set<String> _stringSet(Object? raw, Set<String> fallback) {
  if (raw is Iterable) {
    final Set<String> out = <String>{};
    for (final Object? item in raw) {
      if (item is String && item.trim().isNotEmpty) out.add(item.trim());
    }
    return out;
  }
  if (raw is Map) {
    final Set<String> out = <String>{};
    raw.forEach((Object? key, Object? value) {
      final bool enabled = value is bool ? value : value == 1;
      if (enabled && key is String && key.isNotEmpty) out.add(key);
    });
    return out;
  }
  return <String>{...fallback};
}
