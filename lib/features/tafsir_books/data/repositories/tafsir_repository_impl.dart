import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../domain/entities/tafsir_book.dart';
import '../../domain/repositories/tafsir_repository.dart';
import '../data_sources/tafsir_remote_data_source.dart';
import '../data_sources/tafsir_local_data_source.dart';

// ---------------------------------------------------------------------------
// Helper: define a raw book record (no sorting yet)
// ---------------------------------------------------------------------------
class _BookDef {
  const _BookDef({
    required this.id,
    required this.lang,
    required this.rank,
    this.urlOverride,
  });

  final String id;

  /// BCP-47 language code, e.g. 'ar', 'en', 'fr'.
  final String lang;

  /// Lower = appears first when competing books share the same language.
  final int rank;

  /// Override the CDN filename when it differs from [id].
  final String? urlOverride;

  TafsirBook toBook() {
    final base = 'tafsir_book_$id';
    final filename = urlOverride ?? id;
    return TafsirBook(
      id: id,
      // Store the raw key — `.tr()` is called in the widget layer.
      title: '${base}_title',
      description: '${base}_desc',
      author: '${base}_author',
      downloadUrl: 'https://cdn.alfurrqan.me/Tafaseer/$filename.json',
      languageCode: lang,
      popularityRank: rank,
      titleKey: '${base}_title',
      descriptionKey: '${base}_desc',
      authorKey: '${base}_author',
    );
  }
}

// ---------------------------------------------------------------------------
// Master catalogue — 40 entries, sorted by language then popularity at runtime
// ---------------------------------------------------------------------------
const List<_BookDef> _catalogue = [
  // ── Arabic ──────────────────────────────────────────────────────────────
  _BookDef(id: 'tabary', lang: 'ar', rank: 1),
  _BookDef(id: 'katheer', lang: 'ar', rank: 2),
  _BookDef(id: 'qortoby', lang: 'ar', rank: 3),
  _BookDef(id: 'sa3dy', lang: 'ar', rank: 4),
  _BookDef(id: 'baghawy', lang: 'ar', rank: 5),
  _BookDef(id: 'tanweer', lang: 'ar', rank: 6),
  _BookDef(id: 'waseet', lang: 'ar', rank: 7),
  _BookDef(id: 'ar_muyassar', lang: 'ar', rank: 8),
  _BookDef(id: 'ar_ma3any', lang: 'ar', rank: 9),
  _BookDef(id: 'e3rab', lang: 'ar', rank: 10),

  // ── English ─────────────────────────────────────────────────────────────
  _BookDef(id: 'en_sahih', lang: 'en', rank: 1),

  // ── Urdu ────────────────────────────────────────────────────────────────
  _BookDef(id: 'ur_jalandhry', lang: 'ur', rank: 1),

  // ── French ──────────────────────────────────────────────────────────────
  _BookDef(id: 'fr_hamidullah', lang: 'fr', rank: 1),

  // ── German ──────────────────────────────────────────────────────────────
  _BookDef(id: 'de_bubenheim', lang: 'de', rank: 1),

  // ── Spanish ─────────────────────────────────────────────────────────────
  // ID kept as 'es_navoia' per spec; actual CDN file is es_navio.json
  _BookDef(id: 'es_navoia', lang: 'es', rank: 1, urlOverride: 'es_navio'),

  // ── Russian ─────────────────────────────────────────────────────────────
  _BookDef(id: 'ru_kuliev', lang: 'ru', rank: 1),
  _BookDef(id: 'russian', lang: 'ru', rank: 2),

  // ── Indonesian / Malay ──────────────────────────────────────────────────
  _BookDef(id: 'id_indonesian', lang: 'id', rank: 1),
  _BookDef(id: 'indonesian', lang: 'id', rank: 2),
  _BookDef(id: 'ms_basmeh', lang: 'ms', rank: 1, urlOverride: 'ms_basmeih'),

  // ── Bengali ─────────────────────────────────────────────────────────────
  _BookDef(id: 'bn_bengali', lang: 'bn', rank: 1),

  // ── Turkish ─────────────────────────────────────────────────────────────
  _BookDef(id: 'tr_diyanet', lang: 'tr', rank: 1),

  // ── Italian ─────────────────────────────────────────────────────────────
  _BookDef(id: 'it_piccardo', lang: 'it', rank: 1),

  // ── Bosnian ─────────────────────────────────────────────────────────────
  _BookDef(id: 'bs_korkut', lang: 'bs', rank: 1),

  // ── Dutch ───────────────────────────────────────────────────────────────
  _BookDef(id: 'nl_siregar', lang: 'nl', rank: 1),

  // ── Portuguese ──────────────────────────────────────────────────────────
  _BookDef(id: 'pt_elhayek', lang: 'pt', rank: 1),

  // ── Swedish ─────────────────────────────────────────────────────────────
  _BookDef(id: 'sv_bernstrom', lang: 'sv', rank: 1),

  // ── Kurdish ─────────────────────────────────────────────────────────────
  // ID kept as 'ku_asani' for existing localization keys; CDN file is ku_asan.json
  _BookDef(id: 'ku_asani', lang: 'ku', rank: 1, urlOverride: 'ku_asan'),

  // ── Albanian ────────────────────────────────────────────────────────────
  _BookDef(id: 'sq_nahi', lang: 'sq', rank: 1),

  // ── Uzbek ───────────────────────────────────────────────────────────────
  _BookDef(id: 'uz_sodik', lang: 'uz', rank: 1),

  // ── Somali──────────────────────────────────────────────────────────────
  _BookDef(id: 'so_abduh', lang: 'so', rank: 1),

  // ── Hausa ───────────────────────────────────────────────────────────────
  _BookDef(id: 'ha_gumi', lang: 'ha', rank: 1),

  // ── Swahili ─────────────────────────────────────────────────────────────
  _BookDef(id: 'sw_barwani', lang: 'sw', rank: 1),

  // ── Tajik ───────────────────────────────────────────────────────────────
  _BookDef(id: 'pr_tajik', lang: 'tg', rank: 1),

  // ── Malayalam ───────────────────────────────────────────────────────────
  _BookDef(id: 'ml_abdulhameed', lang: 'ml', rank: 1),

  // ── Tamil ───────────────────────────────────────────────────────────────
  _BookDef(id: 'ta_tamil', lang: 'ta', rank: 1),

  // ── Chinese ─────────────────────────────────────────────────────────────
  _BookDef(id: 'zh_jian', lang: 'zh', rank: 1),

  // ── Thai ────────────────────────────────────────────────────────────────
  _BookDef(id: 'th_thai', lang: 'th', rank: 1),
];

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------
class TafsirRepositoryImpl implements TafsirRepository {
  final TafsirRemoteDataSource remoteDataSource;
  final TafsirLocalDataSource localDataSource;

  TafsirRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<List<TafsirBook>> getAvailableBooks({String userLocale = 'ar'}) async {
    // 1. Build raw book objects from the catalogue
    final books = _catalogue.map((def) => def.toBook()).toList();

    // 2. Sort: user's language first (by popularityRank), then all other
    //    languages sorted alphabetically by language code (then by rank).
    books.sort((a, b) {
      final aIsUser = a.languageCode == userLocale;
      final bIsUser = b.languageCode == userLocale;

      if (aIsUser && !bIsUser) return -1;
      if (!aIsUser && bIsUser) return 1;

      // Same bucket — sort by language code alphabetically, then by rank
      final langCmp = a.languageCode.compareTo(b.languageCode);
      if (langCmp != 0) return langCmp;
      return a.popularityRank.compareTo(b.popularityRank);
    });

    return books;
  }

  @override
  Future<bool> isBookDownloaded(String bookId) async {
    return await localDataSource.isBookDownloaded(bookId);
  }

  @override
  Future<void> downloadBook(
    TafsirBook book, {
    void Function(double)? onProgress,
  }) async {
    await localDataSource.ensureDirectoryExists();
    final localPath = await localDataSource.getBookPath(book.id);
    await remoteDataSource.downloadTafsirBook(
      book.downloadUrl,
      localPath,
      onProgress: onProgress,
    );
  }

  @override
  Future<List<dynamic>> getTafsirForSurah(
    String bookId,
    int surahNumber,
  ) async {
    final filepath = await localDataSource.getBookPath(bookId);
    final file = File(filepath);

    if (!await file.exists()) {
      throw Exception('Book not downloaded');
    }

    final jsonString = await file.readAsString();
    final fullTafsirList = await compute(_parseJsonInBackground, jsonString);

    final results = fullTafsirList.where((item) {
      if (item is Map) {
        final sura = item['sura'] ?? item['surah'] ?? item['chapter'];
        return sura == surahNumber || sura.toString() == surahNumber.toString();
      }
      return false;
    }).toList();

    results.sort((a, b) {
      if (a is Map && b is Map) {
        final aId = a['aya'] ?? a['ayah'] ?? a['verse'] ?? 0;
        final bId = b['aya'] ?? b['ayah'] ?? b['verse'] ?? 0;
        if (aId is int && bId is int) return aId.compareTo(bId);
        if (aId is String && bId is String) {
          return (int.tryParse(aId) ?? 0).compareTo(int.tryParse(bId) ?? 0);
        }
      }
      return 0;
    });

    return results;
  }

  @override
  Future<void> deleteBook(String bookId) async {
    final filepath = await localDataSource.getBookPath(bookId);
    final file = File(filepath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}

// Top-level isolate function
List<dynamic> _parseJsonInBackground(String jsonString) {
  try {
    final decoded = jsonDecode(jsonString);
    if (decoded is List) return decoded;
    if (decoded is Map && decoded.containsKey('data')) {
      return decoded['data'] as List<dynamic>;
    }
    if (decoded is Map) {
      final list = <dynamic>[];
      decoded.forEach((key, value) => list.add({'key': key, 'value': value}));
      return list;
    }
    return [decoded];
  } catch (e) {
    throw Exception('Failed to decode JSON: $e');
  }
}
