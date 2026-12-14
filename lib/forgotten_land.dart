import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import 'core/routes.dart';
import 'core/theme_preference.dart';
import 'modules/main/app_binding.dart';

class ForgottenLand extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemePreference.mode,
        builder: (BuildContext context, ThemeMode mode, Widget? child) =>
            GetMaterialApp(
          title: 'Forgotten Land',
          debugShowCheckedModeBanner: false,
          // Default follows the system (Phase E); the app bar toggle
          // can pin light/dark, persisted across visits. Solid chrome
          // in both modes, no translucent iOS 26+ effect.
          theme: _withSystemTypography(appLightTheme()),
          darkTheme: _withSystemTypography(appDarkTheme()),
          themeMode: mode,
          initialRoute: Routes.splash.name,
          initialBinding: AppBinding(),
          getPages: Routes.getPages(),
          // Lets AppPage notice back-navigation (didPopNext) and keep
          // DsAnalytics.page on the page actually being shown.
          navigatorObservers: <NavigatorObserver>[appRouteObserver],
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: <PointerDeviceKind>{
              PointerDeviceKind.mouse,
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.unknown,
            },
          ),
        ),
      );
}

/// iOS-style system font stack for UI text — SF Pro on Apple devices
/// via -apple-system, native sans elsewhere — instead of MartianMono
/// everywhere (approved 2026-12-13). Applied to both brightnesses.
ThemeData _withSystemTypography(ThemeData base) {
  const List<String> systemStack = <String>[
    '-apple-system',
    'BlinkMacSystemFont',
    'SF Pro Text',
    'Segoe UI',
    'Roboto',
    'sans-serif',
  ];
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: systemStack.first,
      fontFamilyFallback: systemStack,
    ),
    primaryTextTheme: base.primaryTextTheme.apply(
      fontFamily: systemStack.first,
      fontFamilyFallback: systemStack,
    ),
  );
}
