import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../online/online.dart';
import '../../../settings/controllers/settings_controller.dart';
import '../../../shared/views/widgets/other/app_page.dart';
import '../../controllers/home_controller.dart';
import '../widgets/widgets.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeController homeCtrl = Get.find<HomeController>();
  final OnlineController onlineCtrl = Get.find<OnlineController>();
  final SettingsController settingsCtrl = Get.find<SettingsController>();

  bool get _eventsEnabled =>
      settingsCtrl.isFeatureEnabled('Events', enabledWhenMissing: true);

  Future<void> _loadHomeData() async {
    homeCtrl.getLatestEvents();
    await homeCtrl.getNews();
    homeCtrl.runTimer();
  }

  Future<void> _refreshHomeData() async {
    homeCtrl.getLatestEvents();
    await homeCtrl.getNews();
  }

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'home',
        canPop: false,
        fullScreen: MediaQuery.of(context).size.width >= 1000,
        postFrameCallback: _loadHomeData,
        onRefresh: _refreshHomeData,
        body: Shimmer(
          child: Obx(() {
            settingsCtrl.features.length;
            return Builder(
            builder: (_) {
              if (MediaQuery.of(context).size.width >= 1000) return _bodyWide();
              if (MediaQuery.of(context).size.width >= 600)
                return _bodyMedium();
              return _bodyNarrow();
            },
            );
          }),
        ),
      );

  // Wide layout: the Latest events widget lives in the AppPage sidebar
  // (OverviewAll), between Online time and Rook Master.
  Widget _bodyWide() => NewsWidget();

  Widget _bodyMedium() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: NewsWidget()),
          const SizedBox(height: 16, width: 16),
          Expanded(
            child: Column(
              children: <Widget>[
                OverviewExpgain(),
                const SizedBox(height: 16, width: 16),
                OverviewOnlinetime(),
                if (_eventsEnabled) ...<Widget>[
                  const SizedBox(height: 16, width: 16),
                  LatestEvents(),
                ],
                const SizedBox(height: 16, width: 16),
                OverviewRookmaster(),
                const SizedBox(height: 16, width: 16),
                OverviewExperience(),
              ],
            ),
          ),
        ],
      );

  Widget _bodyNarrow() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          OverviewExpgain(),
          const SizedBox(height: 16, width: 16),
          OverviewOnlinetime(),
          if (_eventsEnabled) ...<Widget>[
            const SizedBox(height: 16, width: 16),
            LatestEvents(),
          ],
          const SizedBox(height: 16, width: 16),
          NewsWidget(),
          const SizedBox(height: 16, width: 16),
          HomeScreenGrid(),
        ],
      );
}
