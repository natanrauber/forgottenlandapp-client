import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../events/models/event_entry.dart';
import '../../../events/views/widgets/events_info_button.dart';
import '../../../settings/controllers/settings_controller.dart';
import '../../controllers/home_controller.dart';

/// "Latest events" sidebar widget in the master overview idiom (same
/// shell/rows as Exp gained / Online time): 13px title, 150px body,
/// 30px alternating bgPaper rows, whole body opens the events feed.
/// Hidden entirely when the Events feature flag is off; a missing
/// Events row counts as enabled until it is inserted.
class LatestEvents extends StatefulWidget {
  @override
  State<LatestEvents> createState() => _LatestEventsState();
}

class _LatestEventsState extends State<LatestEvents> {
  final HomeController homeCtrl = Get.find<HomeController>();
  final SettingsController settingsCtrl = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    if (homeCtrl.latestEvents.isEmpty) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => homeCtrl.getLatestEvents());
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        // Reading the reactive features list re-runs this when flags load.
        if (!settingsCtrl.isFeatureEnabled('Events',
            enabledWhenMissing: true)) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(child: SectionHeader('Latest events')),
                const EventsInfoButton(size: 15),
              ],
            ),
            const SizedBox(height: 3),
            _body(),
          ],
        );
      });

  Widget _body() {
    final bool loading =
        homeCtrl.isLoadingLatestEvents.value && homeCtrl.latestEvents.isEmpty;
    return ShimmerLoading(
      isLoading: loading,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.row),
        child: ClickableContainer(
          height: 150,
          onTap: _onTap,
          alignment: Alignment.centerLeft,
          color: loading || homeCtrl.latestEvents.isEmpty
              ? AppColors.bgPaper
              : Colors.transparent,
          hoverColor: AppColors.bgHover,
          child: Builder(builder: (_) {
            if (loading) {
              return const Center(
                  child: LoadingIndicator(label: 'Loading latest events'));
            }
            if (homeCtrl.latestEvents.isEmpty) {
              return EmptyState(
                  leading: Image.asset('assets/creatures/skeleton.gif'));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < homeCtrl.latestEvents.take(5).length; i++)
                  _item(i, homeCtrl.latestEvents[i]),
              ],
            );
          }),
        ),
      ),
    );
  }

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
      homeCtrl.getLatestEvents();
      return;
    }
    Get.toNamed<dynamic>(Routes.events.name);
  }
}
