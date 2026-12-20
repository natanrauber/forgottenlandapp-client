import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../../shared/views/widgets/other/list_page_widgets.dart';
import '../../controllers/highscores_controller.dart';

class HighscoresFilterBar extends StatefulWidget {
  @override
  State<HighscoresFilterBar> createState() => _HighscoresFilterBarState();
}

class _HighscoresFilterBarState extends State<HighscoresFilterBar> {
  final HighscoresController highscoresCtrl = Get.find<HighscoresController>();
  final WorldsController worldsCtrl = Get.find<WorldsController>();

  Future<void> _loadHighscores({bool newPage = false}) async {
    if (highscoresCtrl.supporters.isEmpty) await highscoresCtrl.getSupporters();
    if (highscoresCtrl.hidden.isEmpty) await highscoresCtrl.getHidden();
    await highscoresCtrl.loadHighscores(newPage: newPage);
  }

  @override
  Widget build(BuildContext context) => Obx(
        () => Container(
          decoration: BoxDecoration(
            color: context.colors.bgDefault,
            borderRadius: BorderRadius.circular(AppRadius.card),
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
                    _category(),
                    _timeframe(),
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
              _selectedFilters(),

              if (highscoresCtrl.rankLastUpdate != null) const SizedBox(height: AppSpacing.xs),
              if (highscoresCtrl.rankLastUpdate != null) _lastUpdated(),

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
          loading: highscoresCtrl.isLoading.value,
          enabled: enabled,
          labelText: labelText,
          selectedItem: selectedItem,
          itemList: itemList,
          popupItemBuilder: (_, T? value, __) => FilterPopupItem(value: value, selectedItem: selectedItem, labelText: labelText),
          onChanged: (T? value) {
            if (value == selectedItem) return;
            onChanged?.call(value);
          },
        ),
      );

  Widget _searchBar() => CustomTextField(
        loading: highscoresCtrl.isLoading.isTrue,
        label: 'Search',
        controller: highscoresCtrl.searchController,
        onEditingComplete: _search,
      );

  void _search() {
    dismissKeyboard(context);
    highscoresCtrl.searchController.text = highscoresCtrl.searchController.text.trim();
    highscoresCtrl.filterList();
  }

  Widget _searchButton() => FilterActionButton(
        label: 'Search', primary: true,
        onTap: _search,
        width: (filterDropdownWidth(context) - 10) / 2,
        isLoading: highscoresCtrl.isLoading.value,
      );

  Widget _clearButton() => FilterActionButton(
        label: 'Clear',
        onTap: highscoresCtrl.isLoading.value ? null : _clearFilters,
        width: (filterDropdownWidth(context) - 10) / 2,
        isLoading: highscoresCtrl.isLoading.value,
      );

  void _clearFilters() {
    highscoresCtrl.world.value = World(name: 'All');
    highscoresCtrl.battleyeType.value = 'All';
    highscoresCtrl.location.value = 'All';
    highscoresCtrl.pvpType.value = 'All';
    highscoresCtrl.worldType.value = 'All';

    highscoresCtrl.enableBattleyeType.value = true;
    highscoresCtrl.enableLocation.value = true;
    highscoresCtrl.enablePvpType.value = true;
    highscoresCtrl.enableWorldType.value = true;

    highscoresCtrl.searchController.clear();

    _loadHighscores();
  }

  Widget _selectedFilters() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Text(
          _selectedFiltersText,
          style: TextStyle(
            fontSize: AppTypography.small,
            color: context.colors.textSecondary,
          ),
        ),
      );

  String get _selectedFiltersText {
    String? text = 'Filter: ${highscoresCtrl.category.value}';

    if (highscoresCtrl.category.value == 'Experience gained') text = '$text, ${highscoresCtrl.timeframe.value}';
    if (highscoresCtrl.category.value == 'Online time') text = '$text, ${highscoresCtrl.timeframe.value}';
    if (highscoresCtrl.world.value.name != 'All') return '$text, ${highscoresCtrl.world.value}.';
    if (highscoresCtrl.battleyeType.value != 'All') text = '$text, Battleye ${highscoresCtrl.battleyeType.value}';
    if (highscoresCtrl.location.value != 'All') text = '$text, ${highscoresCtrl.location.value}';
    if (highscoresCtrl.pvpType.value != 'All') text = '$text, ${highscoresCtrl.pvpType.value}';
    if (highscoresCtrl.worldType.value != 'All') text = '$text, ${highscoresCtrl.worldType.value} World';
    if (highscoresCtrl.searchController.text.isNotEmpty) text = '$text, "${highscoresCtrl.searchController.text}"';

    return '$text.';
  }

  bool get anyFilterSelected {
    if (highscoresCtrl.category.value == 'Experience gained') return _selectedFiltersText.split(',').length > 2;
    if (highscoresCtrl.category.value == 'Online time') return _selectedFiltersText.split(',').length > 2;
    return _selectedFiltersText.contains(',');
  }

  Widget _lastUpdated() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Text(
          'Updated: ${highscoresCtrl.rankLastUpdate?.replaceAll('-', '.')}',
          style: TextStyle(
            fontSize: AppTypography.small,
            color: context.colors.textSecondary,
          ),
        ),
      );

  Widget _category() => _dropdown<String>(
        labelText: 'Category',
        selectedItem: highscoresCtrl.category.value,
        itemList: LIST.category,
        onChanged: (String? value) async {
          if (value is! String) return;
          if (value == 'Experience gained' || value == 'Online time') {
            final String category = value.toLowerCase().replaceAll(' ', '');
            final String timeframe = highscoresCtrl.timeframe.value.toLowerCase().replaceAll(' ', '');
            return Get.toNamed('/highscores/$category/$timeframe');
          }
          return Get.toNamed('/highscores/${value.toLowerCase().replaceAll(' ', '')}');
        },
      );

  Widget _timeframe() => Obx(
        () {
          final String category = highscoresCtrl.category.value;
          if (category != 'Experience gained' && category != 'Online time') return Container();
          return _dropdown<String>(
            labelText: 'Timeframe',
            selectedItem: highscoresCtrl.timeframe.value,
            itemList: LIST.timeframe,
            onChanged: (String? value) async {
              if (value is! String) return;
              final String category = highscoresCtrl.category.value.toLowerCase().replaceAll(' ', '');
              final String timeframe = value.toLowerCase().replaceAll(' ', '');
              Get.toNamed<dynamic>('/highscores/$category/$timeframe');
            },
          );
        },
      );

  Widget _world() => _dropdown<World>(
        labelText: 'World',
        selectedItem: highscoresCtrl.world.value,
        itemList: _worldList,
        onChanged: (World? value) async {
          if (value is World) {
            if (value.name == 'All') {
              highscoresCtrl.enableBattleyeType.value = true;
              highscoresCtrl.enableLocation.value = true;
              highscoresCtrl.enablePvpType.value = true;
              highscoresCtrl.enableWorldType.value = true;
            } else {
              highscoresCtrl.enableBattleyeType.value = false;
              highscoresCtrl.enableLocation.value = false;
              highscoresCtrl.enablePvpType.value = false;
              highscoresCtrl.enableWorldType.value = false;
            }
            highscoresCtrl.world.value = value;
            await _loadHighscores();
          }
        },
      );

  List<World> get _worldList {
    final List<World> list = List<World>.from(worldsCtrl.list);
    final List<World> removalList = <World>[];

    if (highscoresCtrl.battleyeType.value != 'All') {
      for (final World world in worldsCtrl.list) {
        if (highscoresCtrl.battleyeType.value != world.battleyeType) removalList.add(world);
      }
    }

    if (highscoresCtrl.location.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.location != highscoresCtrl.location.value) {
          removalList.add(item);
        }
      }
    }

    if (highscoresCtrl.pvpType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.pvpType?.toLowerCase() != highscoresCtrl.pvpType.value.toLowerCase()) {
          removalList.add(item);
        }
      }
    }

    if (highscoresCtrl.worldType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.worldType?.toLowerCase() != highscoresCtrl.worldType.value.toLowerCase()) {
          removalList.add(item);
        }
      }
    }

    removalList.removeWhere((World e) => e.name == 'All');

    return list.where((World e) => !removalList.contains(e)).toList();
  }

  Widget _battleyeType() => _dropdown<String>(
        enabled: highscoresCtrl.enableBattleyeType.value,
        labelText: 'Battleye Type',
        selectedItem: highscoresCtrl.battleyeType.value,
        itemList: LIST.battleyeType,
        onChanged: (String? value) async {
          if (value is String) {
            highscoresCtrl.battleyeType.value = value;
            highscoresCtrl.filterList();
          }
        },
      );

  Widget _location() => _dropdown<String>(
        enabled: highscoresCtrl.enableLocation.value,
        labelText: 'Location',
        selectedItem: highscoresCtrl.location.value,
        itemList: LIST.location,
        onChanged: (String? value) async {
          if (value is String) {
            highscoresCtrl.location.value = value;
            await highscoresCtrl.filterList();
          }
        },
      );

  Widget _pvpType() => _dropdown<String>(
        enabled: highscoresCtrl.enablePvpType.value,
        labelText: 'Pvp Type',
        selectedItem: highscoresCtrl.pvpType.value,
        itemList: LIST.pvpType,
        onChanged: (String? value) async {
          if (value is String) {
            highscoresCtrl.pvpType.value = value;
            await highscoresCtrl.filterList();
          }
        },
      );

  Widget _worldType() => _dropdown<String>(
        margin: EdgeInsets.zero,
        enabled: highscoresCtrl.enableWorldType.value,
        labelText: 'World Type',
        selectedItem: highscoresCtrl.worldType.value,
        itemList: LIST.worldType,
        onChanged: (String? value) async {
          if (value is String) {
            highscoresCtrl.worldType.value = value;
            await highscoresCtrl.filterList();
          }
        },
      );
}
