import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/listening/domain/entities/moshaf.dart';
import 'package:furqan/features/tafsir_books/data/data_sources/tafsir_local_data_source.dart';
import 'package:furqan/features/tafsir_books/data/data_sources/tafsir_remote_data_source.dart';
import 'package:furqan/features/tafsir_books/data/repositories/tafsir_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Shamela tafsir catalogue URLs', () {
    test('maps ku_asani, ms_basmeh, and es_navoia to verified CDN filenames', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = TafsirRepositoryImpl(
        TafsirRemoteDataSource(),
        TafsirLocalDataSource(prefs),
      );
      final books = await repo.getAvailableBooks(userLocale: 'ar');
      final byId = {for (final b in books) b.id: b};

      expect(
        byId['ku_asani']?.downloadUrl,
        'https://cdn.alfurrqan.me/Tafaseer/ku_asan.json',
      );
      expect(
        byId['ms_basmeh']?.downloadUrl,
        'https://cdn.alfurrqan.me/Tafaseer/ms_basmeih.json',
      );
      expect(
        byId['es_navoia']?.downloadUrl,
        'https://cdn.alfurrqan.me/Tafaseer/es_navio.json',
      );
    });
  });

  group('TafsirRemoteDataSource atomic download', () {
    late HttpServer server;
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('furqan_tafsir_dl_test_');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        if (request.uri.path == '/ok.json') {
          const payload = '[{"sura":1,"aya":1,"text":"test"}]';
          request.response.statusCode = HttpStatus.ok;
          request.response.headers.contentLength = payload.length;
          request.response.write(payload);
        } else if (request.uri.path == '/empty.json') {
          request.response.statusCode = HttpStatus.ok;
          request.response.headers.contentLength = 0;
        } else {
          request.response.statusCode = HttpStatus.notFound;
        }
        await request.response.close();
      });
    });

    tearDown(() async {
      await server.close(force: true);
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('writes via temp file, renames atomically, and cleans up .tmp', () async {
      final targetPath = '${tempDir.path}/ku_asani.json';
      final progressValues = <double>[];

      await TafsirRemoteDataSource().downloadTafsirBook(
        'http://${server.address.address}:${server.port}/ok.json',
        targetPath,
        onProgress: progressValues.add,
      );

      expect(await File(targetPath).exists(), isTrue);
      expect(await File('$targetPath.tmp').exists(), isFalse);
      expect(await File(targetPath).readAsString(), contains('"sura":1'));
      expect(progressValues.isNotEmpty, isTrue);
      expect(progressValues.last, 1.0);
    });

    test('leaves no partial or empty file on 404 or empty response', () async {
      final missingPath = '${tempDir.path}/missing.json';
      await expectLater(
        () => TafsirRemoteDataSource().downloadTafsirBook(
          'http://${server.address.address}:${server.port}/404.json',
          missingPath,
        ),
        throwsException,
      );
      expect(await File(missingPath).exists(), isFalse);
      expect(await File('$missingPath.tmp').exists(), isFalse);

      final emptyPath = '${tempDir.path}/empty.json';
      await expectLater(
        () => TafsirRemoteDataSource().downloadTafsirBook(
          'http://${server.address.address}:${server.port}/empty.json',
          emptyPath,
        ),
        throwsException,
      );
      expect(await File(emptyPath).exists(), isFalse);
      expect(await File('$emptyPath.tmp').exists(), isFalse);
    });
  });

  group('Moshaf audio URL builder', () {
    test('normalizes missing trailing slash and guards unavailable surahs', () {
      const moshafNoSlash = Moshaf(
        id: 1,
        name: 'Murattal',
        nameAr: 'مرتل',
        server: 'https://server10.mp3quran.net/minsh',
        surahTotal: 2,
        moshafType: 1,
        availableSurahs: ['001', '114'],
      );

      expect(
        moshafNoSlash.getSurahAudioUrl(1),
        'https://server10.mp3quran.net/minsh/001.mp3',
      );
      expect(
        moshafNoSlash.getSurahAudioUrl(114),
        'https://server10.mp3quran.net/minsh/114.mp3',
      );
      expect(moshafNoSlash.getSurahAudioUrl(2), isNull);
    });
  });
}
