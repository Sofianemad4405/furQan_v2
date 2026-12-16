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
  static const String _cachePrefix = 'hadith_explanation_v1_';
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

  /// Extracts a clean, diacritic-free Arabic search snippet (up to 7 words)
  /// suitable for querying Dorar.net.
  static String buildSearchQuery(String arabicText) {
    final noDiacritics = arabicText.replaceAll(
      RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'),
      '',
    );
    final cleaned = noDiacritics
        .replaceAll(RegExp(r'[^\u0621-\u064A\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final words = cleaned.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    // Skip very common chain-of-narration openings if the text is long enough.
    final start = words.length > 14 ? 4 : 0;
    final slice = words.skip(start).take(7).join(' ');
    return slice.isEmpty ? words.take(7).join(' ') : slice;
  }

  /// Parses the HTML snippet returned by `https://dorar.net/dorar_api.json`.
  static HadithExplanation? parseDorarHtml(String html) {
    if (html.trim().isEmpty) return null;

    final plain = _stripHtml(html);
    if (plain.isEmpty) return null;

    final firstEntry = plain.split('--------------').first.trim();
    if (firstEntry.isEmpty) return null;

    String? extractField(String label) {
      final regex = RegExp('$label\\s*:\\s*([^\\n]+)');
      final match = regex.firstMatch(firstEntry);
      return match?.group(1)?.trim();
    }

    final narrator = extractField('الراوي');
    final muhaddith = extractField('المحدث');
    final source = extractField('المصدر');
    final ruling =
        extractField('خلاصة حكم المحدث') ?? extractField('حكم المحدث');
    final summary = extractField('الشرح المختصر') ?? extractField('معنى الحديث');

    final lines = firstEntry
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final mainText = lines.isNotEmpty ? lines.first : firstEntry;

    return HadithExplanation(
      text: mainText,
      narrator: narrator,
      muhaddith: muhaddith,
      source: source,
      ruling: ruling,
      summary: summary,
    );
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
    final parsed = parseDorarHtml(html);
    if (parsed != null) {
      await prefs.setString(cacheKey, jsonEncode(parsed.toJson()));
    }
    return parsed;
  }
}
