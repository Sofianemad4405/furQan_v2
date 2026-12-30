import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import '../../domain/entities/surah.dart';

/// Utility class to capture and share verse cards
class VerseShareUtils {
  /// Captures the widget and shares it as an image
  static Future<void> shareVerse({
    required GlobalKey repaintBoundaryKey,
    required Surah surah,
    required int verseNumber,
    required bool isBasmala,
  }) async {
    final file = await capture(
      repaintBoundaryKey,
      'verse_${surah.index}_$verseNumber',
    );
    final shareText = isBasmala
        ? 'Basmala from Surah ${surah.name}'
        : 'reading_verse_reference'.tr(
            namedArgs: {
              'ayah': Intl.getCurrentLocale().startsWith('ar')
                  ? toArabicDigits('$verseNumber')
                  : '$verseNumber',
              'surah': surah.name,
            },
          );

    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        text: shareText,
        subject: 'reading_verse_subject'.tr(),
      ),
    );
  }

  static Future<XFile> capture(
    GlobalKey repaintBoundaryKey,
    String name,
  ) async {
    final boundary =
        repaintBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;

    if (boundary == null) {
      throw Exception('Could not capture verse card');
    }

    final image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? byteData;
    try {
      byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }
    if (byteData == null) {
      throw Exception('Could not convert image to bytes');
    }

    return pngFile(byteData.buffer.asUint8List(), name);
  }

  static Future<XFile> pngFile(Uint8List bytes, String name) async {
    final tempDir = await getTemporaryDirectory();
    final file = File(
      '${tempDir.path}/${name}_${DateTime.now().microsecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes);
    return XFile(file.path, mimeType: 'image/png');
  }

  static Future<void> sharePage(XFile file, int number, String surah) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        text: 'page_share_title'.tr(
          namedArgs: {
            'surah': surah.isEmpty ? 'quran_reading'.tr() : surah,
            'page': Intl.getCurrentLocale().startsWith('ar')
                ? toArabicDigits('$number')
                : '$number',
          },
        ),
        subject: 'reading_page_subject'.tr(),
      ),
    );
  }
}
