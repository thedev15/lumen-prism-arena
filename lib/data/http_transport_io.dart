import 'dart:convert';
import 'dart:io';

const Duration _timeout = Duration(seconds: 2);

/// Sends a GET request on mobile/desktop and returns the body on HTTP 200.
///
/// Never throws: any network, timeout or decoding failure yields null.
Future<String?> httpGet(String url) => _send('GET', url, null);

/// Sends a JSON POST request and returns the body on HTTP 200.
///
/// Never throws: any network, timeout or decoding failure yields null.
Future<String?> httpPost(String url, String body) => _send('POST', url, body);

Future<String?> _send(String method, String url, String? body) async {
  final client = HttpClient()..connectionTimeout = _timeout;
  try {
    final uri = Uri.parse(url);
    final request = method == 'POST'
        ? await client.postUrl(uri).timeout(_timeout)
        : await client.getUrl(uri).timeout(_timeout);
    request.headers.contentType = ContentType.json;
    if (body != null) request.write(body);
    final response = await request.close().timeout(_timeout);
    if (response.statusCode != HttpStatus.ok) return null;
    return await response.transform(utf8.decoder).join().timeout(_timeout);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
