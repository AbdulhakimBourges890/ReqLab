import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.date,
    required this.method,
    required this.url,
    required this.params,
    required this.requestHeaders,
    required this.requestBody,
    required this.status,
    required this.reason,
    required this.responseTime,
    required this.responseSize,
    required this.responseHeaders,
    required this.responseBody,
    required this.error,
  });

  final String id;
  final DateTime date;

  final String method;
  final String url;

  final Map<String, String> params;
  final Map<String, String> requestHeaders;
  final String? requestBody;

  final int? status;
  final String? reason;
  final int responseTime;
  final int responseSize;
  final Map<String, String> responseHeaders;
  final String responseBody;
  final String? error;

  bool get failed => error != null;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    Map<String, String> readMap(dynamic value) {
      if (value is! Map) return {};

      return value.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
    }

    return HistoryEntry(
      id: json['id'] ?? '',
      date:
          DateTime.tryParse(json['date'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      method: json['method'] ?? 'GET',
      url: json['url'] ?? '',
      params: readMap(json['params']),
      requestHeaders: readMap(json['requestHeaders']),
      requestBody: json['requestBody'],
      status: json['status'],
      reason: json['reason'],
      responseTime: json['responseTime'] ?? 0,
      responseSize: json['responseSize'] ?? 0,
      responseHeaders: readMap(json['responseHeaders']),
      responseBody: json['responseBody'] ?? '',
      error: json['error'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'method': method,
      'url': url,
      'params': params,
      'requestHeaders': requestHeaders,
      'requestBody': requestBody,
      'status': status,
      'reason': reason,
      'responseTime': responseTime,
      'responseSize': responseSize,
      'responseHeaders': responseHeaders,
      'responseBody': responseBody,
      'error': error,
    };
  }
}

/// Only non-sensitive request metadata is persisted. Existing legacy records are
/// migrated on first read, removing their URLs' paths and all payloads/headers.
class HistoryService {
  static const String _key = 'reqlab_request_history';
  static const int maxEntries = 100;
  static Future<void> _pending = Future.value();
  static int _lastId = 0;

  static String _nextId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastId = now > _lastId ? now : _lastId + 1;
    return _lastId.toString();
  }

  static Future<T> _locked<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }

  static String _origin(String raw) {
    final uri = Uri.tryParse(raw.contains('://') ? raw : 'https://$raw');
    if (uri == null || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) {
      return '(invalid URL)';
    }
    return Uri(scheme: uri.scheme, host: uri.host, port: uri.hasPort ? uri.port : null).toString();
  }

  static HistoryEntry _sanitize(HistoryEntry e) => HistoryEntry(
    id: e.id, date: e.date, method: e.method, url: _origin(e.url),
    params: {}, requestHeaders: {}, requestBody: null, status: e.status,
    reason: null, responseTime: e.responseTime, responseSize: e.responseSize,
    responseHeaders: {}, responseBody: '', error: e.failed ? 'Request failed' : null,
  );

  static Future<List<HistoryEntry>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    final dynamic data;
    if (decoded is List) {
      data = decoded; // Legacy unversioned data.
    } else if (decoded is Map && decoded['version'] == 1 && decoded['entries'] is List) {
      data = decoded['entries'];
    } else {
      throw const FormatException('Unsupported or invalid history format');
    }
    final entries = (data as List).map((item) {
      if (item is! Map) throw const FormatException('Invalid history entry');
      return _sanitize(HistoryEntry.fromJson(Map<String, dynamic>.from(item)));
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
    final limited = entries.take(maxEntries).toList();
    // Rewrite legacy data immediately so old plaintext is not retained.
    if (decoded is List) await _write(limited);
    return limited;
  }

  static Future<void> _write(List<HistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_key, jsonEncode({
      'version': 1, 'entries': entries.take(maxEntries).map((e) => _sanitize(e).toJson()).toList(),
    }));
    if (!ok) throw StateError('Could not save history');
  }

  static Future<List<HistoryEntry>> getAll() => _locked(_read);

  static Future<void> add({required String method, required String url,
    required Map<String, String> params, required Map<String, String> requestHeaders,
    required String? requestBody, required ApiResult result}) => _locked(() async {
    final entries = await _read();
    entries.insert(0, HistoryEntry(id: _nextId(),
      date: DateTime.now(), method: method, url: url, params: {}, requestHeaders: {},
      requestBody: null, status: result.status, reason: null,
      responseTime: result.time.inMilliseconds, responseSize: result.size,
      responseHeaders: {}, responseBody: '', error: result.failed ? 'Request failed' : null));
    await _write(entries);
  });

  static Future<void> restore(HistoryEntry entry) => _locked(() async {
    final entries = await _read();
    entries.removeWhere((e) => e.id == entry.id);
    entries.add(_sanitize(entry));
    entries.sort((a, b) => b.date.compareTo(a.date));
    await _write(entries);
  });

  static Future<void> delete(String id) => _locked(() async {
    final entries = await _read();
    entries.removeWhere((e) => e.id == id);
    await _write(entries);
  });

  static Future<void> clear() => _locked(() async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.remove(_key)) throw StateError('Could not clear history');
  });
}
