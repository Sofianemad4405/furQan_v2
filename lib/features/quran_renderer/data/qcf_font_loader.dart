/// Dynamic loader & cache for QCF2 per-page Uthmani fonts.
///
/// QCF2 (Quran Complex Font v2) uses one dedicated TrueType font per Mushaf
/// page (604 fonts total: QCF2001.ttf–QCF2604.ttf) plus a Basmala font
/// (QCF2BSML.ttf). Each font maps Private-Use-Area codepoints to the exact
/// glyph images for that page's text layout.
///
/// Fonts are loaded lazily via a platform channel from the native app bundle
/// (Android: install-time asset pack, iOS: folder reference), then registered
/// into the Flutter engine and cached so that each font is loaded at most once.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

/// Singleton service — call [QcfFontLoader.instance] everywhere.
class QcfFontLoader {
  QcfFontLoader._();
  static final QcfFontLoader instance = QcfFontLoader._();

  /// Platform channel to read font bytes from the Android asset pack.
  static const _channel = MethodChannel('com.sofiiiaaan.furqan/fonts');

  /// Set of font families already loaded into the engine.
  final Set<String> _loaded = {};

  /// In-flight loading futures so we don't start duplicate loads.
  final Map<String, Future<String>> _pending = {};

  // --------------------------------------------------------------------------
  // Public API
  // --------------------------------------------------------------------------

  /// Returns the font family name for Mushaf [pageNumber] (1–604).
  ///
  /// The font is loaded into the engine if it hasn't been already, so the
  /// first call for a given page is async, subsequent calls resolve instantly.
  Future<String> loadPageFont(int pageNumber) {
    assert(pageNumber >= 1 && pageNumber <= 604);
    final padded = pageNumber.toString().padLeft(3, '0');
    final family = 'QCF2$padded';
    return _ensureLoaded(family, '$family.ttf');
  }

  /// Returns the font family name for the Basmala glyph font.
  Future<String> loadBasmalaFont() {
    return _ensureLoaded('QCF2BSML', 'QCF2BSML.ttf');
  }

  /// Preloads fonts for a range of pages (e.g. surrounding the current page
  /// in a PageView) so that swiping feels instant.
  Future<void> preloadRange(int center, {int radius = 3}) async {
    final futures = <Future>[];
    for (int p = center - radius; p <= center + radius; p++) {
      if (p >= 1 && p <= 604) futures.add(loadPageFont(p));
    }
    await Future.wait(futures);
  }

  /// Returns the font family name for a page synchronously — but only if it
  /// has already been loaded.  Returns `null` otherwise.
  String? getFontFamilySync(int pageNumber) {
    final padded = pageNumber.toString().padLeft(3, '0');
    final family = 'QCF2$padded';
    return _loaded.contains(family) ? family : null;
  }

  /// Whether the font for [pageNumber] is already cached.
  bool isLoaded(int pageNumber) {
    final padded = pageNumber.toString().padLeft(3, '0');
    return _loaded.contains('QCF2$padded');
  }

  /// Returns the Basmala font family synchronously if already cached, else null.
  String? getBasmalaFontFamilySync() {
    return _loaded.contains('QCF2BSML') ? 'QCF2BSML' : null;
  }

  // --------------------------------------------------------------------------
  // Internals
  // --------------------------------------------------------------------------

  Future<String> _ensureLoaded(String family, String fileName) {
    if (_loaded.contains(family)) return Future.value(family);
    return _pending.putIfAbsent(family, () => _load(family, fileName));
  }

  Future<String> _load(String family, String fileName) async {
    // Both Android and iOS serve font bytes via the same platform channel.
    // Android: reads from install-time asset pack.
    // iOS: reads from the UthmaniFont folder reference in the app bundle.
    final result = await _channel.invokeMethod<Uint8List>(
      'loadFont',
      {'fileName': fileName},
    );
    if (result == null) {
      throw Exception('Platform returned null for font: $fileName');
    }

    await ui.loadFontFromList(result, fontFamily: family);
    _loaded.add(family);
    _pending.remove(family);
    return family;
  }
}
