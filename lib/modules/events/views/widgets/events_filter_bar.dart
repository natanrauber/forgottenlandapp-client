import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../controllers/events_controller.dart';
import 'events_info_button.dart';

class EventsFilterBar extends StatefulWidget {
  @override
  State<EventsFilterBar> createState() => _EventsFilterBarState();
}

class _EventsFilterBarState extends State<EventsFilterBar> {
  final EventsController eventsCtrl = Get.find<EventsController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  static const Map<String, String> _typeLabels = <String, String>{
    'all': 'All',
    'advancement': 'Level up',
    'regression': 'Level down',
    'death': 'Death',
  };

  Future<void> _loadEvents() async {
    await eventsCtrl.loadEvents();
  }

  @override
  Widget build(BuildContext context) => Obx(
        () => Container(
          decoration: BoxDecoration(
            color: AppColors.bgDefault,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              //
              const SizedBox(height: 11),

              SizedBox(
                height: 53,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 5, 16, 0),
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        children: <Widget>[
                          _world(),
                          _type(),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(right: 14, top: 5),
                      child: EventsInfoButton(size: 18),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      );

  Widget _dropdown<T>({
    bool enabled = true,
    required String labelText,
    T? selectedItem,
    required List<T>? itemList,
    void Function(T?)? onChanged,
    EdgeInsets margin = const EdgeInsets.only(right: 10),
  }) =>
      Container(
        width: _dropdownWidth,
        margin: margin,
        child: CustomDropdown<T>(
          loading: eventsCtrl.isLoading.value,
          enabled: enabled,
          labelText: labelText,
          selectedItem: selectedItem,
          itemList: itemList,
          popupItemBuilder: (_, T? value, __) => _popupItemBuilder(value, selectedItem),
          onChanged: (T? value) {
            if (value == selectedItem) return;
            onChanged?.call(value);
          },
        ),
      );

  double get _dropdownWidth {
    final double width = MediaQuery.of(context).size.width;
    if (width < 460) return (width - 42) / 2;
    if (width < 630) return (width - 52) / 3;
    if (width < 800) return (width - 62) / 4;
    return (800 - 62) / 4;
  }

  Widget _popupItemBuilder(dynamic value, dynamic selectedItem) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 8,
          horizontal: 25,
        ),
        child: Text(
          value.toString(),
          style: TextStyle(
            fontSize: AppTypography.bodyLarge,
            color: _popupItemTextColor(value, selectedItem),
          ),
        ),
      );

  Color _popupItemTextColor(dynamic value, dynamic selectedItem) {
    if (value is World && selectedItem is World) {
      return value.name == selectedItem.name ? AppColors.primary : AppColors.textPrimary;
    }
    return value == selectedItem ? AppColors.primary : AppColors.textPrimary;
  }

  Widget _world() => _dropdown<World>(
        labelText: 'World',
        selectedItem: eventsCtrl.world.value,
        itemList: worldsCtrl.list,
        onChanged: (World? value) async {
          if (value is World) {
            eventsCtrl.world.value = value;
            await _loadEvents();
          }
        },
      );

  Widget _type() => _dropdown<String>(
        labelText: 'Type',
        selectedItem: _typeLabels[eventsCtrl.type.value],
        itemList: _typeLabels.values.toList(),
        onChanged: (String? value) async {
          if (value is! String) return;
          final String type = _typeLabels.entries.firstWhere((MapEntry<String, String> e) => e.value == value).key;
          eventsCtrl.type.value = type;
          await _loadEvents();
        },
      );
}
