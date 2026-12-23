import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/prefs.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this.prefs) : super(ThemeMode.light);
  final Prefs prefs;

  void init() {
    final themeMode = prefs.themeMode;
    emit(
      themeMode == "dark"
          ? ThemeMode.dark
          : themeMode == "system"
          ? ThemeMode.system
          : ThemeMode.light,
    );
  }

  void toggleTheme() {
    emit(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
    prefs.saveThemeMode(state == ThemeMode.dark ? "dark" : "light");
  }

  void changeTheme(String themeMode) {
    emit(
      themeMode == "dark"
          ? ThemeMode.dark
          : themeMode == "light"
          ? ThemeMode.light
          : ThemeMode.system,
    );
    prefs.saveThemeMode(themeMode);
  }
}
