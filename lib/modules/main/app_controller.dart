// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/controller.dart';
import '../../core/routes.dart';
import '../shared/views/pages/splash_page.dart';

class AppController extends Controller {
  bool visitedSplash = false;

  /// Light/dark only (no system option); dark is the master look
  /// and the default until the header switch is flipped.
  final RxBool isLightTheme = false.obs;

  Future<void> loadTheme() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    isLightTheme.value = prefs.getBool('light_theme') ?? false;
  }

  Future<void> setLightTheme(bool value) async {
    isLightTheme.value = value;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('light_theme', value);
  }

  void ensureSplashIsVisited() {
    if (visitedSplash == false) {
      Get.offNamed<dynamic>(
        Routes.splash.name,
        arguments: SplashPageArguments(
          redirectRoute: Get.currentRoute,
        ),
      );
    }
  }

  Future<void> copyUrl() async {
    final String url = Uri.base.toString();
    await Clipboard.setData(ClipboardData(text: url));
    Get.snackbar(
      'Copied to clipboard',
      url,
      backgroundColor: Get.context!.colors.bgPaper,
      colorText: Get.context!.colors.textPrimary,
      borderRadius: 8,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(AppSpacing.legacy10),
    );
  }

  Future<void> shareScreenshot(ScreenshotController screenshotCtrl) async {
    isLoading.value = true;
    final Uint8List? bytes = await screenshotCtrl.capture();
    if (bytes == null) return;
    final XFile image = XFile.fromData(bytes);
    final AnchorElement anchorElement = AnchorElement(href: image.path);
    anchorElement.download = _screenshotName;
    anchorElement.click();
    isLoading.value = false;
  }

  String get _screenshotName {
    String route = Get.currentRoute;
    if (route.contains('home')) return 'forgottenland.png';
    if (route.contains('highscores')) route = route.replaceAll('/highscores', '');
    return 'forgottenland$route.png';
  }
}
