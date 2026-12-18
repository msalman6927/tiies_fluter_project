import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Error with a message that is safe to show to the user.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Minimal JSON client built on `dart:io` (no extra packages needed).
/// Logs every request and response to the `flutter run` terminal.
class ApiClient {
  ApiClient({
    this.baseUrl = 'https://dummyjson.com',
    this.timeout = const Duration(seconds: 15),
  });

  final String baseUrl;
  final Duration timeout;
  final HttpClient _http = HttpClient();

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$baseUrl$path');
    final stopwatch = Stopwatch()..start();
    _log('➡️  POST $uri');
    _log('    body: ${jsonEncode(_redact(body))}');

    try {
      final request = await _http.postUrl(uri).timeout(timeout);
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));

      final response = await request.close().timeout(timeout);
      final raw = await response
          .transform(utf8.decoder)
          .join()
          .timeout(timeout);
      final status = response.statusCode;
      _log('⬅️  $status ${uri.path} (${stopwatch.elapsedMilliseconds} ms)');
      _log('    response: ${_shorten(raw)}');

      final decoded = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw);
      final json = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};

      if (status < 200 || status >= 300) {
        throw ApiException(
          json['message']?.toString() ?? 'Request failed ($status).',
          statusCode: status,
        );
      }
      return json;
    } on TimeoutException {
      _log('❌ Timeout after ${timeout.inSeconds}s');
      throw ApiException('The server took too long to respond. Try again.');
    } on SocketException catch (e) {
      _log('❌ Network error: ${e.message}');
      throw ApiException('No internet connection. Check your network.');
    } on HandshakeException catch (e) {
      _log('❌ TLS error: $e');
      throw ApiException('Secure connection failed. Try again later.');
    } on FormatException {
      _log('❌ Invalid JSON from server');
      throw ApiException('Unexpected response from server.');
    }
  }

  static void _log(String message) => debugPrint('[API] $message');

  /// Never print passwords to the terminal.
  static Map<String, dynamic> _redact(Map<String, dynamic> body) => {
    for (final e in body.entries)
      e.key: e.key.toLowerCase().contains('password') ? '******' : e.value,
  };

  static String _shorten(String s) =>
      s.length > 300 ? '${s.substring(0, 300)}…' : s;
}
