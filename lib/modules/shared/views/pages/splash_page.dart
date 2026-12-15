import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../home/controllers/home_controller.dart';
import '../widgets/header/app_header.dart';
import '../../../highscores/controllers/highscores_controller.dart';
import '../../../main/app_controller.dart';
import '../../../settings/controllers/settings_controller.dart';
import '../../../user/controllers/user_controller.dart';
import '../../controllers/worlds_controller.dart';

class SplashPageArguments {
  const SplashPageArguments({required this.redirectRoute});
  final String redirectRoute;
}

class SplashPage extends StatefulWidget {
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  SplashPageArguments? args;

  final AppController appCtrl = Get.find<AppController>();
  final HighscoresController highscoresCtrl = Get.find<HighscoresController>();
  final HomeController homeCtrl = Get.find<HomeController>();
  final SettingsController settingsCtrl = Get.find<SettingsController>();
  final UserController userCtrl = Get.find<UserController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async {
        args = Get.arguments as SplashPageArguments?;
        // ignore: use_build_context_synchronously
        await highscoresCtrl.preCacheImages(context);
        await userCtrl.retrieveSession();
        await settingsCtrl.getFeatures();
        await worldsCtrl.getWorlds();
        homeCtrl.getOverview();
        homeCtrl.runTimer();
        _redirect();
      },
    );
  }

  void _redirect() {
    appCtrl.visitedSplash = true;
    Get.offNamed<dynamic>(args?.redirectRoute ?? Routes.home.name);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppHeader(),
        body: Container(
          alignment: Alignment.center,
          decoration: _backgroundDecoration,
          child: _loading(),
        ),
      );

  /// Offline photo backdrop, identical in both themes: photo
  /// as-is on black, no scrim or color effect. Cards/panels above
  /// it are opaque, so text stays readable.
  BoxDecoration get _backgroundDecoration => const BoxDecoration(
        color: AppColors.black,
        image: DecorationImage(
          image: AssetImage('assets/images/background/offline.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      );

  Widget _loading() => Center(
        child: Container(
          height: 100,
          width: 100,
          padding: const EdgeInsets.all(37.5),
          child: const Center(
            // Fixed on-dark color, not the themed textPrimary: the
            // photo backdrop is dark in both themes (no scrim), so
            // light theme's #1C1C1E spinner was near-invisible on it.
            child: LoadingIndicator(color: Colors.white),
          ),
        ),
      );
}
