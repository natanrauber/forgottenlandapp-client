import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../../shared/views/widgets/other/list_page_widgets.dart';
import '../../controllers/online_controller.dart';

class OnlineFilters extends StatefulWidget {
  @override
  State<OnlineFilters> createState() => _OnlineFiltersState();
}

class _OnlineFiltersState extends State<OnlineFilters> {
  final OnlineController onlineCtrl = Get.find<OnlineController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  @override
  Widget build(BuildContext context) => Obx(
        () => Container(
          decoration: BoxDecoration(
            color: context.colors.bgDefault,
            borderRadius: BorderRadius.circular(AppRadius.panel),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              //
              const SizedBox(height: AppSpacing.sm),

              SizedBox(
                height: AppSize.control + AppSpacing.compact,
                child: ScrollFade(
                  builder: (ScrollController controller) => ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.compact, AppSpacing.sm, 0),
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: <Widget>[
                    _world(),
                    _battleyeType(),
                    _location(),
                    _pvpType(),
                    _worldType(),
                  ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              Container(
                height: AppSize.control + AppSpacing.compact,
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.compact, AppSpacing.sm, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(child: _searchBar()),
                    const SizedBox(width: AppSpacing.sm),
                    _searchButton(),
                    if (anyFilterSelected) const SizedBox(width: AppSpacing.sm),
                    if (anyFilterSelected) _clearButton(),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _selectedFilters(),
                  const SizedBox(width: AppSpacing.xl),
                  _amount(),
                ],
              ),

              const SizedBox(height: AppSpacing.md),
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
    bool bigger = false,
    EdgeInsets margin = const EdgeInsets.only(right: AppSpacing.sm),
  }) =>
      Container(
        width: filterDropdownWidth(context),
        margin: margin,
        child: CustomDropdown<T>(
          loading: onlineCtrl.isLoading.value,
          enabled: enabled,
          labelText: labelText,
          selectedItem: selectedItem,
          itemList: itemList,
          popupItemBuilder: (_, T? value, __) => FilterPopupItem(value: value, selectedItem: selectedItem, labelText: labelText, worldAmount: _onlineAmount),
          onChanged: (T? value) {
            if (value == selectedItem) return;
            onChanged?.call(value);
          },
        ),
      );

  int _onlineAmount(World world) {
    int? amount = onlineCtrl.rawList
        .where((HighscoresEntry e) => e.world?.name?.toLowerCase() == world.name?.toLowerCase())
        .toList()
        .length;
    if (world.name == 'All') amount = onlineCtrl.rawList.length;
    return amount;
  }

  Widget _searchBar() => CustomTextField(
        loading: onlineCtrl.isLoading.isTrue,
        label: 'Search',
        controller: onlineCtrl.searchController,
        onEditingComplete: _search,
      );

  void _search() {
    dismissKeyboard(context);
    onlineCtrl.searchController.text = onlineCtrl.searchController.text.trim();
    onlineCtrl.filterList();
  }

  Widget _searchButton() => FilterActionButton(
      label: 'Search', primary: true, onTap: _search, width: (filterDropdownWidth(context) - 10) / 2, isLoading: onlineCtrl.isLoading.value);

  Widget _clearButton() => FilterActionButton(
      label: 'Clear',
      onTap: onlineCtrl.isLoading.value ? null : _clearFilters,
      width: (filterDropdownWidth(context) - 10) / 2,
      isLoading: onlineCtrl.isLoading.value);

  void _clearFilters() {
    onlineCtrl.world.value = World(name: 'All');
    onlineCtrl.battleyeType.value = 'All';
    onlineCtrl.location.value = 'All';
    onlineCtrl.pvpType.value = 'All';
    onlineCtrl.worldType.value = 'All';

    onlineCtrl.enableBattleyeType.value = true;
    onlineCtrl.enableLocation.value = true;
    onlineCtrl.enablePvpType.value = true;
    onlineCtrl.enableWorldType.value = true;

    onlineCtrl.searchController.clear();
    onlineCtrl.filterList();
  }

  Widget _selectedFilters() => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            _selectedFiltersText,
            style: TextStyle(
              color: context.colors.textSecondary,
            ),
          ),
        ),
      );

  String get _selectedFiltersText {
    String? text = 'Filter: Online';

    if (onlineCtrl.world.value.name != 'All') return '$text, ${onlineCtrl.world.value}.';
    if (onlineCtrl.battleyeType.value != 'All') text = '$text, Battleye ${onlineCtrl.battleyeType.value}';
    if (onlineCtrl.location.value != 'All') text = '$text, ${onlineCtrl.location.value}';
    if (onlineCtrl.pvpType.value != 'All') text = '$text, ${onlineCtrl.pvpType.value}';
    if (onlineCtrl.worldType.value != 'All') text = '$text, ${onlineCtrl.worldType.value} World';
    if (onlineCtrl.searchController.text.isNotEmpty) text = '$text, "${onlineCtrl.searchController.text}"';

    return '$text.';
  }

  bool get anyFilterSelected => _selectedFiltersText.contains(',');

  Widget _amount() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Text(
          _amountText,
          style: TextStyle(
            color: context.colors.textSecondary,
          ),
        ),
      );

  String get _amountText => onlineCtrl.filteredList.isEmpty ? '' : '[${onlineCtrl.filteredList.length}]';

  Widget _world() => _dropdown<World>(
        labelText: 'World',
        selectedItem: onlineCtrl.world.value,
        itemList: _worldList,
        onChanged: (World? value) async {
          if (value is World) {
            if (value.name == 'All') {
              onlineCtrl.enableBattleyeType.value = true;
              onlineCtrl.enableLocation.value = true;
              onlineCtrl.enablePvpType.value = true;
              onlineCtrl.enableWorldType.value = true;
            } else {
              onlineCtrl.enableBattleyeType.value = false;
              onlineCtrl.enableLocation.value = false;
              onlineCtrl.enablePvpType.value = false;
              onlineCtrl.enableWorldType.value = false;
            }
            onlineCtrl.world.value = value;
            await onlineCtrl.filterList();
          }
        },
      );

  List<World> get _worldList {
    final List<World> list = List<World>.from(worldsCtrl.list);
    final List<World> removalList = <World>[];

    if (onlineCtrl.battleyeType.value != 'All') {
      for (final World world in worldsCtrl.list) {
        if (onlineCtrl.battleyeType.value != world.battleyeType) removalList.add(world);
      }
    }

    if (onlineCtrl.location.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.location != onlineCtrl.location.value) {
          removalList.add(item);
        }
      }
    }

    if (onlineCtrl.pvpType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.pvpType?.toLowerCase() != onlineCtrl.pvpType.value.toLowerCase()) {
          removalList.add(item);
        }
      }
    }

    if (onlineCtrl.worldType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.worldType?.toLowerCase() != onlineCtrl.worldType.value.toLowerCase()) {
          removalList.add(item);
        }
      }
    }

    list.sort((World a, World b) => _compareWorlds(a, b));
    list.removeWhere((World e) => e.name == 'All');
    list.insert(0, World(name: 'All'));
    removalList.removeWhere((World e) => e.name == 'All');
    return list.where((World e) => !removalList.contains(e)).toList();
  }

  int _compareWorlds(World a, World b) {
    int result = _onlineAmount(b).compareTo(_onlineAmount(a));
    if (result == 0) result = (a.name ?? '').compareTo(b.name ?? '');
    return result;
  }

  Widget _battleyeType() => _dropdown<String>(
        enabled: onlineCtrl.enableBattleyeType.value,
        labelText: 'Battleye Type',
        selectedItem: onlineCtrl.battleyeType.value,
        itemList: LIST.battleyeType,
        onChanged: (String? value) async {
          if (value is String) {
            onlineCtrl.battleyeType.value = value;
            await onlineCtrl.filterList();
          }
        },
      );

  Widget _location() => _dropdown<String>(
        enabled: onlineCtrl.enableLocation.value,
        labelText: 'Location',
        selectedItem: onlineCtrl.location.value,
        itemList: LIST.location,
        onChanged: (String? value) async {
          if (value is String) {
            onlineCtrl.location.value = value;
            await onlineCtrl.filterList();
          }
        },
      );

  Widget _pvpType() => _dropdown<String>(
        enabled: onlineCtrl.enablePvpType.value,
        labelText: 'Pvp Type',
        selectedItem: onlineCtrl.pvpType.value,
        itemList: LIST.pvpType,
        onChanged: (String? value) async {
          if (value is String) {
            onlineCtrl.pvpType.value = value;
            await onlineCtrl.filterList();
          }
        },
      );

  Widget _worldType() => _dropdown<String>(
        enabled: onlineCtrl.enableWorldType.value,
        labelText: 'World Type',
        selectedItem: onlineCtrl.worldType.value,
        itemList: LIST.worldType,
        onChanged: (String? value) async {
          if (value is String) {
            onlineCtrl.worldType.value = value;
            await onlineCtrl.filterList();
          }
        },
      );
}
