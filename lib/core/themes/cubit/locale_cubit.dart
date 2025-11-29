import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/prefs.dart';

part 'locale_state.dart';

class LocaleCubit extends Cubit<Locale> {
  final Prefs prefs;

  LocaleCubit(this.prefs) : super(const Locale('ar'));

  /// Initialize locale from saved preference
  void init(BuildContext context) {
    final savedLocale = prefs.locale;
    if (savedLocale != null) {
      final locale = Locale(savedLocale);
      emit(locale);
      context.setLocale(locale);
    }
  }

  /// Change the app locale
  Future<void> changeLocale(BuildContext context, String languageCode) async {
    final newLocale = Locale(languageCode);
    // Emit first to trigger rebuilds
    emit(newLocale);
    // Then update easy_localization's context
    await context.setLocale(newLocale);
    // Save to preferences
    await prefs.saveLocale(languageCode);
  }

  /// Toggle between English and Arabic
  Future<void> toggleLocale(BuildContext context) async {
    final newLanguageCode = state.languageCode == 'en' ? 'ar' : 'en';
    await changeLocale(context, newLanguageCode);
  }

  /// Get current language code
  String get currentLanguageCode => state.languageCode;

  /// Check if current language is Arabic
  bool get isArabic => state.languageCode == 'ar';

  /// Check if current language is English
  bool get isEnglish => state.languageCode == 'en';

  /// Get language name for display
  String getLanguageName() {
    switch (state.languageCode) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return 'English';
    }
  }

  /// Get language short name (2 letters)
  String getLanguageShortName() {
    return state.languageCode.toUpperCase();
  }
}
