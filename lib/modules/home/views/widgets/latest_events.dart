import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../../utils/utils.dart';
import '../../../character/controllers/character_controller.dart';
import '../../../events/models/event_entry.dart';
import '../../../events/views/widgets/events_info_button.dart';
import '../../controllers/home_controller.dart';

/// "Latest events" sidebar widget: the 5 most recent character events
/// (advancements, deaths, regressions), sized exactly like the other
/// overview sidebar widgets (22 title + 150 body, 5 rows of 30).
/// "View all" opens the full feed; tapping a row opens the character page.
class LatestEvents extends StatefulWidget {
  @override
  State<LatestEvents> createState() => _LatestEventsState();
}

class _LatestEventsState extends State<LatestEvents> {
  final HomeController homeCtrl = Get.find<HomeController>();
  final CharacterController characterCtrl = Get.find<CharacterController>();

  @override
  void initState() {
    super.initState();
    // The sidebar also shows on pages other than home, where nothing else
    // triggers the load.
    if (homeCtrl.latestEvents.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => homeCtrl.getLatestEvents());
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          const SizedBox(height: 3),
          _body(),
        ],
      );

  Widget _header() => Container(
        height: 22,
        padding: const EdgeInsets.only(left: 3),
        child: Row(
          children: <Widget>[
            const Expanded(
              child: SelectableText(
                'Latest events',
                style: TextStyle(
                  fontSize: 13,
                  height: 22 / 13,
                ),
              ),
            ),
            const EventsInfoButton(size: 15),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => Get.toNamed<dynamic>(Routes.events.name),
              child: const Text(
                'View all',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _body() => Obx(
        () => ShimmerLoading(
          isLoading: homeCtrl.isLoadingLatestEvents.value && homeCtrl.latestEvents.isEmpty,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Builder(
              builder: (_) {
                if (homeCtrl.latestEvents.isEmpty) return _empty();
                return Column(
                  children: <Widget>[
                    for (int i = 0; i < homeCtrl.latestEvents.length && i < 5; i++) _row(i, homeCtrl.latestEvents[i]),
                  ],
                );
              },
            ),
          ),
        ),
      );

  Widget _empty() => ClickableContainer(
        onTap: homeCtrl.getLatestEvents,
        height: 150,
        alignment: Alignment.center,
        color: AppColors.bgPaper,
        hoverColor: AppColors.bgHover,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset('assets/creatures/skeleton.gif'),
            const SizedBox(width: 10),
            const Text(
              'Waiting for data...',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );

  Widget _row(int index, EventEntry item) => ClickableContainer(
        onTap: () => _onTap(item),
        height: 30,
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
        color: index.isOdd ? AppColors.bgPaper : AppColors.bgPaper.withValues(alpha: 0.5),
        hoverColor: AppColors.bgHover,
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 20,
              child: Icon(
                EventStyle.iconFor(item.type),
                size: 15,
                color: EventStyle.colorFor(item.type),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                item.character ?? '',
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 11,
                  height: 17 / 11,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 2),
            if (MediaQuery.of(context).size.width >= 1280)
              Text(
                item.world ?? '',
                style: TextStyle(
                  fontSize: 11,
                  height: 17 / 11,
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                ),
              ),
            if (MediaQuery.of(context).size.width >= 1280) const SizedBox(width: 10),
            Text(
              _valueText(item),
              style: TextStyle(
                fontSize: 11,
                height: 17 / 11,
                color: EventStyle.colorFor(item.type),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  String _valueText(EventEntry item) {
    if (item.type == 'death') return 'Lv ${item.level ?? ''}';
    return item.levelChange;
  }

  void _onTap(EventEntry item) {
    if (item.character == null) return;
    dismissKeyboard(context);
    characterCtrl.searchCtrl.text = item.character!;
    Get.toNamed<dynamic>(Routes.character.name);
    characterCtrl.searchCharacter();
  }
}
