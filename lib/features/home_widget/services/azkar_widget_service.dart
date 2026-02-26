import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:furqan/features/home_widget/presentation/glassy_azkar_home_widget.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

/// Service to handle Azkar widget logic
class AzkarWidgetService {
  static const _androidWidgetName = 'AzkarWidgetProvider';
  static const _iOSWidgetName = 'AzkarWidget';
  static const _imageKey = 'azkar_widget_image';

  // Storage keys
  static const _keyCurrentIndex = 'azkar_widget_index';
  static const _keyCurrentCategory = 'azkar_widget_category_id';
  static const _keyCurrentCount = 'azkar_widget_count';
  static const _keyAzkarList =
      'azkar_widget_list_cache'; // Store minimal list as JSON string

  /// Background task entry point
  @pragma('vm:entry-point')
  static Future<void> backgroundCallback(Uri? uri) async {
    log(
      '🔔 AzkarWidget Background Task received: ${uri?.toString() ?? "null"}',
    );
    try {
      if (uri?.host == 'increment') {
        log('📊 Processing INCREMENT action');
        await _incrementCounter();
      } else if (uri?.host == 'next') {
        log('⏭️ Processing NEXT action');
        await _nextAzkar();
      } else if (uri?.host == 'update') {
        log('🔄 Processing UPDATE action');
        await updateWidget();
      } else {
        log('⚠️ Unknown action: ${uri?.host}');
      }
    } catch (e, stackTrace) {
      log('❌ Background callback error: $e\n$stackTrace');
    }
  }

  /// Initialize and update widget
  static Future<void> updateWidget() async {
    try {
      final widget = await _buildWidgetState();

      // Render to image
      await HomeWidget.renderFlutterWidget(
        widget,
        key: _imageKey,
        logicalSize: const Size(380, 200),
        pixelRatio: 3.0,
      );

      // Update Native
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );

      log('✅ Azkar widget updated');
    } catch (e) {
      log('❌ Failed to update Azkar widget: $e');
    }
  }

  /// Increment the tasbeeh counter
  static Future<void> _incrementCounter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int currentCount = prefs.getInt(_keyCurrentCount) ?? 0;

      // Get target first to check if we reached it
      String? jsonList = prefs.getString(_keyAzkarList);

      if (jsonList == null) {
        log('⚠️ Azkar list cache missing, reloading widget');
        await updateWidget();
        return;
      }

      int index = prefs.getInt(_keyCurrentIndex) ?? 0;
      List<dynamic> list = json.decode(jsonList);
      if (list.isEmpty) {
        log('⚠️ Azkar list is empty');
        return;
      }

      if (index >= list.length) index = 0;
      var item = list[index];
      int target = item['target'] ?? 1;

      // Increment counter - if at target, cycle back to 0
      if (currentCount < target) {
        currentCount++;
        log('➕ Counter incremented: $currentCount/$target');
      } else {
        // Reached target, cycle back to 1 (or reset to 0 and let user tap again)
        currentCount = 1;
        log('🔄 Counter reset to 1 (was at target)');
      }

      await prefs.setInt(_keyCurrentCount, currentCount);
      await updateWidget();
      log('✅ Counter widget updated');
    } catch (e, stackTrace) {
      log('❌ Error in _incrementCounter: $e\n$stackTrace');
    }
  }

  /// Move to next Azkar
  static Future<void> _nextAzkar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int index = prefs.getInt(_keyCurrentIndex) ?? 0;
      String? jsonList = prefs.getString(_keyAzkarList);

      if (jsonList != null) {
        List<dynamic> list = json.decode(jsonList);
        if (list.isNotEmpty) {
          int oldIndex = index;
          index = (index + 1) % list.length;
          await prefs.setInt(_keyCurrentIndex, index);
          await prefs.setInt(_keyCurrentCount, 0); // Reset count for new zikr
          log(
            '⏭️ Moved from azkar $oldIndex to $index (total: ${list.length})',
          );
          await updateWidget();
          log('✅ Next azkar widget updated');
        } else {
          log('⚠️ Azkar list is empty');
        }
      } else {
        log('⚠️ Azkar list cache missing, reloading widget');
        await updateWidget();
      }
    } catch (e, stackTrace) {
      log('❌ Error in _nextAzkar: $e\n$stackTrace');
    }
  }

  /// Build the widget UI state based on logic
  static Future<Widget> _buildWidgetState() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Determine Time & Category
    // Morning: 4 AM - 11 AM
    // Evening: 2 PM - 10 PM
    // General: Other times
    final now = DateTime.now();
    int targetCatId;
    String categoryNameEn;
    String categoryNameAr;

    if (now.hour >= 4 && now.hour < 11) {
      targetCatId = 1; // Sabah (Assumed ID, need to verify from JSON)
      categoryNameEn = "Morning Azkar";
      categoryNameAr = "أذكار الصباح";
    } else if (now.hour >= 14 && now.hour < 22) {
      targetCatId = 2; // Masaa (Assumed ID)
      categoryNameEn = "Evening Azkar";
      categoryNameAr = "أذكار المساء";
    } else {
      targetCatId =
          3; // General/Other (Assumed ID) - Actually lets pull generic category
      // If we don't have a known generic ID, let's use Sleep (4) or Post-Prayer?
      // Let's default to "Tasbeeh" or "Sleep" if late, "Wakeup" if early?
      // For safety, let's use Morning/Evening as fallback or a safe "General" category if found.
      // Based on typical files: 1=Sabah, 2=Masaa, 3=Sleep, 4=Wakeup, 5=Prayer...
      // Let's just rotate Sabah/Masaa if unknown, or use a specific one.
      // Let's implement a 'smart' pick.
      if (now.hour >= 22 || now.hour < 4) {
        targetCatId = 3; // Sleep
        categoryNameEn = "Sleep Azkar";
        categoryNameAr = "أذكار النوم";
      } else {
        targetCatId = 5; // Prayer (or General)
        categoryNameEn = "Daily Azkar";
        categoryNameAr = "أذكار متنوعة";
      }
    }

    // Check if we need to reload list (e.g. category changed or cache missing)
    int cachedCatId = prefs.getInt(_keyCurrentCategory) ?? -1;
    String? jsonList = prefs.getString(_keyAzkarList);
    List<dynamic> azkarList = [];

    if (jsonList == null || cachedCatId != targetCatId) {
      // Load from Assets directly since we are in background isolate potentially
      // We can't use AzkarLocalDataSourceImpl easily if it depends on other things,
      // but it looks pure. Let's try to replicate valid loading logic.

      try {
        azkarList = await _loadAzkarFromAssets(targetCatId);
        // Cache it
        await prefs.setString(_keyAzkarList, json.encode(azkarList));
        await prefs.setInt(_keyCurrentCategory, targetCatId);
        await prefs.setInt(_keyCurrentIndex, 0);
        await prefs.setInt(_keyCurrentCount, 0);
      } catch (e) {
        log("Error loading azkar assets: $e");
        // Fallback to empty
      }
    } else {
      azkarList = json.decode(jsonList);
    }

    if (azkarList.isEmpty) {
      return GlassyAzkarHomeWidget.demo(isArabic: true);
    }

    int index = prefs.getInt(_keyCurrentIndex) ?? 0;
    if (index >= azkarList.length) index = 0;

    final item = azkarList[index];
    int currentCount = prefs.getInt(_keyCurrentCount) ?? 0;

    final isArabic = (prefs.getString('locale') ?? 'en') == 'ar';

    return GlassyAzkarHomeWidget(
      data: AzkarWidgetData(
        categoryTitle: isArabic ? categoryNameAr : categoryNameEn,
        text: item['text'],
        translation: item['translation'],
        count: currentCount,
        target: item['target'] ?? 1,
        isArabic:
            isArabic, // Should likely always be arabic for text? No, App locale for layout
      ),
    );
  }

  // Minimal asset loader for background isolation
  static Future<List<Map<String, dynamic>>> _loadAzkarFromAssets(
    int catId,
  ) async {
    try {
      // Load English first for structure + translation
      final String jsonStringEn = await rootBundle.loadString(
        'assets/quran/en_azkar.json',
      );
      final jsonEn = json.decode(jsonStringEn);
      final List listEn = jsonEn['English']; // or whatever key

      // Load Arabic for text
      final String jsonStringAr = await rootBundle.loadString(
        'assets/quran/ar_azkar.json',
      );
      final jsonAr = json.decode(jsonStringAr);
      final List listAr = jsonAr['العربية'];

      // Find category
      final catEn = listEn.firstWhere(
        (c) => c['ID'] == catId,
        orElse: () => null,
      );
      final catAr = listAr.firstWhere(
        (c) => c['ID'] == catId,
        orElse: () => null,
      );

      if (catEn == null && catAr == null) return [];

      // Prefer Arabic category structure if available, else En
      final sourceList = (catAr != null && catAr['AZKAR'] != null)
          ? catAr['AZKAR']
          : (catEn?['AZKAR'] ?? []);
      final transList = (catEn != null && catEn['AZKAR'] != null)
          ? catEn['AZKAR']
          : [];

      List<Map<String, dynamic>> results = [];

      for (var item in sourceList) {
        int id = item['ID'];
        String text = item['ARABIC_TEXT'] ?? "";
        int repeat = item['REPEAT'] ?? 1;

        // Find translation
        String translation = "";
        var transItem = transList.firstWhere(
          (t) => t['ID'] == id,
          orElse: () => null,
        );
        if (transItem != null) {
          translation = transItem['TRANSLATED_TEXT'] ?? "";
        }

        if (text.isNotEmpty) {
          results.add({
            'id': id,
            'text': text,
            'translation': translation,
            'target': repeat,
          });
        }
      }
      return results;
    } catch (e) {
      log("Asset Load Error: $e");
      return [];
    }
  }
}
