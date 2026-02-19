import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/features/ramadan_admonition/data/models/ramadan_admonition_model.dart';

/// Data source for loading Ramadan daily admonitions from local JSON
class AdmonitionLocalDataSource {
  static const String _assetPath = 'assets/data/ramadan_admonitions.json';

  List<RamadanAdmonition>? _cachedAdmonitions;

  /// Load all 30 days of admonitions
  Future<List<RamadanAdmonition>> loadAllAdmonitions() async {
    if (_cachedAdmonitions != null) return _cachedAdmonitions!;

    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    _cachedAdmonitions = jsonList
        .map((e) => RamadanAdmonition.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedAdmonitions!;
  }

  /// Load a specific day's admonition (1-30)
  Future<RamadanAdmonition?> loadAdmonitionForDay(int day) async {
    final all = await loadAllAdmonitions();
    try {
      return all.firstWhere((a) => a.day == day);
    } catch (_) {
      return null;
    }
  }

  /// Get today's admonition based on current Ramadan day
  /// Falls back to day 1 if not in Ramadan or day > 30
  Future<RamadanAdmonition> getTodayAdmonition(int ramadanDay) async {
    final clampedDay = ramadanDay.clamp(1, 30);
    final admonition = await loadAdmonitionForDay(clampedDay);
    return admonition ?? (await loadAllAdmonitions()).first;
  }
}
