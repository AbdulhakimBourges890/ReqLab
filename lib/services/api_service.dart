import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

enum ApiErrorKind { invalidUrl, timeout, connection, responseTooLarge, other }

class ApiResult {
  ApiResult({this.status, this.reason, required this.time, this.size = 0,
    this.headers = const {}, this.body = '', this.error, this.errorKind});
  final int? status;
  final String? reason;
  final Duration time;
  final int size;
  final Map<String, String> headers;
  final String body;
  final String? error;
  final ApiErrorKind? errorKind;
  bool get failed => error != null;
}

class ApiService {
  static const maxResponseBytes = 5 * 1024 * 1024;

  static Uri normalizeUrl(String url, Map<String, String> params) {
    var raw = url.trim();
    if (raw.isEmpty) throw const FormatException('URL is empty');
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(raw)) {
      raw = 'https://$raw';
    }
    final uri = Uri.parse(raw);
    if (!['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      throw const FormatException('Expected an HTTP or HTTPS URL without credentials');
    }
    if (params.isEmpty) return uri;
    final additions = Uri(queryParameters: params).query;
    return uri.replace(query: uri.hasQuery && uri.query.isNotEmpty
        ? '${uri.query}&$additions' : additions);
  }

  static Future<ApiResult> send({required String method, required String url,
    Map<String, String> params = const {}, Map<String, String> headers = const {},
    String? body, http.Client? client, Duration timeout = const Duration(seconds: 30)}) async {
    final sw = Stopwatch()..start();
    final activeClient = client ?? http.Client();
    try {
      final uri = normalizeUrl(url, params);
      final req = http.Request(method, uri)..headers.addAll(headers);
      if (body != null && body.isNotEmpty) req.body = body;
      Future<ApiResult> execute() async {
        final streamed = await activeClient.send(req);
        final bytes = BytesBuilder(copy: false);
        var size = 0;
        await for (final chunk in streamed.stream) {
          size += chunk.length;
          if (size > maxResponseBytes) throw const _ResponseTooLarge();
          bytes.add(chunk);
        }
        final res = http.Response.bytes(bytes.takeBytes(), streamed.statusCode,
            headers: streamed.headers, reasonPhrase: streamed.reasonPhrase,
            request: streamed.request);
        return ApiResult(status: res.statusCode, reason: res.reasonPhrase,
            time: sw.elapsed, size: size, headers: res.headers, body: _pretty(res.body));
      }
      return await execute().timeout(timeout);
    } catch (e) {
      final kind = e is TimeoutException ? ApiErrorKind.timeout
          : e is FormatException ? ApiErrorKind.invalidUrl
          : e is _ResponseTooLarge ? ApiErrorKind.responseTooLarge
          : e is SocketException || e is http.ClientException ? ApiErrorKind.connection
          : ApiErrorKind.other;
      return ApiResult(time: sw.elapsed, error: e.toString(), errorKind: kind);
    } finally {
      // Closing our client also aborts outstanding I/O on timeout.
      if (client == null) activeClient.close();
    }
  }

  static String _pretty(String raw) {
    try { return const JsonEncoder.withIndent('  ').convert(jsonDecode(raw)); }
    catch (_) { return raw; }
  }
}

class _ResponseTooLarge implements Exception {
  const _ResponseTooLarge();
  @override
  String toString() => 'Response exceeds the 5 MiB limit';
}
