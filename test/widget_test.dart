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
}
