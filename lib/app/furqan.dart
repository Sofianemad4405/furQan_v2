import 'package:furqan/core/services/deep_link_service.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/features/landing/presentation/landing.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/theme_system.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';

import '../features/splash/presentation/splash.dart';

// Never reparent the previous user's navigation stack into the new scope.
GlobalKey<NavigatorState> get appNavigatorKey =>
    _SessionNavigatorKey(userSession.value);

class _SessionNavigatorKey extends GlobalObjectKey<NavigatorState> {
  const _SessionNavigatorKey(super.value);
}

class Furqan extends StatefulWidget {
  const Furqan({super.key});

  @override
  State<Furqan> createState() => _FurqanState();
}

class _FurqanState extends State<Furqan> {
  bool _showSplash = true;
  bool _showLanding = false;

  @override
  void initState() {
    super.initState();
    _checkScreenFlow();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<LocaleCubit>().syncLocale(context.locale);
  }

  void _checkScreenFlow() {
    final prefs = sl<Prefs>();
    _showLanding = !prefs.isLandingShown;
  }

  void _handleLandingComplete() {
    final prefs = sl<Prefs>();
    prefs.saveLandingShown(true);
    setState(() {
      _showLanding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, localeState) {
        return BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeState) {
            final lang = localeState.languageCode;

            return ScreenUtilInit(
              // qcf_quran package design size — must match for correct font scaling
              designSize: const Size(392.72727272727275, 800.7272727272727),
              minTextAdapt: true,
              builder: (context, child) {
                return MaterialApp(
                  themeAnimationDuration: const Duration(milliseconds: 400),
                  themeAnimationCurve: Curves.easeInOut,
                  navigatorKey: appNavigatorKey,
                  // Custom headers have no AppBar to restore icons after a
                  // full-screen reader pops. Page-specific regions take priority.
                  builder: (context, child) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (context.mounted) DeepLinkService().navigatorReady();
                    });
                    final dark =
                        Theme.of(context).brightness == Brightness.dark;
                    final style = dark
                        ? SystemUiOverlayStyle.light
                        : SystemUiOverlayStyle.dark;
                    return AnnotatedRegion<SystemUiOverlayStyle>(
                      value: style.copyWith(
                        statusBarColor: Colors.transparent,
                        systemNavigationBarColor: Colors.transparent,
                        systemNavigationBarIconBrightness: dark
                            ? Brightness.light
                            : Brightness.dark,
                      ),
                      child: ResumeJourneyScope(
                        service: sl<ResumeJourneyService>(),
                        child: child!,
                      ),
                    );
                  },
                  localizationsDelegates: context.localizationDelegates,
                  supportedLocales: context.supportedLocales,
                  locale: localeState,
                  debugShowCheckedModeBanner: false,
                  theme: QuranAppTheme.lightTheme(lang),
                  darkTheme: QuranAppTheme.darkTheme(lang),
                  themeMode: themeState,
                  home: _showLanding
                      ? LandingPage(
                          onNext: _handleLandingComplete,
                          onThemeChanged: (isDark) {
                            context.read<ThemeCubit>().changeTheme(
                              isDark ? "dark" : "light",
                            );
                          },
                        )
                      : _showSplash
                      ? SplashScreen(
                          onComplete: () {
                            setState(() {
                              _showSplash = false;
                            });
                          },
                        )
                      : const RootPage(),
                );
              },
            );
          },
        );
      },
    );
  }
}
