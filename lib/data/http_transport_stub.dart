/// Fallback transport used when no platform HTTP stack is available.
///
/// Both calls fail quietly so callers can stay offline-first.
Future<String?> httpGet(String url) async => null;

Future<String?> httpPost(String url, String body) async => null;
