import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeCubit', () {
    test('restores light, dark, and system modes from Prefs on init', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': 'system'});
      final sp = await SharedPreferences.getInstance();
      final prefs = Prefs(sp);
      final cubit = ThemeCubit(prefs);

      cubit.init();
      expect(cubit.state, ThemeMode.system);

      cubit.changeTheme('dark');
      expect(cubit.state, ThemeMode.dark);
      expect(prefs.themeMode, 'dark');

      cubit.changeTheme('light');
      expect(cubit.state, ThemeMode.light);
      expect(prefs.themeMode, 'light');

      cubit.changeTheme('system');
      expect(cubit.state, ThemeMode.system);
      expect(prefs.themeMode, 'system');

      final restored = ThemeCubit(prefs)..init();
      expect(restored.state, ThemeMode.system);
      await cubit.close();
      await restored.close();
    });
  });
}
