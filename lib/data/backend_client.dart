import 'dart:convert';

import '../game/levels.dart';
import '../models/models.dart';
import 'http_transport_stub.dart'
    if (dart.library.io) 'http_transport_io.dart'
    if (dart.library.html) 'http_transport_web.dart';

/// Thin client for the optional LUMEN backend.
///
/// Every call degrades gracefully to null/false when the server is
/// unreachable or answers with something unexpected.
class BackendClient {
  BackendClient({this.baseUrl = 'http://localhost:8787'});

  final String baseUrl;

  /// Whether the last profile request reached the backend.
  bool online = false;

  Future<PlayerProfile?> fetchProfile() async {
    final body = await httpGet('$baseUrl/profile');
    if (body == null) {
      online = false;
      return null;
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final profile =
            PlayerProfile.fromJson(decoded.cast<String, dynamic>());
        online = true;
        return profile;
      }
    } catch (_) {
      // Malformed payload: fall through and report offline.
    }
    online = false;
    return null;
  }

  Future<void> saveProfile(PlayerProfile p) async {
    await httpPost('$baseUrl/profile', jsonEncode(p.toJson()));
  }

  Future<List<LeaderboardEntry>?> fetchLeaderboard() async {
    final body = await httpGet('$baseUrl/leaderboard');
    if (body == null) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => LeaderboardEntry.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
    } catch (_) {
      // Malformed payload: treat as unavailable.
    }
    return null;
  }

  Future<void> submitResult(LevelResult r, String name) async {
    await httpPost(
      '$baseUrl/results',
      jsonEncode({...r.toJson(), 'name': name}),
    );
  }

  Future<bool> buy(String itemId) async {
    final body =
        await httpPost('$baseUrl/shop/buy', jsonEncode({'itemId': itemId}));
    if (body == null) return false;
    return body.contains('"ok":true') || body.contains('"ok": true');
  }

  Future<int?> claimDaily() async {
    final body = await httpPost('$baseUrl/daily/claim', jsonEncode(const {}));
    if (body == null) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['coins'] is num) {
        return (decoded['coins'] as num).toInt();
      }
    } catch (_) {
      // Malformed payload: treat as unavailable.
    }
    return null;
  }
}

/// Offline leaderboard seeding so the game always has something to show.
class LocalData {
  static List<LeaderboardEntry> seedLeaderboard(PlayerProfile p) {
    final entries = <LeaderboardEntry>[
      _entry('Adaeze', 4820, 7),
      _entry('Tunde', 4310, 6),
      _entry('Zara', 3980, 5),
      _entry('Kwame', 3540, 4),
      _entry('Nia', 3120, 3),
      _entry('Femi', 2680, 2),
      _entry('Amara', 2210, 1),
    ];

    final rawScore =
        p.levelBest.values.fold<int>(0, (int sum, int v) => sum + v);
    // Cleared levels, capped at the number of levels the game defines.
    final cleared = p.levelBest.values
        .where((int v) => v > 0)
        .length
        .clamp(0, kLevels.length);

    entries.add(LeaderboardEntry(
      name: p.name,
      score: rawScore < 0 ? 0 : rawScore,
      level: cleared,
      isPlayer: true,
    ));

    // Stable sort keeps rivals in seeded order on ties.
    entries.sort((a, b) => b.score.compareTo(a.score));
    return entries;
  }

  static LeaderboardEntry _entry(String name, int score, int level) {
    return LeaderboardEntry(
      name: name,
      score: score,
      level: level,
      isPlayer: false,
    );
  }
}
