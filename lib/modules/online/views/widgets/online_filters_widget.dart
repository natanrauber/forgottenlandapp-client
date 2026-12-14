import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../shared/controllers/worlds_controller.dart';
import '../../../shared/views/widgets/other/filter_sheet_button.dart';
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
        () => FilterBar(
          useThemedBackground: true,
          // World/BattlEye/location/PvP/world-type stay dropdowns:
          // many or long options with popup icons. On narrow screens
          // the secondary filters are also reachable full-width in a
          // solid bottom sheet. Shell/widths: DS FilterBar.
          fields: <Widget>[
            _world(),
            _battleyeType(),
            _location(),
            _pvpType(),
            _worldType(),
          ],
          trailing: MediaQuery.of(context).size.width < AppBreakpoints.compact
              ? Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterSheetButton(
                    title: 'Online filters',
                    analyticsLabel: 'online_filters',
                    hasActiveFilters: _hasActiveSecondaryFilters,
                    sheetBuilder: _filterSheet,
                  ),
                )
              : null,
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
                  if (anyFilterSelected) const SizedBox(width: 10),
                  if (anyFilterSelected) _clearButton(),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _selectedFilters(),
                const SizedBox(width: 20),
                _amount(),
              ],
            ),
          ],
        ),
      );

  bool get _hasActiveSecondaryFilters =>
      onlineCtrl.battleyeType.value != 'All' ||
      onlineCtrl.location.value != 'All' ||
      onlineCtrl.pvpType.value != 'All' ||
      onlineCtrl.worldType.value != 'All';

  Widget _filterSheet(BuildContext context) {
    final double width = MediaQuery.of(context).size.width - 32;
    const EdgeInsets margin = EdgeInsets.only(bottom: 12);
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _battleyeType(width: width, margin: margin),
          _location(width: width, margin: margin),
          _pvpType(width: width, margin: margin),
          _worldType(width: width, margin: EdgeInsets.zero),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    bool enabled = true,
    required String labelText,
    T? selectedItem,
    required List<T>? itemList,
    void Function(T?)? onChanged,
    bool bigger = false,
    EdgeInsets margin = const EdgeInsets.only(right: 10),
    double? width,
  }) =>
      Container(
        width: width ?? _dropdownWidth,
        margin: margin,
        child: CustomDropdown<T>(
          loading: onlineCtrl.isLoading.value,
          enabled: enabled,
          labelText: labelText,
          selectedItem: selectedItem,
          itemList: itemList,
          popupItemBuilder: (_, T? value, __) =>
              _popupItemBuilder(value, enabled, selectedItem, labelText),
          onChanged: (T? value) {
            if (value == selectedItem) return;
            onChanged?.call(value);
          },
        ),
      );

  double get _dropdownWidth =>
      FilterBarMetrics.fieldWidth(MediaQuery.of(context).size.width);

  Widget _popupItemBuilder(dynamic value, bool enabled, dynamic selectedItem,
          String labelText) =>
      Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 8,
          horizontal: 25,
        ),
        child: Row(
          children: <Widget>[
            //
            _popupItemText(value, selectedItem),

            if (value is World) _worldOnlineAmount(value, selectedItem),

            Flexible(child: Container()),

            if (value is World && value.pvpType != null) _pvpTypeIcon(value),
            if (labelText.toLowerCase().contains('pvp')) _pvpTypeIcon(value),

            if (value is World && value.battleyeType != null)
              _battleyeTypeIcon(value),
            if (labelText.toLowerCase().contains('battleye'))
              _battleyeTypeIcon(value),

            if (value is World && value.location != null)
              _locationIcon(value.location),
            if (LIST.location.contains(value)) _locationIcon(value),
          ],
        ),
      );

  Widget _popupItemText(dynamic value, dynamic selectedItem) => Text(
        value.toString(),
        style: TextStyle(
          fontSize: AppTypography.bodyLarge,
          color: _popupItemTextColor(value, selectedItem),
        ),
      );

  Color _popupItemTextColor(dynamic value, dynamic selectedItem) {
    final dynamic a = value;
    final dynamic b = selectedItem;
    if (a is World && b is World)
      return a.name == b.name
          ? context.colors.primary
          : context.colors.textPrimary;
    return a == b ? context.colors.primary : context.colors.textPrimary;
  }

  Widget _worldOnlineAmount(World value, dynamic selectedItem) => Text(
        ' [${_onlineAmount(value)}]',
        style: TextStyle(
          fontSize: AppTypography.bodyLarge,
          color: _worldOnlineAmountTextColor(value, selectedItem),
        ),
      );

  int _onlineAmount(World world) {
    int? amount = onlineCtrl.rawList
        .where((HighscoresEntry e) =>
            e.world?.name?.toLowerCase() == world.name?.toLowerCase())
        .toList()
        .length;
    if (world.name == 'All') amount = onlineCtrl.rawList.length;
    return amount;
  }

  Color _worldOnlineAmountTextColor(dynamic value, dynamic selectedItem) {
    final dynamic a = value;
    final dynamic b = selectedItem;
    if (a is World && b is World)
      return a.name == b.name
          ? context.colors.primary
          : context.colors.textSecondary;
    return a == b ? context.colors.primary : context.colors.textSecondary;
  }

  Widget _infoIcon(
          {required Widget child,
          Color? backgroundColor,
          EdgeInsets? padding}) =>
      Container(
        height: 20,
        width: 20,
        margin: const EdgeInsets.only(left: 4),
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: child,
      );

  Widget _pvpTypeIcon(dynamic value) {
    String image = '${value?.toString().toLowerCase().replaceAll(' ', '_')}';
    if (value is World)
      image = '${value.pvpType?.toLowerCase().replaceAll(' ', '_')}';
    if (image == 'all') return Container();
    return Semantics(
      label: 'PvP type: ${image.replaceAll('_', ' ')}',
      image: true,
      child: ExcludeSemantics(
        child:
            _infoIcon(child: Image.asset('assets/icons/pvp_type/$image.png')),
      ),
    );
  }

  Widget _battleyeTypeIcon(dynamic value) {
    String image = '${value?.toString().toLowerCase().replaceAll(' ', '_')}';
    if (value is World)
      image = '${value.battleyeType?.toLowerCase().replaceAll(' ', '_')}';
    if (image == 'all') return Container();
    return Semantics(
      label: 'BattlEye type: ${image.replaceAll('_', ' ')}',
      image: true,
      child: ExcludeSemantics(
        child: _infoIcon(
            child: Image.asset('assets/icons/battleye_type/$image.png')),
      ),
    );
  }

  Widget _locationIcon(dynamic value) {
    final Map<String, String> map = <String, String>{
      'Europe': 'EU',
      'North America': 'NA',
      'South America': 'SA',
    };
    if (value is! String) return Container();
    if (!map.containsKey(value)) return Container();
    return Semantics(
      label: 'Location: $value',
      image: true,
      child: ExcludeSemantics(
        child: _infoIcon(
          backgroundColor: Colors.black87,
          padding: const EdgeInsets.all(1.5),
          child: SvgImage(asset: 'assets/icons/location/${map[value]}.svg'),
        ),
      ),
    );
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

  Widget _searchButton() => ClickableContainer(
        onTap: _search,
        semanticLabel: 'Search',
        analyticsLabel: 'online_search',
        height: 48,
        constraints: BoxConstraints(minWidth: (_dropdownWidth - 10) / 2),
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
            color: onlineCtrl.isLoading.value
                ? context.colors.textSecondary
                : context.colors.primary,
          ),
        ),
      );

  Widget _clearButton() => ClickableContainer(
        semanticLabel: 'Clear filters',
        analyticsLabel: 'online_clear_filters',
        onTap: onlineCtrl.isLoading.value ? null : _clearFilters,
        height: 48,
        constraints: BoxConstraints(minWidth: (_dropdownWidth - 10) / 2),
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
            color: onlineCtrl.isLoading.value
                ? context.colors.textSecondary
                : context.colors.primary,
          ),
        ),
      );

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
          padding: const EdgeInsets.symmetric(horizontal: 19),
          child: Text(
            _selectedFiltersText,
            style: TextStyle(
              fontSize: AppTypography.caption,
              height: 14 / 11,
              color: context.colors.textSecondary,
            ),
          ),
        ),
      );

  String get _selectedFiltersText {
    String? text = 'Filter: Online';

    if (onlineCtrl.world.value.name != 'All')
      return '$text, ${onlineCtrl.world.value}.';
    if (onlineCtrl.battleyeType.value != 'All')
      text = '$text, Battleye ${onlineCtrl.battleyeType.value}';
    if (onlineCtrl.location.value != 'All')
      text = '$text, ${onlineCtrl.location.value}';
    if (onlineCtrl.pvpType.value != 'All')
      text = '$text, ${onlineCtrl.pvpType.value}';
    if (onlineCtrl.worldType.value != 'All')
      text = '$text, ${onlineCtrl.worldType.value} World';
    if (onlineCtrl.searchController.text.isNotEmpty)
      text = '$text, "${onlineCtrl.searchController.text}"';

    return '$text.';
  }

  bool get anyFilterSelected => _selectedFiltersText.contains(',');

  Widget _amount() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 19),
        child: Text(
          _amountText,
          style: TextStyle(
            fontSize: AppTypography.caption,
            height: 14 / 11,
            color: context.colors.textSecondary,
          ),
        ),
      );

  String get _amountText => onlineCtrl.filteredList.isEmpty
      ? ''
      : '[${onlineCtrl.filteredList.length}]';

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
        if (onlineCtrl.battleyeType.value != world.battleyeType)
          removalList.add(world);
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
        if (item.pvpType?.toLowerCase() !=
            onlineCtrl.pvpType.value.toLowerCase()) {
          removalList.add(item);
        }
      }
    }

    if (onlineCtrl.worldType.value != 'All') {
      for (final World item in worldsCtrl.list) {
        if (item.worldType?.toLowerCase() !=
            onlineCtrl.worldType.value.toLowerCase()) {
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

  Widget _battleyeType({double? width, EdgeInsets? margin}) =>
      _dropdown<String>(
        width: width,
        margin: margin ?? const EdgeInsets.only(right: 10),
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

  Widget _location({double? width, EdgeInsets? margin}) => _dropdown<String>(
        width: width,
        margin: margin ?? const EdgeInsets.only(right: 10),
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

  Widget _pvpType({double? width, EdgeInsets? margin}) => _dropdown<String>(
        width: width,
        margin: margin ?? const EdgeInsets.only(right: 10),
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

  Widget _worldType({double? width, EdgeInsets? margin}) => _dropdown<String>(
        width: width,
        margin: margin ?? const EdgeInsets.only(right: 10),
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
