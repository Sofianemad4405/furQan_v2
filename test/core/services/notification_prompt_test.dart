import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('does not repeat the prompt after interrupted onboarding', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();
    final prefs = Prefs(store);
    expect(prefs.shouldPromptForNotifications, isTrue);
    await prefs.markNotificationPromptShown();
    expect(Prefs(store).shouldPromptForNotifications, isFalse);
  });

  test('existing users without the new flag skip the startup prompt', () async {
    SharedPreferences.setMockInitialValues({'is_landing_shown': true});
    final prefs = Prefs(await SharedPreferences.getInstance());
    expect(prefs.shouldPromptForNotifications, isFalse);
  });
}
