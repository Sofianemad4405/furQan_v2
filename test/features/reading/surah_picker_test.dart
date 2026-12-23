import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/presentation/widgets/dialogs/surah_selection_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';


void main() {
  testWidgets(
    'Arabic picker localizes revelation and preserves Latin punctuation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final surah = SurahMeta(
        index: '004',
        count: 176,
        place: 'Medina',
        type: 'Madaniyah',
        title: "An-Nisaa'",
        titleAr: 'النساء',
        titleEn: 'The Women',
      );
      await tester.pumpWidget(
        localizedApp(
          Scaffold(body: SurahSelectionDialog(surahs: [surah])),
          language: 'ar',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('النساء'), findsOneWidget);
      expect(find.text('مدنية'), findsOneWidget);
      expect(find.text('The Women'), findsNothing);
      expect(
        tester.widget<Text>(find.text("An-Nisaa'")).textDirection,
        TextDirection.ltr,
      );
    },
  );
}
