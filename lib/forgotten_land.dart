import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import 'core/routes.dart';
import 'modules/main/app_binding.dart';
import 'modules/main/app_controller.dart';

class ForgottenLand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppController appCtrl = Get.find<AppController>();
    return Obx(
      () => GetMaterialApp(
        title: 'Forgotten Land',
        debugShowCheckedModeBanner: false,
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        themeMode: appCtrl.isLightTheme.value ? ThemeMode.light : ThemeMode.dark,
        initialRoute: Routes.splash.name,
        initialBinding: AppBinding(),
        getPages: Routes.getPages(),
        builder: (BuildContext context, Widget? child) => SelectionArea(child: child!),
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
}
