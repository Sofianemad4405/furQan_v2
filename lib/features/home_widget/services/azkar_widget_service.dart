import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/features/home_widget/presentation/glassy_azkar_home_widget.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path_helper;

/// Service to handle Azkar widget logic.
/// Displays ONLY the user's bookmarked (saved) azkar from the local SQLite DB.
class AzkarWidgetService {
  static const _androidWidgetName = 'AzkarWidgetProvider';
  static const _iOSWidgetName = 'AzkarWidget';
  static const _imageKey = 'azkar_widget_image';

  // Storage keys
  static const _keyCurrentIndex = 'azkar_widget_index';
  static const _keyCurrentCount = 'azkar_widget_count';
  static const _keyAzkarList = 'azkar_widget_list_cache';

  // ────────────────────────────────────────────────────────
  // Background entry point – called by the native widget
  // ────────────────────────────────────────────────────────

  /// Background task entry point
  @pragma('vm:entry-point')
  static Future<void> backgroundCallback(Uri? uri) async {
    log(
      '🔔 AzkarWidget Background Task received: ${uri?.toString() ?? "null"}',
    );
    try {
      final host = uri?.host ?? '';
      if (host == 'increment') {
        log('📊 Processing INCREMENT action');
        await _incrementCounter();
      } else if (host == 'next') {
        log('⏭️ Processing NEXT action');
        await _nextAzkar();
      } else if (host == 'update') {
        log('🔄 Processing UPDATE action');
        await updateWidget();
      } else {
        log('⚠️ Unknown action: $host — falling back to full update');
        await updateWidget();
      }
    } catch (e, stackTrace) {
      log('❌ Background callback error: $e\n$stackTrace');
    }
  }

  // ────────────────────────────────────────────────────────
  // Public API
  // ────────────────────────────────────────────────────────

  /// Reload bookmarks from DB, reset index/count, then render.
  static Future<void> updateWidget() async {
    try {
      // Always re-fetch the bookmarked list so the widget stays in sync.
      await _refreshBookmarkedList();

      final widget = await _buildWidgetState();

      await HomeWidget.renderFlutterWidget(
        widget,
        key: _imageKey,
        logicalSize: const Size(380, 200),
        pixelRatio: 3.0,
      );

      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );

      log('✅ Azkar widget updated');
    } catch (e) {
      log('❌ Failed to update Azkar widget: $e');
    }
  }

  // ────────────────────────────────────────────────────────
  // Private helpers
  // ────────────────────────────────────────────────────────

  /// Fetch bookmarked zekr IDs from the local SQLite DB and cache as JSON.
  static Future<void> _refreshBookmarkedList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isArabic = (prefs.getString('locale') ?? 'en') == 'ar';
      final locale = isArabic ? 'ar' : 'en';

      // 1. Get favourite IDs from SQL
      final favoriteIds = await _getFavoriteIds();
      if (favoriteIds.isEmpty) {
        // No bookmarks — clear cache so the empty state is shown
        await prefs.remove(_keyAzkarList);
        await prefs.setInt(_keyCurrentIndex, 0);
        await prefs.setInt(_keyCurrentCount, 0);
        log('ℹ️ No bookmarked azkar found');
        return;
      }

      // 2. Load all azkar from assets and filter by favourite IDs
      final allAzkar = await _loadAllAzkarFromAssets(locale);
      final bookmarked = allAzkar
          .where((item) => favoriteIds.contains(item['id'] as int))
          .toList();

      if (bookmarked.isEmpty) {
        await prefs.remove(_keyAzkarList);
        await prefs.setInt(_keyCurrentIndex, 0);
        await prefs.setInt(_keyCurrentCount, 0);
        log('ℹ️ Bookmarked IDs found but no matching azkar items');
        return;
      }

      // 3. Cache the bookmarked list; keep index in bounds
      await prefs.setString(_keyAzkarList, json.encode(bookmarked));

      int index = prefs.getInt(_keyCurrentIndex) ?? 0;
      if (index >= bookmarked.length) {
        index = 0;
        await prefs.setInt(_keyCurrentIndex, 0);
        await prefs.setInt(_keyCurrentCount, 0);
      }

      log('✅ Cached ${bookmarked.length} bookmarked azkar items');
    } catch (e, st) {
      log('❌ _refreshBookmarkedList failed: $e\n$st');
    }
  }

  /// Increment the tasbeeh counter for the current zekr.
  static Future<void> _incrementCounter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int currentCount = prefs.getInt(_keyCurrentCount) ?? 0;

      final String? jsonList = prefs.getString(_keyAzkarList);
      if (jsonList == null) {
        log('⚠️ No cached list, reloading widget');
        await updateWidget();
        return;
      }

      int index = prefs.getInt(_keyCurrentIndex) ?? 0;
      final List<dynamic> list = json.decode(jsonList);
      if (list.isEmpty) {
        log('⚠️ Azkar list is empty');
        return;
      }

      if (index >= list.length) index = 0;
      final item = list[index];
      final int target = (item['target'] as int?) ?? 1;

      if (currentCount < target) {
        currentCount++;
        log('➕ Counter: $currentCount/$target');
      } else {
        // Cycle back to 1 after reaching target (not 0, so user sees progress)
        currentCount = 1;
        log('🔄 Counter cycled back to 1 (was at target $target)');
      }

      await prefs.setInt(_keyCurrentCount, currentCount);
      await _renderAndPush();
    } catch (e, st) {
      log('❌ _incrementCounter error: $e\n$st');
    }
  }

  /// Move to the next bookmarked zekr (circular).
  static Future<void> _nextAzkar() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Always refresh list so newly added/removed bookmarks are reflected
      await _refreshBookmarkedList();

      final String? jsonList = prefs.getString(_keyAzkarList);
      if (jsonList == null) {
        log('⚠️ No bookmarks available for next action');
        await _renderAndPush();
        return;
      }

      final List<dynamic> list = json.decode(jsonList);
      if (list.isEmpty) {
        log('⚠️ Azkar list is empty');
        await _renderAndPush();
        return;
      }

      int index = prefs.getInt(_keyCurrentIndex) ?? 0;
      final int oldIndex = index;
      index = (index + 1) % list.length; // Circular navigation

      await prefs.setInt(_keyCurrentIndex, index);
      await prefs.setInt(_keyCurrentCount, 0); // Reset counter for new zekr

      log(
        '⏭️ Moved from zekr[$oldIndex] → zekr[$index] (total: ${list.length})',
      );
      await _renderAndPush();
    } catch (e, st) {
      log('❌ _nextAzkar error: $e\n$st');
    }
  }

  /// Re-render the widget from the current cached state and push to home screen.
  static Future<void> _renderAndPush() async {
    try {
      final widget = await _buildWidgetState();
      await HomeWidget.renderFlutterWidget(
        widget,
        key: _imageKey,
        logicalSize: const Size(380, 200),
        pixelRatio: 3.0,
      );
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );
    } catch (e) {
      log('❌ _renderAndPush failed: $e');
    }
  }

  /// Build the Flutter widget from the current state in SharedPreferences.
  static Future<Widget> _buildWidgetState() async {
    final prefs = await SharedPreferences.getInstance();
    final isArabic = (prefs.getString('locale') ?? 'en') == 'ar';

    final String? jsonList = prefs.getString(_keyAzkarList);
    if (jsonList == null) {
      // No bookmarks → show empty state
      return GlassyAzkarHomeWidget(
        data: AzkarWidgetData(
          categoryTitle: isArabic ? 'أذكاري المحفوظة' : 'Saved Azkar',
          text: isArabic
              ? 'لم تحفظ أي ذكر بعد.\nأضف أذكاراً من القائمة المفضلة.'
              : 'No saved azkar yet.\nBookmark a zekr from the app.',
          count: 0,
          target: 1,
          isArabic: isArabic,
        ),
      );
    }

    final List<dynamic> list = json.decode(jsonList);
    if (list.isEmpty) {
      return GlassyAzkarHomeWidget(
        data: AzkarWidgetData(
          categoryTitle: isArabic ? 'أذكاري المحفوظة' : 'Saved Azkar',
          text: isArabic
              ? 'لم تحفظ أي ذكر بعد.\nأضف أذكاراً من القائمة المفضلة.'
              : 'No saved azkar yet.\nBookmark a zekr from the app.',
          count: 0,
          target: 1,
          isArabic: isArabic,
        ),
      );
    }

    int index = prefs.getInt(_keyCurrentIndex) ?? 0;
    if (index >= list.length) {
      index = 0;
      await prefs.setInt(_keyCurrentIndex, 0);
    }

    final item = list[index];
    final int currentCount = prefs.getInt(_keyCurrentCount) ?? 0;

    return GlassyAzkarHomeWidget(
      data: AzkarWidgetData(
        categoryTitle: isArabic ? 'أذكاري المحفوظة' : 'Saved Azkar',
        text: (item['text'] as String?) ?? '',
        translation: isArabic ? null : (item['translation'] as String?),
        count: currentCount,
        target: (item['target'] as int?) ?? 1,
        isArabic: isArabic,
      ),
    );
  }

  // ────────────────────────────────────────────────────────
  // SQLite helpers — read-only, no DI needed
  // ────────────────────────────────────────────────────────

  /// Opens the same DB that AzkarDatabaseHelper uses and returns favourite IDs.
  static Future<List<int>> _getFavoriteIds() async {
    try {
      final dbPath = await getDatabasesPath();
      final fullPath = path_helper.join(dbPath, 'azkar_user_data.db');
      final db = await openDatabase(fullPath, readOnly: true);
      final result = await db.query('azkar_favorites');
      await db.close();
      return result.map((row) => row['zekr_id'] as int).toList();
    } catch (e) {
      log('⚠️ Could not read azkar_favorites from DB: $e');
      return [];
    }
  }

  // ────────────────────────────────────────────────────────
  // Asset loader – loads all categories and flattens azkar
  // ────────────────────────────────────────────────────────

  /// Loads all azkar from both Arabic and English asset files and merges them.
  static Future<List<Map<String, dynamic>>> _loadAllAzkarFromAssets(
    String locale,
  ) async {
    try {
      final String jsonStringAr = await rootBundle.loadString(
        'assets/quran/ar_azkar.json',
      );
      final jsonAr = json.decode(jsonStringAr);
      final List listAr = jsonAr['العربية'] as List;

      final String jsonStringEn = await rootBundle.loadString(
        'assets/quran/en_azkar.json',
      );
      final jsonEn = json.decode(jsonStringEn);
      final List listEn = jsonEn['English'] as List;

      // Build a flat map of id → translation from English
      final Map<int, String> translationMap = {};
      for (final cat in listEn) {
        final azkarList = cat['AZKAR'] as List? ?? [];
        for (final item in azkarList) {
          final id = item['ID'] as int?;
          final translation = item['TRANSLATED_TEXT'] as String? ?? '';
          if (id != null) translationMap[id] = translation;
        }
      }

      // Flatten all Arabic azkar, enriched with translations
      final List<Map<String, dynamic>> results = [];
      for (final cat in listAr) {
        final azkarList = cat['AZKAR'] as List? ?? [];
        for (final item in azkarList) {
          final int? id = item['ID'] as int?;
          final String text = item['ARABIC_TEXT'] as String? ?? '';
          final int repeat = item['REPEAT'] as int? ?? 1;
          if (id != null && text.isNotEmpty) {
            results.add({
              'id': id,
              'text': text,
              'translation': translationMap[id] ?? '',
              'target': repeat,
            });
          }
        }
      }

      return results;
    } catch (e) {
      log('❌ Asset load error: $e');
      return [];
    }
  }
}
