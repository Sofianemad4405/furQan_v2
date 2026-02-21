import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/prefs.dart';
import 'dart:developer';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:get/get.dart';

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

    // 1. Tell EasyLocalization to switch — this updates .tr() translations
    await context.setLocale(newLocale);

    // 2. Persist to prefs
    await prefs.saveLocale(languageCode);

    // 3. Emit new locale — triggers BlocBuilder<LocaleCubit> rebuild
    //    (GetMaterialApp.locale is bound to this state)
    emit(newLocale);

    // 4. Sync GetX locale AFTER EasyLocalization is settled
    Get.updateLocale(newLocale);

    // 5. Force a second emit on the next frame so EasyLocalization's
    //    rebuilt delegates are picked up by all .tr() call sites
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isClosed) emit(newLocale);
    });
    // Refresh location and update widget with new locale
    try {
      final locationService = sl<LocationService>();
      // Refresh address using the new locale context
      await locationService.getUserAddress(context);

      // Update the home widget with the new localized address
      await HomeWidgetService.updateHomeScreenWidget();
    } catch (e) {
      log('Error refreshing location/widget on locale change: $e');
    }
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
