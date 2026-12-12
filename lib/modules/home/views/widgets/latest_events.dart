import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../../utils/utils.dart';
import '../../../character/controllers/character_controller.dart';
import '../../../events/models/event_entry.dart';
import '../../controllers/home_controller.dart';

/// "Latest events" card on the home page: the 5 most recent character
/// events (advancements, deaths, regressions), reusing the design system's
/// EventStyle/StatusBadge so it matches the Events page cards. "View all"
/// opens the full feed; tapping a row opens the character page.
class LatestEvents extends StatefulWidget {
  @override
  State<LatestEvents> createState() => _LatestEventsState();
}

class _LatestEventsState extends State<LatestEvents> {
  final HomeController homeCtrl = Get.find<HomeController>();
  final CharacterController characterCtrl = Get.find<CharacterController>();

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
                    for (int i = 0; i < homeCtrl.latestEvents.length; i++) _row(i, homeCtrl.latestEvents[i]),
                  ],
                );
              },
            ),
          ),
        ),
      );

  Widget _empty() => ClickableContainer(
        onTap: homeCtrl.getLatestEvents,
        height: 100,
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

  Widget _row(int index, EventEntry item) {
    final Color typeColor = EventStyle.colorFor(item.type);
    return ClickableContainer(
      onTap: () => _onTap(item),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      color: index.isEven ? AppColors.bgPaper : AppColors.bgPaper.withValues(alpha: 0.5),
      hoverColor: AppColors.bgHover,
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: typeColor, width: 3)),
      ),
      child: Row(
        children: <Widget>[
          StatusBadge(
            icon: EventStyle.iconFor(item.type),
            color: typeColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.character ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(height: 1),
                ),
                const SizedBox(height: 2),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: item.label,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: typeColor,
                        ),
                      ),
                      TextSpan(text: ' · ${item.levelChange} · ${item.world ?? ''}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Lv ${item.level ?? ''}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  void _onTap(EventEntry item) {
    if (item.character == null) return;
    dismissKeyboard(context);
    characterCtrl.searchCtrl.text = item.character!;
    Get.toNamed<dynamic>(Routes.character.name);
    characterCtrl.searchCharacter();
  }
}
