import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/app/app_repositories.dart';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class TestTranslations extends AssetLoader {
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync());
}

Widget localizedApp(Widget home, {String language = 'en', double scale = 1}) {
  final locale = Locale(language);
  return EasyLocalization(
    supportedLocales: [locale],
    startLocale: locale,
    saveLocale: false,
    path: 'assets/translations',
    assetLoader: TestTranslations(),
    child: Builder(
      builder: (context) => MaterialApp(
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: AppRepositories(
            child: sl.isRegistered<ResumeJourneyService>()
                ? ResumeJourneyScope(
                    service: sl<ResumeJourneyService>(),
                    child: child!,
                  )
                : child!,
          ),
        ),
        home: home,
      ),
    ),
  );
}
