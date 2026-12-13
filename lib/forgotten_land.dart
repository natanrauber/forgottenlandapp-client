import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import 'core/routes.dart';
import 'modules/main/app_binding.dart';

class ForgottenLand extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: 'Forgotten Land',
        debugShowCheckedModeBanner: false,
        theme: _typographyExperimentTheme(),
        initialRoute: Routes.splash.name,
        initialBinding: AppBinding(),
        getPages: Routes.getPages(),
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: <PointerDeviceKind>{
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.unknown,
          },
        ),
      );
}

/// Typography experiment (feat/design-system-typography, visual,
/// approval-gated): iOS-style system font stack for UI text — SF Pro on
/// Apple devices via -apple-system, native sans elsewhere — instead of
/// MartianMono everywhere. Data values keep tabular figures so exp/level
/// columns do not jitter. Revert = theme: appTheme().
ThemeData _typographyExperimentTheme() {
  final ThemeData base = appTheme();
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
