import 'dart:async';
import 'dart:developer';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:furqan/app/furqan.dart';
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
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    try {
      // Check for cold start link (app opened from closed state)
      // getInitialLink() or getInitialLinkString() may vary by app_links version
      try {
        final initialLink = await _appLinks.getInitialLinkString();
        if (initialLink != null) {
          final uri = Uri.parse(initialLink);
          log('🔗 Cold start deep link: $uri');
          _handleDeepLink(uri);
        }
      } catch (e) {
        // If getInitialLinkString doesn't exist, try getInitialLink
        try {
          final initialUri = await _appLinks.getInitialLink();
          if (initialUri != null) {
            log('🔗 Cold start deep link: $initialUri');
            _handleDeepLink(initialUri);
          }
        } catch (_) {
          // Method doesn't exist in this version, skip initial link check
          log('⚠️ Initial link check not supported in this app_links version');
        }
      }
    } catch (e) {
      log('❌ Error getting initial link: $e');
    }

    // Handle foreground/background links (app running or in background)
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        log('🔗 Foreground/background deep link: $uri');
        _handleDeepLink(uri);
      },
      onError: (err) {
        log('❌ Deep link error: $err');
      },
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
    // Basic validation: Surah 1-114, Ayah must be positive
    return surah >= 1 && surah <= 114 && ayah >= 1;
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
  }
}

/// Helper function to build shareable ayah links
///
/// Example: buildAyahLink(2, 255) returns "https://alfurrqan.me/ayah/2/255"
String buildAyahLink(int surah, int ayah) {
  return 'https://alfurrqan.me/ayah/$surah/$ayah';
}
