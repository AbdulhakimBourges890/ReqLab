import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reqlab/main.dart';
import 'package:reqlab/services/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Request composer is displayed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    await settings.load();
    await tester.pumpWidget(ReqLabApp(settings: settings));
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Send a request to see the response'), findsOneWidget);
  });

  testWidgets('Request controls adapt to narrow and wide screens', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    await settings.load();
    for (final width in [320.0, 800.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(ReqLabApp(settings: settings));
      await tester.pumpAndSettle();
      expect(find.text('REQUEST'), findsOneWidget);
      expect(find.text('Send'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

}
