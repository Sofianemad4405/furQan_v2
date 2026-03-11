import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/hadith_download_service.dart';
import 'package:furqan/features/hadith/data/database/hadith_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for initializing hadith database on app startup
class HadithInitService {
  static final HadithInitService instance = HadithInitService._();

  HadithInitService._();

  bool _isInitializing = false;
  bool _isInitialized = false;

  /// Check if database is ready
  bool get isReady => _isInitialized;

  /// Initialize hadith database (call in main.dart or splash screen)
  Future<void> initialize({
    void Function(String collection, int current, int total)? onProgress,
  }) async {
    if (_isInitializing || _isInitialized) return;

    _isInitializing = true;

    try {
      final db = HadithDatabase.instance;

      // Check if already populated
      if (await db.isInitialized()) {
        log('✅ [HadithInit] Database already initialized');
        _isInitialized = true;
        _isInitializing = false;
        return;
      }

      log('📦 [HadithInit] Starting database initialization...');

      await HadithDownloadService.instance.downloadDatabase(
        onProgress: (progress) {
          log('📥 [HadithInit] Downloading: ${(progress * 100).toStringAsFixed(1)}%');
          // Scale progress back to 0-100% or integers if needed, but the UI expects 0 to total
          // Assuming `total` can be passed as 100
          onProgress?.call('Download', (progress * 100).toInt(), 100);
        },
        onStatus: (status) {
          log('📥 [HadithInit] Status: $status');
        },
      );

      // Mark as initialized for this version
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hadith_db_initialized_v6', true);

      _isInitialized = true;
      log('✅ [HadithInit] Database initialization complete');
    } catch (e) {
      log('❌ [HadithInit] Initialization failed: $e');
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  /// Reset database (for debugging)
  Future<void> reset() async {
    await HadithDatabase.instance.reset();
    _isInitialized = false;
    _isInitializing = false;
  }
}

/// Widget that initializes hadith database and shows progress
class HadithDatabaseInitializer extends StatefulWidget {
  final Widget child;
  final Widget? loadingWidget;

  const HadithDatabaseInitializer({
    super.key,
    required this.child,
    this.loadingWidget,
  });

  @override
  State<HadithDatabaseInitializer> createState() =>
      _HadithDatabaseInitializerState();
}

class _HadithDatabaseInitializerState extends State<HadithDatabaseInitializer> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    try {
      await HadithInitService.instance.initialize();
    } catch (e) {
      log('❌ [HadithDatabaseInitializer] Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // Return the child directly - the database will initialize in background
      // The child (Furqan/MaterialApp) will handle its own loading states
      // This avoids needing Directionality before MaterialApp is built
      return widget.child;
    }

    return widget.child;
  }
}
