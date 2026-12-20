import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../../shared/views/widgets/other/list_page_widgets.dart';
import '../../controllers/bazaar_controller.dart';

class BazaarFilters extends StatefulWidget {
  @override
  State<BazaarFilters> createState() => _BazaarFiltersState();
}

class _BazaarFiltersState extends State<BazaarFilters> {
  final BazaarController bazaarCtrl = Get.find<BazaarController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  Timer timer = Timer(Duration.zero, () {});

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
    EdgeInsets margin = const EdgeInsets.only(right: AppSpacing.sm),
  }) =>
      Container(
        width: filterDropdownWidth(context),
        margin: margin,
        child: CustomDropdown<T>(
          loading: bazaarCtrl.isLoading.value,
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
    int? amount = bazaarCtrl.auctionList
        .where((Auction e) => e.world?.name?.toLowerCase() == world.name?.toLowerCase())
        .toList()
        .length;
    if (world.name == 'All') amount = bazaarCtrl.auctionList.length;
    return amount;
  }

  Widget _searchBar() => CustomTextField(
        loading: bazaarCtrl.isLoading.isTrue,
        label: 'Search',
        controller: bazaarCtrl.searchController,
        onEditingComplete: _search,
      );

  void _search() {
    dismissKeyboard(context);
    bazaarCtrl.searchController.text = bazaarCtrl.searchController.text.trim();
    bazaarCtrl.filterList();
  }

  Widget _searchButton() => FilterActionButton(
        label: 'Search', primary: true,
        onTap: _search,
        width: (filterDropdownWidth(context) - 10) / 2,
        isLoading: bazaarCtrl.isLoading.value,
      );

  Widget _clearButton() => FilterActionButton(
        label: 'Clear',
        onTap: bazaarCtrl.isLoading.value ? null : _clearFilters,
        width: (filterDropdownWidth(context) - 10) / 2,
        isLoading: bazaarCtrl.isLoading.value,
      );

  void _clearFilters() {
    bazaarCtrl.world.value = World(name: 'All');
    bazaarCtrl.battleyeType.value = 'All';
    bazaarCtrl.location.value = 'All';
    bazaarCtrl.pvpType.value = 'All';
    bazaarCtrl.worldType.value = 'All';

    bazaarCtrl.enableBattleyeType.value = true;
    bazaarCtrl.enableLocation.value = true;
    bazaarCtrl.enablePvpType.value = true;
    bazaarCtrl.enableWorldType.value = true;

    bazaarCtrl.searchController.clear();

    bazaarCtrl.getAuctions();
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
    String? text = 'Filter: Char Bazaar';

    if (bazaarCtrl.world.value.name != 'All') return '$text, ${bazaarCtrl.world.value}.';
    if (bazaarCtrl.battleyeType.value != 'All') text = '$text, Battleye ${bazaarCtrl.battleyeType.value}';
    if (bazaarCtrl.location.value != 'All') text = '$text, ${bazaarCtrl.location.value}';
    if (bazaarCtrl.pvpType.value != 'All') text = '$text, ${bazaarCtrl.pvpType.value}';
    if (bazaarCtrl.worldType.value != 'All') text = '$text, ${bazaarCtrl.worldType.value} World';
    if (bazaarCtrl.searchController.text.isNotEmpty) text = '$text, "${bazaarCtrl.searchController.text}"';

    return '$text.';
  }

  bool get anyFilterSelected => _selectedFiltersText.contains(',');

  Widget _amount() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Text(
          _amountText,
          style: TextStyle(
            fontSize: AppTypography.body,
            color: context.colors.textSecondary,
          ),
        ),
      );

  String get _amountText => bazaarCtrl.filteredList.isEmpty ? '' : '[${bazaarCtrl.filteredList.length}]';

  Widget _world() => _dropdown<World>(
        labelText: 'World',
        selectedItem: bazaarCtrl.world.value,
        itemList: _worldList,
        onChanged: (World? value) async {
          if (value is World) {
            if (value.name == 'All') {
              bazaarCtrl.enableBattleyeType.value = true;
              bazaarCtrl.enableLocation.value = true;
              bazaarCtrl.enablePvpType.value = true;
              bazaarCtrl.enableWorldType.value = true;
            } else {
              bazaarCtrl.enableBattleyeType.value = false;
              bazaarCtrl.enableLocation.value = false;
              bazaarCtrl.enablePvpType.value = false;
              bazaarCtrl.enableWorldType.value = false;
            }
            bazaarCtrl.world.value = value;
            await bazaarCtrl.filterList();
          }
        },
      );

  List<World> get _worldList {
    final List<World> list = List<World>.from(worldsCtrl.list);
    final List<World> removalList = <World>[];

    if (bazaarCtrl.battleyeType.value != 'All') {
      for (final World world in worldsCtrl.list) {
        if (bazaarCtrl.battleyeType.value != world.battleyeType) removalList.add(world);
      }
    }

    if (bazaarCtrl.location.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.location != bazaarCtrl.location.value) {
          removalList.add(item);
        }
      }
    }

    if (bazaarCtrl.pvpType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.pvpType?.toLowerCase() != bazaarCtrl.pvpType.value.toLowerCase()) {
          removalList.add(item);
        }
      }
    }

    if (bazaarCtrl.worldType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.worldType?.toLowerCase() != bazaarCtrl.worldType.value.toLowerCase()) {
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
        enabled: bazaarCtrl.enableBattleyeType.value,
        labelText: 'Battleye Type',
        selectedItem: bazaarCtrl.battleyeType.value,
        itemList: LIST.battleyeType,
        onChanged: (String? value) async {
          if (value is String) {
            bazaarCtrl.battleyeType.value = value;
            await bazaarCtrl.filterList();
          }
        },
      );

  Widget _location() => _dropdown<String>(
        enabled: bazaarCtrl.enableLocation.value,
        labelText: 'Location',
        selectedItem: bazaarCtrl.location.value,
        itemList: LIST.location,
        onChanged: (String? value) async {
          if (value is String) {
            bazaarCtrl.location.value = value;
            await bazaarCtrl.filterList();
          }
        },
      );

  Widget _pvpType() => _dropdown<String>(
        enabled: bazaarCtrl.enablePvpType.value,
        labelText: 'Pvp Type',
        selectedItem: bazaarCtrl.pvpType.value,
        itemList: LIST.pvpType,
        onChanged: (String? value) async {
          if (value is String) {
            bazaarCtrl.pvpType.value = value;
            await bazaarCtrl.filterList();
          }
        },
      );

  Widget _worldType() => _dropdown<String>(
        enabled: bazaarCtrl.enableWorldType.value,
        labelText: 'World Type',
        selectedItem: bazaarCtrl.worldType.value,
        itemList: LIST.worldType,
        onChanged: (String? value) async {
          if (value is String) {
            bazaarCtrl.worldType.value = value;
            await bazaarCtrl.filterList();
          }
        },
      );
}
