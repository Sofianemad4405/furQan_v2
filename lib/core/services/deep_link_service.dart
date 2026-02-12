import 'dart:async';
import 'dart:developer';

import 'package:app_links/app_links.dart';
import 'package:get/get.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  void init() {
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    // Handle incoming links
    // uriLinkStream emits the initial link on cold start as well in recent app_links versions
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        log('❌ Deep lint error: $err');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    log('🔗 Deep link received: $uri');

    // Support formats:
    // furqan://ayah?surah=2&ayah=255
    // https://furqan.app/ayah?surah=2&ayah=255 (if user adds web support later)
    if (uri.scheme == 'furqan' &&
        (uri.host == 'ayah' || uri.path.contains('ayah'))) {
      _handleAyahLink(uri);
    }
  }

  void _handleAyahLink(Uri uri) {
    try {
      final surahStr = uri.queryParameters['surah'];
      final ayahStr = uri.queryParameters['ayah'];

      if (surahStr != null && ayahStr != null) {
        final surahIndex = int.parse(surahStr); // 1-based Surah Number
        final ayahIndex = int.parse(ayahStr); // 1-based Ayah Number

        // Navigate to ModeSelectionScreen
        // Using Get.to() allows navigation without context access
        Get.to(
          () => ModeSelectionScreen(
            surahNumber: surahIndex,
            // Empty string as placeholder. ModeSelectionScreen fetches meta by itself
            // and will display localized name once loaded.
            surahName: "",
            initialAyahNumber: ayahIndex,
          ),
        );
      }
    } catch (e) {
      log('❌ Error parsing ayah deep link: $e');
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
