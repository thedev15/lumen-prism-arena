// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

const Duration _timeout = Duration(seconds: 2);

/// Sends a GET request from the browser and returns the body on HTTP 200.
///
/// Never throws: any network, timeout or decoding failure yields null.
Future<String?> httpGet(String url) => _send('GET', url, null);

/// Sends a JSON POST request from the browser and returns the body on HTTP 200.
///
/// Never throws: any network, timeout or decoding failure yields null.
Future<String?> httpPost(String url, String body) => _send('POST', url, body);

Future<String?> _send(String method, String url, String? body) async {
  try {
    final request = await html.HttpRequest.request(
      url,
      method: method,
      sendData: body,
      requestHeaders: const {'content-type': 'application/json'},
    ).timeout(_timeout);
    if (request.status != 200) return null;
    return request.responseText;
  } catch (_) {
    return null;
  }
}
