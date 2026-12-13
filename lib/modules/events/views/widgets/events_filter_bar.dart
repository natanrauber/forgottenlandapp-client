import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../controllers/events_controller.dart';
import 'events_info_button.dart';

/// Events filters (Phase D): the type switch is a segmented control
/// (All/Level up/Level down/Death — few, short, mutually exclusive),
/// while world stays a searchable dropdown (many options). Shell and
/// field width come from the DS [FilterBar]/[FilterBarMetrics].
class EventsFilterBar extends StatefulWidget {
  @override
  State<EventsFilterBar> createState() => _EventsFilterBarState();
}

class _EventsFilterBarState extends State<EventsFilterBar> {
  final EventsController eventsCtrl = Get.find<EventsController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  Future<void> _loadEvents() async {
    await eventsCtrl.loadEvents();
  }

  @override
  Widget build(BuildContext context) => Obx(
        () => FilterBar(
          useThemedBackground: true,
          header: AppSegmentedControl<String>(
            semanticLabel: 'Event type',
            analyticsLabel: 'events_type',
            enabled: !eventsCtrl.isLoading.value,
            selected: eventsCtrl.type.value,
            onChanged: (String type) async {
              eventsCtrl.type.value = type;
              await _loadEvents();
            },
            segments: const <AppSegment<String>>[
              AppSegment<String>(
                value: 'all',
                label: 'All',
                semanticLabel: 'All events',
              ),
              AppSegment<String>(
                value: 'advancement',
                label: 'Level up',
                semanticLabel: 'Level up events',
              ),
              AppSegment<String>(
                value: 'regression',
                label: 'Level down',
                semanticLabel: 'Level down events',
              ),
              AppSegment<String>(
                value: 'death',
                label: 'Death',
                semanticLabel: 'Death events',
              ),
            ],
          ),
          fields: <Widget>[_world()],
          trailing: const Padding(
            padding: EdgeInsets.only(right: 14, top: 5),
            child: EventsInfoButton(size: 18),
          ),
        ),
      );

  Widget _world() => Container(
        width: FilterBarMetrics.fieldWidth(MediaQuery.of(context).size.width),
        margin: const EdgeInsets.only(right: 10),
        child: CustomDropdown<World>(
          loading: eventsCtrl.isLoading.value,
          labelText: 'World',
          selectedItem: eventsCtrl.world.value,
          itemList: worldsCtrl.list,
          popupItemBuilder: (_, World? value, __) =>
              _popupItemBuilder(value, eventsCtrl.world.value),
          onChanged: (World? value) async {
            if (value == eventsCtrl.world.value) return;
            if (value is World) {
              eventsCtrl.world.value = value;
              await _loadEvents();
            }
          },
        ),
      );

  Widget _popupItemBuilder(World? value, World? selectedItem) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 8,
          horizontal: 25,
        ),
        child: Text(
          value.toString(),
          style: TextStyle(
            fontSize: AppTypography.bodyLarge,
            color: value?.name == selectedItem?.name
                ? context.colors.primary
                : context.colors.textPrimary,
          ),
        ),
      );
}
