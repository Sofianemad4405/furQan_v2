import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/core/services/deep_link_service.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';

class _Routes extends NavigatorObserver {
  final pushed = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

void main() {
  const events = 'com.llfbandit.app_links/events';

  Future<_Routes> openLink(WidgetTester tester, String link) async {
    final routes = _Routes();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: appNavigatorKey,
        navigatorObservers: [routes],
        home: const SizedBox(),
      ),
    );
    routes.pushed.clear();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel(events),
      (_) async => null,
    );
    // Android and iOS both expose the same launch URL via the method and stream.
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.app_links/messages'),
      (_) async => link,
    );
    DeepLinkService().init();
    addTearDown(DeepLinkService().dispose);
    await tester.idle();
    await messenger.handlePlatformMessage(
      events,
      const StandardMethodCodec().encodeSuccessEnvelope(link),
      (_) {},
    );
    await tester.idle();
    return routes;
  }

  testWidgets('cold start pushes only one route for the final verse', (
    tester,
  ) async {
    final routes = await openLink(tester, 'https://alfurrqan.me/ayah/114/6');
    expect(routes.pushed, hasLength(1));
    final route = routes.pushed.single as MaterialPageRoute<void>;
    expect(
      route.builder(appNavigatorKey.currentContext!),
      isA<ModeSelectionScreen>(),
    );
  });

  testWidgets('an out-of-range verse follows invalid link handling', (
    tester,
  ) async {
    final routes = await openLink(tester, 'furqan://ayah?surah=114&ayah=7');
    final route = routes.pushed.last as MaterialPageRoute<void>;
    expect(route.builder(appNavigatorKey.currentContext!), isA<RootPage>());
  });
}
