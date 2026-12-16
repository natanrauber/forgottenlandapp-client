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
          child: Column(
            children: <Widget>[
              Row(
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
              const SizedBox(height: 5),
              SizedBox(
                height: 53,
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

extension _EventsSearch on _EventsFilterBarState {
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
    DsAnalytics.componentTap('button', 'events_search');
    dismissKeyboard(context);
    eventsCtrl.searchController.text = eventsCtrl.searchController.text.trim();
    eventsCtrl.loadEvents();
  }

  double get _buttonWidth {
    final double width = MediaQuery.of(context).size.width;
    if (width < 460) return (width - 42) / 4;
    if (width < 630) return (width - 52) / 6;
    return 80;
  }

  Widget _searchButton() => ClickableContainer(
        onTap: _search,
        height: 48,
        constraints: BoxConstraints(minWidth: _buttonWidth),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        color: AppColors.bgPaper,
        hoverColor: AppColors.bgDefault,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Text(
          'Search',
          style: TextStyle(
            color: eventsCtrl.isLoading.value
                ? AppColors.textSecondary
                : AppColors.primary,
          ),
        ),
      );

  Widget _clearButton() => ClickableContainer(
        onTap: eventsCtrl.isLoading.value ? null : _clearFilters,
        height: 48,
        constraints: BoxConstraints(minWidth: _buttonWidth),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        color: AppColors.bgPaper,
        hoverColor: AppColors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Text(
          'Clear',
          style: TextStyle(
            color: eventsCtrl.isLoading.value
                ? AppColors.textSecondary
                : AppColors.primary,
          ),
        ),
      );

  void _clearFilters() {
    DsAnalytics.componentTap('button', 'events_clear_filters');
    eventsCtrl.type.value = 'all';
    eventsCtrl.world.value = World(name: 'All');
    eventsCtrl.searchController.clear();
    eventsCtrl.loadEvents();
  }
}
