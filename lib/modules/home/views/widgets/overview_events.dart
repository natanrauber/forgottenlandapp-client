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

/// "Latest events" via the shared OverviewWidget item builder; only
/// the leading icon is dedicated. Hidden when Events flag is off.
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
          hasError: homeCtrl.hasOverviewError.value,
          isLoading:
              homeCtrl.isLoadingOverview.value && homeCtrl.latestEvents.isEmpty,
          title: 'Latest events',
          titleTrailing: const EventsInfoButton(size: 15),
          onTap: _onTap,
          list: const <HighscoresEntry>[],
          customRows: <OverviewRow>[
            for (final EventEntry item in homeCtrl.latestEvents.take(5))
              _row(item),
          ],
        );
      });

  OverviewRow _row(EventEntry item) {
    final EventStyle style = EventStyle.of(item.type);
    return OverviewRow(
      leading: Icon(style.icon, size: 14, color: style.color),
      name: item.character ?? '',
      world: item.world,
      value: item.type == 'death' ? 'Death' : item.levelAmountText,
      valueColor: style.color,
      trailing: item.isProvisional
          ? const Icon(Icons.schedule, size: 11, color: Colors.orange)
          : null,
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
