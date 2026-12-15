import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../controllers/events_controller.dart';
import 'events_info_button.dart';

/// Events filters in the master highscores filter-bar idiom: bgDefault
/// rounded bar with searchable dropdowns (type + world).
class EventsFilterBar extends StatefulWidget {
  @override
  State<EventsFilterBar> createState() => _EventsFilterBarState();
}

class _EventsFilterBarState extends State<EventsFilterBar> {
  final EventsController eventsCtrl = Get.find<EventsController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  static const Map<String, String> _types = <String, String>{
    'All': 'all',
    'Level up': 'advancement',
    'Level down': 'regression',
    'Death': 'death',
  };

  String get _typeLabel => _types.entries
      .firstWhere(
          (MapEntry<String, String> e) => e.value == eventsCtrl.type.value)
      .key;

  @override
  Widget build(BuildContext context) => Obx(
        () => Container(
          decoration: BoxDecoration(
            color: AppColors.bgDefault,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: _type()),
              const SizedBox(width: 10),
              Expanded(child: _world()),
              const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: EventsInfoButton(size: 18)),
            ],
          ),
        ),
      );

  Widget _type() => CustomDropdown<String>(
        loading: eventsCtrl.isLoading.value,
        labelText: 'Type',
        selectedItem: _typeLabel,
        itemList: _types.keys.toList(),
        popupItemBuilder: (_, String? value, __) =>
            _popupItem(value, _typeLabel),
        onChanged: (String? value) async {
          if (value == null || value == _typeLabel) return;
          DsAnalytics.componentSelect('dropdown', 'events_type');
          eventsCtrl.type.value = _types[value]!;
          await eventsCtrl.loadEvents();
        },
      );

  Widget _world() => CustomDropdown<World>(
        loading: eventsCtrl.isLoading.value,
        labelText: 'World',
        selectedItem: eventsCtrl.world.value,
        itemList: worldsCtrl.list,
        popupItemBuilder: (_, World? value, __) =>
            _popupItem(value?.name, eventsCtrl.world.value.name),
        onChanged: (World? value) async {
          if (value == null || value == eventsCtrl.world.value) return;
          DsAnalytics.componentSelect('dropdown', 'events_world');
          eventsCtrl.world.value = value;
          await eventsCtrl.loadEvents();
        },
      );

  Widget _popupItem(String? value, String? selected) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 25),
        child: Text(
          value ?? '',
          style: TextStyle(
            fontSize: 14,
            color:
                value == selected ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      );
}
