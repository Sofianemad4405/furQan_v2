/// Dynamic loader & cache for QCF2 per-page Uthmani fonts.
///
/// QCF2 (Quran Complex Font v2) uses one dedicated WOFF font per Mushaf
/// page (604 fonts total: QCF2001.woff–QCF2604.woff) plus a Basmala font
/// (QCF2BSML.woff). Each font maps Private-Use-Area codepoints to the exact
/// glyph images for that page's text layout.
///
/// Fonts are loaded lazily via [FontLoader] from Flutter assets, then cached
/// so that each font is loaded at most once.
library;

import 'dart:developer' as dev;
import 'package:flutter/services.dart';

/// Returns the per-page QCF font family name for a given [pageNumber].
///
/// Family names match the WOFF filenames: QCF2001, QCF2002, … QCF2604.
String qcfFontFamily(int pageNumber) {
  final page = pageNumber.clamp(1, 604);
  return 'QCF2${page.toString().padLeft(3, '0')}';
}

/// Font family for the Bismillah / Basmala line.
const String kQcfBsmlFamily = 'QCF2BSML';

/// Alias kept for backward-compatibility.
const String kUthmanicFontFamily = 'QCF2001';

/// Asset path prefix for the per-page WOFF fonts.
const String _kFontAssetDir = 'assets/uthmani_fonts';

/// Singleton service that loads QCF per-page fonts from [_kFontAssetDir].
///
/// Call [loadPageFont] before rendering a page. Nearby pages are loaded
/// in the background by [preloadRange].
class QcfFontLoader {
  QcfFontLoader._();
  static final QcfFontLoader instance = QcfFontLoader._();

  final Set<String> _loaded = {};
  final Map<String, Future<void>> _pending = {};

  /// Returns the font family name for [pageNumber] synchronously,
  /// but only if it has already been loaded. Returns `null` otherwise.
  String? getFontFamilySync(int pageNumber) {
    final family = qcfFontFamily(pageNumber);
    return _loaded.contains(family) ? family : null;
  }

  /// Loads the font for [pageNumber] from local assets if not already loaded.
  /// Returns the font family name.
  Future<String> loadPageFont(int pageNumber) async {
    final page = pageNumber.clamp(1, 604);
    final family = qcfFontFamily(page);
    if (_loaded.contains(family)) return family;
    await _pending.putIfAbsent(
      family,
      () => _doLoad(family, '$_kFontAssetDir/$family.woff'),
    );
    return family;
  }

  /// Loads the Bismillah font.
  Future<void> loadBsmlFont() {
    if (_loaded.contains(kQcfBsmlFamily)) return Future.value();
    return _pending.putIfAbsent(
      kQcfBsmlFamily,
      () => _doLoad(kQcfBsmlFamily, '$_kFontAssetDir/QCF2BSML.woff'),
    );
  }

  /// Returns the Basmala font family synchronously if already cached.
  String? getBasmalaFontFamilySync() {
    return _loaded.contains(kQcfBsmlFamily) ? kQcfBsmlFamily : null;
  }

  /// Loads the target page and [radius] pages on each side in the background.
  Future<void> preloadRange(int center, {int radius = 6}) async {
    final tasks = <Future<void>>[];
    for (int i = center - radius; i <= center + radius; i++) {
      if (i >= 1 && i <= 604) tasks.add(loadPageFont(i));
    }
    await Future.wait(tasks);
  }

  /// Fire-and-forget: preload [count] pages starting from [from] (exclusive).
  /// Pass a positive [count] to preload forward, negative to preload backward.
  void preloadAhead(int from, {int count = 6}) {
    final step = count >= 0 ? 1 : -1;
    for (int i = 1; i <= count.abs(); i++) {
      final page = from + step * i;
      if (page >= 1 && page <= 604) {
        loadPageFont(page); // intentionally unawaited
      }
    }
  }

  /// Whether the font for [pageNumber] is already resident in memory.
  bool isLoaded(int pageNumber) =>
      _loaded.contains(qcfFontFamily(pageNumber.clamp(1, 604)));

  /// Returns status compatible with legacy UI code.
  Future<FontDownloadStatus> getAssetPackStatus() async =>
      const FontDownloadStatus(status: 'installed', progress: 1.0);

  /// No-op — fonts are bundled in the app.
  Future<bool> downloadFontPack({
    void Function(FontDownloadStatus status)? onProgress,
  }) async {
    onProgress?.call(
      const FontDownloadStatus(status: 'installed', progress: 1.0),
    );
    return true;
  }

  // ── internal ──────────────────────────────────────────────────────────────

  Future<void> _doLoad(String family, String assetPath) async {
    try {
      final loader = FontLoader(family);
      loader.addFont(rootBundle.load(assetPath));
      await loader.load();
      _loaded.add(family);
      _pending.remove(family);
    } catch (e) {
      _pending.remove(family);
      dev.log('⚠️ [QcfFontLoader] Failed to load $family from $assetPath: $e');
    }
  }
}

/// Status descriptor kept for UI compatibility.
class FontDownloadStatus {
  final String status;
  final double progress;
  final int bytesDownloaded;
  final int totalBytes;
  final String? errorMessage;

  const FontDownloadStatus({
    required this.status,
    required this.progress,
    this.bytesDownloaded = 0,
    this.totalBytes = 0,
    this.errorMessage,
  });

  bool get isInstalled => status == 'installed';
  bool get isDownloading => status == 'downloading' || status == 'extracting';
  bool get isFailed => status == 'failed';
  bool get isNotDownloaded => status == 'not_downloaded';
}
