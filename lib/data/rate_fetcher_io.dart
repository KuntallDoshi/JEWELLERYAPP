import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Zero-dependency HTTP JSON getter for iOS/Android/macOS using dart:io.
Future<String?> fetchJsonText(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  try {
    final req = await client.getUrl(Uri.parse(url)).timeout(
      const Duration(seconds: 5),
    );
    req.headers.set('Accept', 'application/json');
    final res = await req.close().timeout(const Duration(seconds: 5));
    if (res.statusCode != 200) return null;
    final body = await res.transform(utf8.decoder).join().timeout(
      const Duration(seconds: 5),
    );
    return body;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
