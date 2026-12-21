import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reqlab/services/api_service.dart';
import 'package:reqlab/services/history_service.dart';
import 'package:reqlab/services/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('URL validation and duplicate query values', () {
    final uri = ApiService.normalizeUrl('example.com/a?x=1&x=2', {'y': '3'});
    expect(uri.queryParametersAll['x'], ['1', '2']);
    expect(uri.queryParameters['y'], '3');
    expect(() => ApiService.normalizeUrl('ftp://example.com', {}), throwsFormatException);
  });

  test('injected client and body timeout', () async {
    final client = MockClient.streaming((request, body) async =>
      http.StreamedResponse(Stream<List<int>>.empty().transform(
        StreamTransformer.fromHandlers(handleDone: (sink) {})), 200));
    final result = await ApiService.send(method: 'GET', url: 'example.com',
      client: client, timeout: const Duration(milliseconds: 20));
    expect(result.errorKind, ApiErrorKind.timeout);
    client.close();
  });

  test('history stores only metadata and limits entries', () async {
    for (var i = 0; i < 105; i++) {
      await HistoryService.add(method: 'POST', url: 'https://example.com/private?token=secret',
        params: {'token': 'secret'}, requestHeaders: {'Authorization': 'secret'},
        requestBody: 'secret', result: ApiResult(time: Duration.zero, body: 'secret'));
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('reqlab_request_history')!;
    expect(raw, isNot(contains('secret')));
    expect(jsonDecode(raw)['version'], 1);
    expect((await HistoryService.getAll()).length, 100);
  });

  test('legacy history is migrated without secrets', () async {
    SharedPreferences.setMockInitialValues({'reqlab_request_history': jsonEncode([
      {'id': '1', 'date': '2025-01-01T00:00:00.000', 'method': 'GET',
       'url': 'https://example.com/private?token=secret',
       'requestHeaders': {'Authorization': 'secret'}, 'responseBody': 'secret'}
    ])});
    final entries = await HistoryService.getAll();
    expect(entries.single.url, 'https://example.com');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('reqlab_request_history'), isNot(contains('secret')));
  });

  test('invalid history is not silently overwritten', () async {
    SharedPreferences.setMockInitialValues({'reqlab_request_history': 'not json'});
    await expectLater(HistoryService.getAll(), throwsFormatException);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('reqlab_request_history'), 'not json');
  });

  test('settings can be changed before load and accent is clamped', () async {
    final settings = SettingsController();
    await settings.setAccent(99999);
    expect(() => settings.accent, returnsNormally);
  });
}
