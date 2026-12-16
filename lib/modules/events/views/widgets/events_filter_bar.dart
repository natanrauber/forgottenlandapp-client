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
          below: <Widget>[
            const SizedBox(height: 5),
            Container(
              height: 53,
              padding: const EdgeInsets.fromLTRB(16, 5, 16, 0),
              child: Row(
                children: <Widget>[
                  Expanded(child: _searchBar()),
                  const SizedBox(width: 10),
                  _searchButton(),
                  if (_anyFilterSelected) const SizedBox(width: 10),
                  if (_anyFilterSelected) _clearButton(),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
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

  bool get _anyFilterSelected =>
      eventsCtrl.type.value != 'all' ||
      eventsCtrl.world.value.name != 'All' ||
      eventsCtrl.searchController.text.trim().isNotEmpty;

  Widget _searchBar() => CustomTextField(
        loading: eventsCtrl.isLoading.isTrue,
        label: 'Search',
        controller: eventsCtrl.searchController,
        onEditingComplete: _search,
      );

  void _search() {
    dismissKeyboard(context);
    eventsCtrl.searchController.text = eventsCtrl.searchController.text.trim();
    _loadEvents();
  }

  double get _buttonWidth =>
      (FilterBarMetrics.fieldWidth(MediaQuery.of(context).size.width) - 10) / 2;

  Widget _searchButton() => ClickableContainer(
        onTap: _search,
        semanticLabel: 'Search',
        analyticsLabel: 'events_search',
        height: 48,
        constraints: BoxConstraints(minWidth: _buttonWidth),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgDefault,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
        ),
        child: Text(
          'Search',
          style: TextStyle(
            color: eventsCtrl.isLoading.value
                ? context.colors.textSecondary
                : context.colors.primary,
          ),
        ),
      );

  Widget _clearButton() => ClickableContainer(
        semanticLabel: 'Clear filters',
        analyticsLabel: 'events_clear_filters',
        onTap: eventsCtrl.isLoading.value ? null : _clearFilters,
        height: 48,
        constraints: BoxConstraints(minWidth: _buttonWidth),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
        ),
        child: Text(
          'Clear',
          style: TextStyle(
            color: eventsCtrl.isLoading.value
                ? context.colors.textSecondary
                : context.colors.primary,
          ),
        ),
      );

  void _clearFilters() {
    eventsCtrl.type.value = 'all';
    eventsCtrl.world.value = World(name: 'All');
    eventsCtrl.searchController.clear();
    _loadEvents();
  }
}
