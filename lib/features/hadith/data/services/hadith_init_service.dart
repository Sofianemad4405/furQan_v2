import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:furqan/features/hadith/data/database/hadith_database.dart';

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

      await db.initializeFromJson(
        onProgress: (collection, current, total) {
          log('📖 [HadithInit] Importing $collection ($current/$total)');
          onProgress?.call(collection, current, total);
        },
      );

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
  String _currentCollection = '';
  int _current = 0;
  int _total = 9;

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    try {
      await HadithInitService.instance.initialize(
        onProgress: (collection, current, total) {
          if (mounted) {
            setState(() {
              _currentCollection = collection;
              _current = current;
              _total = total;
            });
          }
        },
      );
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
      return widget.loadingWidget ??
          Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Text(
                    'Initializing Hadith Database...',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Loading $_currentCollection ($_current/$_total)',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: LinearProgressIndicator(
                      value: _total > 0 ? _current / _total : 0,
                    ),
                  ),
                ],
              ),
            ),
          );
    }

    return widget.child;
  }
}
