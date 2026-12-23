import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class WarshAyah {
  final int numberInSurah;
  final String text;

  const WarshAyah({required this.numberInSurah, required this.text});

  Map<String, dynamic> toJson() => {
    'numberInSurah': numberInSurah,
    'text': text,
  };

  factory WarshAyah.fromJson(Map<String, dynamic> json) {
    return WarshAyah(
      numberInSurah: (json['numberInSurah'] as num).toInt(),
      text: json['text'] as String? ?? '',
    );
  }
}

/// On-demand Warsh 'an Nafi' Quran text loader with local JSON caching.
/// Keeps Quraan.db as the sole bundled Quran database while supporting Warsh.
class WarshEditionService {
  final Dio _dio;

  WarshEditionService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  static List<WarshAyah> parseApiResponse(Map<String, dynamic> payload) {
    final data = payload['data'];
    if (data is! Map<String, dynamic>) return const [];
    final ayahs = data['ayahs'];
    if (ayahs is! List) return const [];
    return ayahs
        .whereType<Map<String, dynamic>>()
        .map(WarshAyah.fromJson)
        .toList();
  }

  Future<File> _cacheFile(int surahNumber) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(path.join(dir.path, 'warsh_cache'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File(path.join(folder.path, 'surah_$surahNumber.json'));
  }

  Future<List<WarshAyah>> loadSurah(int surahNumber) async {
    final file = await _cacheFile(surahNumber);
    if (await file.exists()) {
      try {
        final raw = await file.readAsString();
        final decoded = jsonDecode(raw) as List<dynamic>;
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(WarshAyah.fromJson)
            .toList();
      } catch (_) {}
    }

    final response = await _dio.get<dynamic>(
      'https://api.alquran.cloud/v1/surah/$surahNumber/quran-warsh',
    );
    final payload = response.data is String
        ? jsonDecode(response.data as String) as Map<String, dynamic>
        : response.data as Map<String, dynamic>;
    final ayahs = parseApiResponse(payload);

    if (ayahs.isNotEmpty) {
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(
        jsonEncode(ayahs.map((a) => a.toJson()).toList()),
        flush: true,
      );
      await tmp.rename(file.path);
    }

    return ayahs;
  }
}
