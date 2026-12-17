import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted font-size preference for Hadith reading screens.
class HadithFontPreferences {
  static const String _key = 'hadith_arabic_font_size';
  static const double defaultFontSize = 22.0;
  static const double minFontSize = 16.0;
  static const double maxFontSize = 32.0;

  static Future<double> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getDouble(_key);
    if (stored == null) return defaultFontSize;
    return stored.clamp(minFontSize, maxFontSize).toDouble();
  }

  static Future<double> save(double size) async {
    final clamped = size.clamp(minFontSize, maxFontSize).toDouble();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, clamped);
    return clamped;
  }
}

/// Structured short explanation / verification entry parsed from Dorar.net.
class HadithExplanation {
  final String text;
  final String? narrator;
  final String? muhaddith;
  final String? source;
  final String? ruling;
  final String? summary;

  const HadithExplanation({
    required this.text,
    this.narrator,
    this.muhaddith,
    this.source,
    this.ruling,
    this.summary,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'narrator': narrator,
    'muhaddith': muhaddith,
    'source': source,
    'ruling': ruling,
    'summary': summary,
  };

  factory HadithExplanation.fromJson(Map<String, dynamic> json) {
    return HadithExplanation(
      text: json['text'] as String? ?? '',
      narrator: json['narrator'] as String?,
      muhaddith: json['muhaddith'] as String?,
      source: json['source'] as String?,
      ruling: json['ruling'] as String?,
      summary: json['summary'] as String?,
    );
  }
}

/// Fetches and caches short Hadith explanations & grading from Durar as-Saniyyah.
class HadithExplanationService {
  // v1 entries were cached without verifying the match, so they are ignored
  // and removed.
  static const String _legacyCachePrefix = 'hadith_explanation_v1_';
  static const String _cachePrefix = 'hadith_explanation_v2_';
  final Dio _dio;

  HadithExplanationService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 12),
            ),
          );

  static final RegExp _diacritics = RegExp(
    r'[ؐ-ًؚ-ٰٟۖ-ۭـ]',
  );

  static List<String> _plainWords(String arabicText) {
    return arabicText
        .replaceAll(_diacritics, '')
        .replaceAll(RegExp(r'[^ء-ي\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  /// Normalises Arabic letters for comparison only (hamza/alef forms,
  /// alef maqsura, ta marbuta), so spelling variants still match.
  static String _normalizeWord(String word) => word
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp('[ؤئ]'), 'ء');

  static const Set<String> _isnadMarkers = {
    'حدثنا',
    'حدثني',
    'أخبرنا',
    'أخبرني',
    'أنبأنا',
    'سمعت',
    'عن',
  };

  /// Best-effort extraction of the matn (the hadith's text) without its
  /// chain of narration, so the search targets the wording that tells two
  /// narrations apart rather than a shared isnad.
  static String extractMatn(String arabicText) {
    // Prefer an explicitly quoted saying.
    final quoted = RegExp(r'[«"“]([^»"”]+)[»"”]').allMatches(arabicText);
    for (final m in quoted) {
      final words = _plainWords(m.group(1)!);
      if (words.length >= 4) return words.join(' ');
    }

    final words = _plainWords(arabicText);
    if (words.length < 8) return words.join(' ');

    // After "صلى الله عليه وسلم قال/يقول" the prophetic saying begins.
    for (var i = words.length - 3; i >= 0; i--) {
      if (words[i] == 'صلى' &&
          i + 3 < words.length &&
          words[i + 1] == 'الله' &&
          words[i + 2] == 'عليه' &&
          words[i + 3] == 'وسلم') {
        var start = i + 4;
        if (start < words.length &&
            const {'قال', 'يقول', 'فقال'}.contains(words[start])) {
          start++;
        }
        if (words.length - start >= 4) {
          return words.skip(start).join(' ');
        }
      }
    }

    // Otherwise skip past the last chain marker in the first part of the
    // text and the narrator name / "قال" that follows it.
    final searchLimit = (words.length * 0.6).floor();
    var lastMarker = -1;
    for (var i = 0; i < searchLimit; i++) {
      if (_isnadMarkers.contains(words[i])) lastMarker = i;
    }
    if (lastMarker >= 0) {
      var start = lastMarker + 1;
      final qala = words.indexOf('قال', start);
      if (qala != -1 && qala - start <= 6) {
        start = qala + 1;
      } else {
        start = (start + 2).clamp(0, words.length);
      }
      if (words.length - start >= 4) return words.skip(start).join(' ');
    }
    return words.join(' ');
  }

  /// Extracts a clean, diacritic-free Arabic search snippet (up to 7 words of
  /// the matn) suitable for querying Dorar.net.
  static String buildSearchQuery(String arabicText) {
    final words = extractMatn(arabicText)
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    return words.take(7).join(' ');
  }

  /// Fraction of the candidate's distinctive words that also appear in the
  /// original hadith text (0..1).
  static double matchScore(String originalArabic, String candidateText) {
    Set<String> distinct(String text) => _plainWords(text)
        .map(_normalizeWord)
        .where((w) => w.length >= 2)
        .toSet();
    final original = distinct(originalArabic);
    final candidate = distinct(candidateText);
    if (candidate.isEmpty || original.isEmpty) return 0;
    final shared = candidate.intersection(original).length;
    if (shared < (candidate.length < 4 ? candidate.length : 4)) return 0;
    return shared / candidate.length;
  }

  /// Minimum [matchScore] for a Dorar result to be shown as the grading of
  /// the requested hadith.
  static const double minMatchScore = 0.6;

  /// Returns the Dorar entry that verifiably refers to [originalArabic], or
  /// null when none of the results is a reliable match.
  static HadithExplanation? selectMatchingEntry(
    String originalArabic,
    List<HadithExplanation> entries,
  ) {
    HadithExplanation? best;
    var bestScore = 0.0;
    for (final entry in entries) {
      if (entry.ruling == null && entry.muhaddith == null) continue;
      final score = matchScore(originalArabic, entry.text);
      if (score >= minMatchScore && score > bestScore) {
        best = entry;
        bestScore = score;
      }
    }
    return best;
  }

  /// Parses the HTML snippet returned by `https://dorar.net/dorar_api.json`
  /// and returns its first graded entry.
  static HadithExplanation? parseDorarHtml(String html) {
    final entries = parseDorarEntries(html);
    return entries.isEmpty ? null : entries.first;
  }

  /// Parses every result in a Dorar HTML snippet. Entries without any
  /// grading information (e.g. a "no results" message) are dropped.
  static List<HadithExplanation> parseDorarEntries(String html) {
    if (html.trim().isEmpty) return const [];

    final plain = _stripHtml(html);
    if (plain.isEmpty) return const [];

    final results = <HadithExplanation>[];
    for (final rawEntry in plain.split('--------------')) {
      final entry = rawEntry.trim();
      if (entry.isEmpty) continue;

      String? extractField(String label) {
        final regex = RegExp('$label\\s*:\\s*([^\\n]+)');
        return regex.firstMatch(entry)?.group(1)?.trim();
      }

      final narrator = extractField('الراوي');
      final muhaddith = extractField('المحدث');
      final source = extractField('المصدر');
      final ruling =
          extractField('خلاصة حكم المحدث') ?? extractField('حكم المحدث');
      final summary =
          extractField('الشرح المختصر') ?? extractField('معنى الحديث');
      if (ruling == null && muhaddith == null) continue;

      final lines = entry
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      final mainText = (lines.isNotEmpty ? lines.first : entry)
          .replaceFirst(RegExp(r'^[\d٠-٩]+\s*-\s*'), '');

      results.add(
        HadithExplanation(
          text: mainText,
          narrator: narrator,
          muhaddith: muhaddith,
          source: source,
          ruling: ruling,
          summary: summary,
        ),
      );
    }
    return results;
  }

  static String _stripHtml(String html) {
    var s = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(div|p|li|tr)>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ');
    s = s
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&#39;', "'");
    final lines = s
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((line) => line.isNotEmpty);
    return lines.join('\n').trim();
  }

  Future<HadithExplanation?> fetchExplanation({
    required int bookId,
    required int hadithId,
    required String arabicText,
  }) async {
    final cacheKey = '$_cachePrefix${bookId}_$hadithId';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_legacyCachePrefix${bookId}_$hadithId');
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) {
      try {
        return HadithExplanation.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    final query = buildSearchQuery(arabicText);
    if (query.isEmpty) return null;

    final response = await _dio.get<dynamic>(
      'https://dorar.net/dorar_api.json',
      queryParameters: {'skey': query},
    );

    final data = response.data is String
        ? jsonDecode(response.data as String)
        : response.data;
    if (data is! Map<String, dynamic>) return null;
    final ahadith = data['ahadith'];
    if (ahadith is! Map<String, dynamic>) return null;
    final html = ahadith['result'] as String? ?? '';
    // Only show (and persist) a grading that verifiably belongs to this
    // hadith; otherwise the caller reports that no reliable match exists.
    final parsed = selectMatchingEntry(arabicText, parseDorarEntries(html));
    if (parsed != null) {
      await prefs.setString(cacheKey, jsonEncode(parsed.toJson()));
    }
    return parsed;
  }
}
