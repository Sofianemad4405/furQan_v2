import 'dart:developer';
import 'package:furqan/core/utils/arabic_normalizer.dart';
import 'package:furqan/features/hadith/data/database/hadith_database.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/chapter_model.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';
import 'package:sqflite/sqflite.dart';

/// Data Access Object for Hadith database queries
class HadithDao {
  final HadithDatabase _db;

  HadithDao({HadithDatabase? database})
    : _db = database ?? HadithDatabase.instance;

  /// Get database instance
  Future<Database> get database => _db.database;

  // ============================================================
  // BOOKS QUERIES
  // ============================================================

  /// Get all books/collections
  Future<List<BookModel>> getAllBooks() async {
    List<BookModel> books = [];
    try {
      final db = await database;
      final result = await db.query('books', orderBy: 'id ASC');
      books = result.map((map) => BookModel.fromMap(map)).toList();
    } catch (e) {
      log('Error getting books: $e');
    }

    if (books.isEmpty) {
      books = const [
        BookModel(
          id: 1,
          name: "bukhari",
          titleAr: "صحيح البخاري",
          titleEn: "Sahih al-Bukhari",
          authorAr: "الإمام محمد بن إسماعيل البخاري",
          authorEn: "Imam Muhammad ibn Ismail al-Bukhari",
          hadithCount: 7277,
        ),
        BookModel(
          id: 2,
          name: "muslim",
          titleAr: "صحيح مسلم",
          titleEn: "Sahih Muslim",
          authorAr: "الإمام مسلم بن الحجاج القشيري النيسابوري",
          authorEn: "Imam Muslim ibn al-Hajjaj al-Naysaburi",
          hadithCount: 7459,
        ),
        BookModel(
          id: 3,
          name: "nasai",
          titleAr: "سنن النسائي",
          titleEn: "Sunan al-Nasa'i",
          authorAr: "الإمام أبو عبد الرحمن أحمد بن شعيب النسائي",
          authorEn: "Imam Ahmad ibn Shu'ayb al-Nasa'i",
          hadithCount: 5768,
        ),
        BookModel(
          id: 4,
          name: "abudawud",
          titleAr: "سنن أبي داود",
          titleEn: "Sunan Abi Dawud",
          authorAr: "الإمام سليمان بن الأشعث أبو داود السجستاني",
          authorEn: "Imam Sulayman ibn al-Ash'ath Abu Dawud al-Sijistani",
          hadithCount: 5276,
        ),
        BookModel(
          id: 5,
          name: "tirmidhi",
          titleAr: "جامع الترمذي",
          titleEn: "Jami' al-Tirmidhi",
          authorAr: "الإمام أبو عيسى محمد بن عيسى الترمذي",
          authorEn: "Imam Abu Isa Muhammad ibn Isa al-Tirmidhi",
          hadithCount: 4053,
        ),
        BookModel(
          id: 6,
          name: "ibnmajah",
          titleAr: "سنن ابن ماجه",
          titleEn: "Sunan Ibn Majah",
          authorAr: "الإمام محمد بن يزيد بن ماجه القزويني",
          authorEn: "Imam Muhammad ibn Yazid Ibn Majah al-Qazwini",
          hadithCount: 4345,
        ),
        BookModel(
          id: 7,
          name: "malik",
          titleAr: "موطأ مالك",
          titleEn: "Muwatta Malik",
          authorAr: "الإمام مالك بن أنس",
          authorEn: "Imam Malik ibn Anas",
          hadithCount: 1985,
        ),
        BookModel(
          id: 8,
          name: "ahmed",
          titleAr: "مسند الإمام أحمد بن حنبل",
          titleEn: "Musnad Ahmad ibn Hanbal",
          authorAr: "الإمام أحمد بن حنبل",
          authorEn: "Imam Ahmad ibn Hanbal",
          hadithCount: 1374,
        ),
        BookModel(
          id: 9,
          name: "darimi",
          titleAr: "سنن الدارمي",
          titleEn: "Sunan al-Darimi",
          authorAr: "الإمام أبو محمد عبد الرحمن بن عبد الله بن الدارمي",
          authorEn:
              "Imam Abu Muhammad Abd al-Rahman ibn Abd Allah ibn al-Darimi",
          hadithCount: 3406,
        ),
      ];
    }

    // Temporary hide: remove Nawawi from visible Ahadith book lists.
    // Keep data and dependencies intact; only filter from UI-facing queries.
    return books
        .where(
          (book) =>
              !book.name.toLowerCase().contains('nawawi') &&
              !book.titleAr.contains('النووية') &&
              !book.titleAr.contains('نووي') &&
              !book.titleEn.toLowerCase().contains('nawawi'),
        )
        .toList();
  }

  /// Get a single book by ID
  Future<BookModel?> getBookById(int id) async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return BookModel.fromMap(result.first);
  }

  /// Get book by name (e.g., 'bukhari')
  Future<BookModel?> getBookByName(String name) async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'name = ?',
      whereArgs: [name.toLowerCase()],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return BookModel.fromMap(result.first);
  }

  // ============================================================
  // CHAPTERS QUERIES
  // ============================================================

  /// Get all chapters for a book
  Future<List<ChapterModel>> getChaptersByBookId(int bookId) async {
    final db = await database;
    final result = await db.query(
      'chapters',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'chapter_id ASC',
    );
    return result.map((map) => ChapterModel.fromMap(map)).toList();
  }

  /// Get a single chapter
  Future<ChapterModel?> getChapterById(int id) async {
    final db = await database;
    final result = await db.query(
      'chapters',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return ChapterModel.fromMap(result.first);
  }

  /// Get chapters with pagination
  Future<List<ChapterModel>> getChaptersPaginated({
    required int bookId,
    required int limit,
    required int offset,
  }) async {
    final db = await database;
    final result = await db.query(
      'chapters',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'chapter_id ASC',
      limit: limit,
      offset: offset,
    );
    return result.map((map) => ChapterModel.fromMap(map)).toList();
  }

  // ============================================================
  // HADITHS QUERIES
  // ============================================================

  /// Get all hadiths for a chapter
  Future<List<HadithModel>> getHadithsByChapterId({
    required int bookId,
    required int chapterId,
  }) async {
    final db = await database;
    final result = await db.query(
      'hadiths',
      where: 'book_id = ? AND chapter_id = ?',
      whereArgs: [bookId, chapterId],
      orderBy: 'hadith_id ASC',
    );
    return result.map((map) => HadithModel.fromMap(map)).toList();
  }

  /// Get hadiths with pagination
  Future<List<HadithModel>> getHadithsPaginated({
    required int bookId,
    int? chapterId,
    required int limit,
    required int offset,
  }) async {
    final db = await database;

    String where = 'book_id = ?';
    List<dynamic> whereArgs = [bookId];

    if (chapterId != null) {
      where += ' AND chapter_id = ?';
      whereArgs.add(chapterId);
    }

    final result = await db.query(
      'hadiths',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'hadith_id ASC',
      limit: limit,
      offset: offset,
    );
    return result.map((map) => HadithModel.fromMap(map)).toList();
  }

  /// Get a single hadith by ID
  Future<HadithModel?> getHadithById(int id) async {
    final db = await database;
    final result = await db.query(
      'hadiths',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return HadithModel.fromMap(result.first);
  }

  /// Get hadith by number in book
  Future<HadithModel?> getHadithByNumber({
    required int bookId,
    required int hadithNumber,
  }) async {
    final db = await database;
    final result = await db.query(
      'hadiths',
      where: 'book_id = ? AND hadith_id = ?',
      whereArgs: [bookId, hadithNumber],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return HadithModel.fromMap(result.first);
  }

  /// Get total hadith count for a book
  Future<int> getHadithCount(int bookId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM hadiths WHERE book_id = ?',
      [bookId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get hadith count for a chapter
  Future<int> getHadithCountByChapter({
    required int bookId,
    required int chapterId,
  }) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM hadiths WHERE book_id = ? AND chapter_id = ?',
      [bookId, chapterId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============================================================
  // SEARCH QUERIES
  // ============================================================

  /// Search hadiths using LIKE-based search
  Future<List<HadithModel>> searchHadiths({
    required String query,
    int? bookId,
    int limit = 50,
    int offset = 0,
  }) async {
    if (query.trim().isEmpty) return [];

    final db = await database;
    final trimmedQuery = query.trim();

    // Normalize query based on language
    final isArabic = ArabicNormalizer.containsArabic(trimmedQuery);
    final normalizedQuery = isArabic
        ? ArabicNormalizer.normalize(trimmedQuery)
        : trimmedQuery.toLowerCase();

    final searchPattern = '%$normalizedQuery%';

    log(
      '🔍 [HadithDao] Searching for: $trimmedQuery (normalized: $normalizedQuery)',
    );

    String where;
    if (isArabic) {
      where = 'arabic_normalized LIKE ?';
    } else {
      where =
          '(text_en_normalized LIKE ? OR narrator_en LIKE ?)'; // narrator_en might not be normalized yet but we can search it
    }

    List<dynamic> whereArgs = [searchPattern];
    if (!isArabic) whereArgs.add(searchPattern); // for narrator_en

    if (bookId != null) {
      where = 'book_id = ? AND ($where)';
      whereArgs = [bookId, ...whereArgs];
    }

    final result = await db.query(
      'hadiths',
      where: where,
      whereArgs: whereArgs,
      limit: limit,
      offset: offset,
    );

    log('🔍 [HadithDao] Found ${result.length} results');
    return result.map((map) => HadithModel.fromMap(map)).toList();
  }

  /// Get search results count
  Future<int> getSearchResultCount({required String query, int? bookId}) async {
    if (query.trim().isEmpty) return 0;

    final db = await database;
    final trimmedQuery = query.trim();
    final isArabic = ArabicNormalizer.containsArabic(trimmedQuery);
    final normalizedQuery = isArabic
        ? ArabicNormalizer.normalize(trimmedQuery)
        : trimmedQuery.toLowerCase();

    final searchPattern = '%$normalizedQuery%';

    String sql;
    List<dynamic> args;

    String whereClause = isArabic
        ? 'arabic_normalized LIKE ?'
        : '(text_en_normalized LIKE ? OR narrator_en LIKE ?)';

    if (bookId != null) {
      sql = 'SELECT COUNT(*) FROM hadiths WHERE book_id = ? AND ($whereClause)';
      args = [bookId, searchPattern];
      if (!isArabic) args.add(searchPattern);
    } else {
      sql = 'SELECT COUNT(*) FROM hadiths WHERE $whereClause';
      args = [searchPattern];
      if (!isArabic) args.add(searchPattern);
    }

    final result = await db.rawQuery(sql, args);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============================================================
  // RANDOM HADITH
  // ============================================================

  /// Get a random hadith
  Future<HadithModel?> getRandomHadith({int? bookId}) async {
    final db = await database;

    String sql;
    List<dynamic> args = [];

    if (bookId != null) {
      sql = 'SELECT * FROM hadiths WHERE book_id = ? ORDER BY RANDOM() LIMIT 1';
      args = [bookId];
    } else {
      sql = 'SELECT * FROM hadiths ORDER BY RANDOM() LIMIT 1';
    }

    final result = await db.rawQuery(sql, args);
    if (result.isEmpty) return null;
    return HadithModel.fromMap(result.first);
  }
}
