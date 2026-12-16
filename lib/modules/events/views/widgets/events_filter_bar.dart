import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import '../../../shared/views/widgets/other/list_page_widgets.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../controllers/events_controller.dart';
import 'events_info_button.dart';

/// Events filters: type + world searchable dropdowns in the DS
/// [FilterBar] shell, as on highscores/online.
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
          fields: <Widget>[_type(), _world()],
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

  Widget _type() => Container(
        width: FilterBarMetrics.fieldWidth(MediaQuery.of(context).size.width),
        margin: const EdgeInsets.only(right: 10),
        child: CustomDropdown<String>(
          loading: eventsCtrl.isLoading.value,
          labelText: 'Type',
          selectedItem: _typeLabel,
          itemList: _types.keys.toList(),
          popupItemBuilder: (_, String? value, __) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 25),
            child: Text(
              value ?? '',
              style: TextStyle(
                fontSize: AppTypography.bodyLarge,
                color: value == _typeLabel
                    ? context.colors.primary
                    : context.colors.textPrimary,
              ),
            ),
          ),
          onChanged: (String? value) async {
            if (value == null || value == _typeLabel) return;
            DsAnalytics.componentSelect('dropdown', 'events_type');
            eventsCtrl.type.value = _types[value]!;
            await _loadEvents();
          },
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

  Widget _searchButton() => FilterActionButton(
      label: 'Search',
      onTap: _search,
      width: _buttonWidth,
      isLoading: eventsCtrl.isLoading.value,
      analyticsLabel: 'events_search');

  Widget _clearButton() => FilterActionButton(
      label: 'Clear',
      onTap: eventsCtrl.isLoading.value ? null : _clearFilters,
      width: _buttonWidth,
      isLoading: eventsCtrl.isLoading.value,
      analyticsLabel: 'events_clear_filters');

  void _clearFilters() {
    eventsCtrl.type.value = 'all';
    eventsCtrl.world.value = World(name: 'All');
    eventsCtrl.searchController.clear();
    _loadEvents();
  }
}
