import 'dart:convert';
import 'dart:io';

const List<Map<String, Object>> shopItems = [
  {'id': 'skin_solar', 'priceCoins': 450},
  {'id': 'skin_mint', 'priceCoins': 300},
  {'id': 'skin_royal', 'priceGems': 40},
  {'id': 'up_magnet', 'priceCoins': 250},
  {'id': 'up_shield', 'priceCoins': 400},
  {'id': 'up_time', 'priceCoins': 200},
];

const List<Map<String, Object>> rivalSeeds = [
  {'name': 'Adaeze', 'score': 4820, 'level': 14},
  {'name': 'Tunde', 'score': 4310, 'level': 12},
  {'name': 'Zara', 'score': 3980, 'level': 11},
  {'name': 'Kwame', 'score': 3540, 'level': 10},
  {'name': 'Nia', 'score': 3120, 'level': 9},
  {'name': 'Femi', 'score': 2680, 'level': 8},
  {'name': 'Amara', 'score': 2210, 'level': 7},
];

Map<String, dynamic> defaultProfile() => <String, dynamic>{
      'name': 'Precious', 'coins': 350, 'gems': 12,
      'levelStars': <String, dynamic>{}, 'levelBest': <String, dynamic>{},
      'ownedItems': <dynamic>['skin_aurora'], 'equippedSkin': 'skin_aurora',
      'achievements': <dynamic>[], 'dailyClaimDate': null,
      'sound': true, 'music': true, 'haptics': true,
    };

late Map<String, dynamic> profile;
List<dynamic> results = <dynamic>[];
Map<String, dynamic> dailyClaims = <String, dynamic>{};
late File dataFile;

int asInt(Object? v, [int fallback = 0]) => v is num ? v.toInt() : v is String ? int.tryParse(v) ?? fallback : fallback;

File resolveDataFile() {
  final script = Platform.script;
  final dir = script.scheme == 'file' ? File.fromUri(script).parent.path : Directory.current.path;
  return File('$dir${Platform.pathSeparator}data.json');
}

void loadState() {
  profile = defaultProfile();
  results = <dynamic>[];
  dailyClaims = <String, dynamic>{};
  try {
    if (!dataFile.existsSync()) return;
    final decoded = jsonDecode(dataFile.readAsStringSync());
    if (decoded is! Map) return;
    if (decoded['profile'] is Map) {
      profile = <String, dynamic>{...defaultProfile(), ...Map<String, dynamic>.from(decoded['profile'] as Map)};
    }
    if (decoded['results'] is List) results = List<dynamic>.from(decoded['results'] as List);
    if (decoded['dailyClaims'] is Map) dailyClaims = Map<String, dynamic>.from(decoded['dailyClaims'] as Map);
  } catch (_) {
    // Keep in-memory defaults if data.json is missing or corrupted.
  }
}

void saveState() {
  try {
    dataFile.parent.createSync(recursive: true);
    dataFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({'profile': profile, 'results': results, 'dailyClaims': dailyClaims}));
  } catch (_) {
    // Best-effort persistence.
  }
}

void applyCors(HttpHeaders headers) {
  headers.set('Access-Control-Allow-Origin', '*');
  headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  headers.set('Access-Control-Allow-Headers', 'content-type');
}

Future<void> sendJson(HttpResponse res, Object? body, {int status = 200}) async {
  applyCors(res.headers);
  res.statusCode = status;
  res.headers.contentType = ContentType.json;
  res.write(jsonEncode(body));
  await res.close();
}

Future<Map<String, dynamic>> readJsonBody(HttpRequest req) async {
  try {
    final text = await utf8.decoder.bind(req).join();
    if (text.trim().isNotEmpty) {
      final decoded = jsonDecode(text);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
  } catch (_) {}
  return <String, dynamic>{};
}

int playerScore() => profile['levelBest'] is Map
    ? (profile['levelBest'] as Map).values.fold<int>(0, (sum, v) => sum + asInt(v))
    : 0;

int playerLevel() {
  final stars = profile['levelStars'];
  var best = 1;
  if (stars is Map) {
    for (final key in stars.keys) {
      final n = int.tryParse(key.toString());
      if (n != null && n > best) {
        best = n;
      }
    }
  }
  return best;
}

List<Map<String, dynamic>> buildLeaderboard() {
  final board = <Map<String, dynamic>>[
    for (final r in rivalSeeds) {'name': r['name'], 'score': r['score'], 'level': r['level']},
    {'name': profile['name'] ?? 'Precious', 'score': playerScore(), 'level': playerLevel(), 'isPlayer': true},
  ];
  board.sort((a, b) => asInt(b['score']).compareTo(asInt(a['score'])));
  return board;
}

Future<void> handleProfileUpdate(HttpRequest req, HttpResponse res) async {
  final body = await readJsonBody(req);
  for (final entry in body.entries) {
    profile[entry.key] = entry.key == 'coins' || entry.key == 'gems' ? asInt(entry.value) : entry.value;
  }
  saveState();
  await sendJson(res, {'ok': true, 'profile': profile});
}

Future<void> handleResults(HttpRequest req, HttpResponse res) async {
  final body = await readJsonBody(req);
  results.add(body);
  profile['coins'] = asInt(profile['coins']) + asInt(body['coinsEarned']);
  if ((body['levelId'] ?? body['level']) != null) {
    final key = asInt(body['levelId'] ?? body['level']).toString();
    final best = profile['levelBest'] is Map ? Map<String, dynamic>.from(profile['levelBest'] as Map) : <String, dynamic>{};
    final score = asInt(body['score']);
    if (score > asInt(best[key])) {
      best[key] = score;
    }
    profile['levelBest'] = best;
    final stars = profile['levelStars'] is Map ? Map<String, dynamic>.from(profile['levelStars'] as Map) : <String, dynamic>{};
    final earned = asInt(body['stars'] ?? body['levelStars']);
    if (earned > asInt(stars[key])) {
      stars[key] = earned;
    }
    profile['levelStars'] = stars;
  }
  saveState();
  await sendJson(res, {'ok': true});
}

Future<void> handleBuy(HttpRequest req, HttpResponse res) async {
  final body = await readJsonBody(req);
  final itemId = body['itemId']?.toString();
  final item = shopItems.where((i) => i['id'] == itemId).firstOrNull;
  if (item == null) {
    await sendJson(res, {'ok': false, 'error': 'Item not found'}, status: 400);
    return;
  }
  final coinPrice = item['priceCoins'];
  final gemPrice = item['priceGems'];
  final price = coinPrice is int ? coinPrice : gemPrice as int;
  final field = coinPrice is int ? 'coins' : 'gems';
  final balance = asInt(profile[field]);
  if (balance < price) {
    await sendJson(res, {'ok': false, 'error': 'Not enough $field'}, status: 400);
    return;
  }
  profile[field] = balance - price;
  final owned = profile['ownedItems'] is List ? List<dynamic>.from(profile['ownedItems'] as List) : <dynamic>[];
  if (!owned.contains(itemId)) {
    owned.add(itemId);
  }
  profile['ownedItems'] = owned;
  saveState();
  await sendJson(res, {'ok': true});
}

Future<void> handleDailyClaim(HttpRequest req, HttpResponse res) async {
  await readJsonBody(req);
  final today = DateTime.now().toIso8601String().split('T').first;
  if (profile['dailyClaimDate'] == today) {
    await sendJson(res, {'ok': false, 'coins': 0});
    return;
  }
  profile['dailyClaimDate'] = today;
  profile['coins'] = asInt(profile['coins']) + 120;
  dailyClaims[today] = asInt(dailyClaims[today]) + 1;
  saveState();
  await sendJson(res, {'ok': true, 'coins': 120});
}

Future<void> handleRequest(HttpRequest req) async {
  final res = req.response;
  if (req.method == 'OPTIONS') {
    applyCors(res.headers);
    res.statusCode = 204;
    await res.close();
    return;
  }
  switch ('${req.method} ${req.uri.path}') {
    case 'GET /health':
      return sendJson(res, {'ok': true, 'service': 'lumen-local-backend'});
    case 'GET /profile':
      return sendJson(res, profile);
    case 'POST /profile':
      return handleProfileUpdate(req, res);
    case 'GET /leaderboard':
      return sendJson(res, buildLeaderboard());
    case 'POST /results':
      return handleResults(req, res);
    case 'GET /shop':
      return sendJson(res, {'items': shopItems});
    case 'POST /shop/buy':
      return handleBuy(req, res);
    case 'POST /daily/claim':
      return handleDailyClaim(req, res);
    default:
      return sendJson(res, {'ok': false, 'error': 'Not found'}, status: 404);
  }
}

Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.tryParse(args.first) ?? 8787 : 8787;
  dataFile = resolveDataFile();
  loadState();
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('LUMEN local backend listening on http://localhost:$port');
  await for (final req in server) {
    try {
      await handleRequest(req);
    } catch (_) {
      try {
        await sendJson(req.response, {'ok': false, 'error': 'Internal error'}, status: 500);
      } catch (_) {
        // Response may already be closed.
      }
    }
  }
}
