import 'dart:async';
import 'dart:developer';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/core/quran/surah_catalog.dart' show getVerseCount;
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';
import 'package:furqan/app/root_page.dart';

/// Service for handling deep links and App Links.
///
/// Supports:
/// - Android App Links: https://alfurrqan.me/ayah/{surah}/{ayah}
/// - Legacy deep links: furqan://ayah?surah={surah}&ayah={ayah}
///
/// Example: https://alfurrqan.me/ayah/2/255
class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  /// Initialize deep link handling for cold start and foreground links
  void init() {
    // app_links delivers the launch URL as the first stream event. Fetching
    // it separately pushes a duplicate route when the navigator is mounted.
    _linkSubscription ??= _appLinks.uriLinkStream.listen(
      _handleDeepLink,
      onError: (Object error) => log('Deep link error: $error'),
    );
  }

  ({GlobalKey<NavigatorState> target, Uri uri})? _pending;

  void _handleDeepLink(Uri uri) {
    final target = appNavigatorKey;
    if (target.currentState == null) {
      // The old stack is gone, but localization can delay the replacement.
      _pending = (target: target, uri: uri);
      return;
    }
    _pending = null;
    _routeLink(uri);
  }

  /// Drain only the latest link for this session once its navigator mounts.
  void navigatorReady() {
    final pending = _pending;
    if (pending == null || appNavigatorKey.currentState == null) return;
    _pending = null;
    if (pending.target == appNavigatorKey) _routeLink(pending.uri);
  }

  void _routeLink(Uri uri) {
    try {
      // Support multiple formats:
      // 1. https://alfurrqan.me/ayah/2/255 (App Links)
      // 2. furqan://ayah?surah=2&ayah=255 (Legacy)

      if (_isAyahLink(uri)) {
        _handleAyahLink(uri);
      } else {
        log('⚠️ Unrecognized deep link format: $uri');
        _navigateToHome();
      }
    } catch (e) {
      log('❌ Error handling deep link: $e');
      _navigateToHome();
    }
  }

  /// Check if URI is an ayah link
  bool _isAyahLink(Uri uri) {
    // https://alfurrqan.me/ayah/{surah}/{ayah}
    if (uri.scheme == 'https' && uri.host == 'alfurrqan.me') {
      return uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'ayah';
    }

    // furqan://ayah?surah=2&ayah=255 (legacy)
    if (uri.scheme == 'furqan') {
      return uri.host == 'ayah' || uri.path.contains('ayah');
    }

    return false;
  }

  /// Handle ayah deep link and navigate to verse
  void _handleAyahLink(Uri uri) {
    try {
      int? surahNumber;
      int? ayahNumber;

      // Parse new format: /ayah/{surah}/{ayah}
      if (uri.scheme == 'https' && uri.host == 'alfurrqan.me') {
        final pathSegments = uri.pathSegments;

        // Validate path format: ["ayah", "2", "255"]
        if (pathSegments.length >= 3 && pathSegments[0] == 'ayah') {
          surahNumber = int.tryParse(pathSegments[1]);
          ayahNumber = int.tryParse(pathSegments[2]);
        }
      }
      // Parse legacy format: ?surah=2&ayah=255
      else if (uri.scheme == 'furqan') {
        final surahStr = uri.queryParameters['surah'];
        final ayahStr = uri.queryParameters['ayah'];

        if (surahStr != null && ayahStr != null) {
          surahNumber = int.tryParse(surahStr);
          ayahNumber = int.tryParse(ayahStr);
        }
      }

      // Validate parsed values
      if (surahNumber != null &&
          ayahNumber != null &&
          _isValidSurahAyah(surahNumber, ayahNumber)) {
        _navigateToVerse(surahNumber, ayahNumber);
      } else {
        log('⚠️ Invalid surah/ayah values: $surahNumber/$ayahNumber');
        _navigateToHome();
      }
    } catch (e) {
      log('❌ Error parsing ayah link: $e');
      _navigateToHome();
    }
  }

  /// Validate surah and ayah numbers
  bool _isValidSurahAyah(int surah, int ayah) {
    return ayah >= 1 && ayah <= getVerseCount(surah);
  }

  /// Navigate to verse screen
  void _navigateToVerse(int surahNumber, int ayahNumber) {
    log('📖 Navigating to Surah $surahNumber, Ayah $ayahNumber');

    appNavigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ModeSelectionScreen(
          surahNumber: surahNumber,
          surahName: "", // Will be loaded by ModeSelectionScreen
          initialAyahNumber: ayahNumber,
        ),
      ),
    );
  }

  /// Navigate to home screen on invalid links
  void _navigateToHome() {
    log('🏠 Navigating to home screen');
    appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const RootPage()),
      (_) => false,
    );
  }

  /// Dispose resources
  void dispose() {
    _pending = null;
    _linkSubscription?.cancel();
    _linkSubscription = null;
  }
}

/// Helper function to build shareable ayah links
///
/// Example: buildAyahLink(2, 255) returns "https://alfurrqan.me/ayah/2/255"
String buildAyahLink(int surah, int ayah) {
  return 'https://alfurrqan.me/ayah/$surah/$ayah';
}
