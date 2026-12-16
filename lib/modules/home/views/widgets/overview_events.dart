import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../events/models/event_entry.dart';
import '../../../events/views/widgets/events_info_button.dart';
import '../../../settings/controllers/settings_controller.dart';
import '../../controllers/home_controller.dart';
import 'overview.dart';

/// "Latest events" via the shared OverviewWidget base (customRows:
/// event rows are not HighscoresEntry). Hidden when Events flag is off.
class OverviewEvents extends StatefulWidget {
  @override
  State<OverviewEvents> createState() => _OverviewEventsState();
}

class _OverviewEventsState extends State<OverviewEvents> {
  final HomeController homeCtrl = Get.find<HomeController>();
  final SettingsController settingsCtrl = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    if (homeCtrl.latestEvents.isEmpty) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => homeCtrl.getOverview());
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        if (!settingsCtrl.isFeatureEnabled('Events',
            enabledWhenMissing: true)) {
          return const SizedBox.shrink();
        }
        return OverviewWidget(
          isEnabled: !homeCtrl.isLoadingOverview.value,
          isLoading:
              homeCtrl.isLoadingOverview.value && homeCtrl.latestEvents.isEmpty,
          title: 'Latest events',
          titleTrailing: const EventsInfoButton(size: 15),
          onTap: _onTap,
          list: const <HighscoresEntry>[],
          customRows: <Widget>[
            for (int i = 0; i < homeCtrl.latestEvents.take(5).length; i++)
              _item(i, homeCtrl.latestEvents[i]),
          ],
        );
      });

  Widget _item(int index, EventEntry item) {
    final EventStyle style = EventStyle.of(item.type);
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
      color: index.isOdd
          ? AppColors.bgPaper
          : AppColors.bgPaper.withValues(alpha: 0.5),
      child: Row(
        children: <Widget>[
          Icon(style.icon, size: 14, color: style.color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(item.character ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, height: 17 / 11)),
          ),
          if (item.isProvisional) ...<Widget>[
            const Icon(Icons.schedule, size: 11, color: AppColors.blue),
            const SizedBox(width: 6),
          ],
          Text(
            item.type == 'death' ? 'Death' : item.compactAmountText,
            style: TextStyle(fontSize: 11, height: 17 / 11, color: style.color),
          ),
        ],
      ),
    );
  }

  void _onTap() {
    DsAnalytics.componentTap('sidebar_preview', 'sidebar_latest_events');
    if (homeCtrl.latestEvents.isEmpty) {
      homeCtrl.getOverview();
      return;
    }
    Get.toNamed<dynamic>(Routes.events.name);
  }
}
