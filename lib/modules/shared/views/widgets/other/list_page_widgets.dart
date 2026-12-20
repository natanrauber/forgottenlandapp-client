import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';

/// Shared list-page pieces (events / highscores / online) so the three
/// pages cannot drift apart: loading, reload footer, filter buttons.
class PageLoading extends StatelessWidget {
  const PageLoading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
        child: SizedBox(height: 100, width: 100, child: Center(child: LoadingIndicator())),
      );
}

class PageReloadButton extends StatelessWidget {
  const PageReloadButton({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Reload',
        constraints: const BoxConstraints(minWidth: 100, minHeight: 100),
        onPressed: onPressed,
        icon: Icon(CupertinoIcons.refresh, size: AppIconSize.empty, color: context.colors.textSecondary),
      );
}

class FilterActionButton extends StatelessWidget {
  const FilterActionButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.width,
    required this.isLoading,
    this.analyticsLabel,
  });
  final String label;
  final VoidCallback? onTap;
  final double width;
  final bool isLoading;
  final String? analyticsLabel;
  @override
  Widget build(BuildContext context) => ClickableContainer(
        onTap: onTap,
        height: AppSize.control,
        constraints: BoxConstraints(minWidth: width),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isLoading ? context.colors.textSecondary : AppColors.primary,
          ),
        ),
      );
}

/// Search-only top filter bar (books / npcs / creatures), same bgDefault
/// rounded container as the highscores/online filter bars. Debounces
/// typing like the library pages did inline; [header] sits above the
/// search field (creatures category selector).
class SearchFilterBar extends StatefulWidget {
  const SearchFilterBar({
    super.key,
    required this.controller,
    required this.loading,
    required this.onSearch,
    this.header,
  });
  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSearch;
  final Widget? header;
  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  Timer? _timer;
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: context.colors.bgDefault,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md),
        child: Column(
          children: <Widget>[
            if (widget.header != null) ...<Widget>[
              widget.header!,
              const SizedBox(height: AppSpacing.md),
            ],
            CustomTextField(
              loading: widget.loading,
              label: 'Search', primary: true,
              controller: widget.controller,
              onChanged: (_) {
                _timer?.cancel();
                _timer = Timer(const Duration(milliseconds: 250), widget.onSearch);
              },
            ),
          ],
        ),
      );
}

/// Dropdown width shared by the bazaar / highscores / online filter
/// bars: 2-up under 460, 3-up under 630, 4-up capped at the menu
/// breakpoint.
double filterDropdownWidth(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;
  if (width < 460) return (width - 42) / 2;
  if (width < 630) return (width - 52) / 3;
  if (width < AppBreakpoints.menu) return (width - 62) / 4;
  return (AppBreakpoints.menu - 62) / 4;
}

/// Popup row shared by the filter dropdowns: label, optional world
/// amount, and pvp/battleye/location icons.
class FilterPopupItem extends StatelessWidget {
  const FilterPopupItem({
    super.key,
    required this.value,
    required this.selectedItem,
    required this.labelText,
    this.worldAmount,
  });

  final dynamic value;
  final dynamic selectedItem;
  final String labelText;
  final int Function(World world)? worldAmount;

  bool get _selected =>
      value is World && selectedItem is World ? value.name == selectedItem.name : value == selectedItem;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 25),
        child: Row(
          children: <Widget>[
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: AppTypography.title,
                color: _selected ? AppColors.primary : context.colors.textPrimary,
              ),
            ),
            if (value is World && worldAmount != null)
              Text(
                ' [${worldAmount!(value as World)}]',
                style: TextStyle(
                  fontSize: AppTypography.title,
                  color: _selected ? AppColors.primary : context.colors.textSecondary,
                ),
              ),
            Flexible(child: Container()),
            if (value is World && value.pvpType != null) _icon('pvp_type', value.pvpType),
            if (labelText.toLowerCase().contains('pvp')) _icon('pvp_type', value),
            if (value is World && value.battleyeType != null) _icon('battleye_type', value.battleyeType),
            if (labelText.toLowerCase().contains('battleye')) _icon('battleye_type', value),
            if (value is World && value.location != null) _locationIcon(value.location),
            if (LIST.location.contains(value)) _locationIcon(value),
          ],
        ),
      );

  Widget _infoIcon({required Widget child, Color? backgroundColor, EdgeInsets? padding}) => Container(
        height: 20,
        width: 20,
        margin: const EdgeInsets.only(left: AppSpacing.xs),
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: child,
      );

  Widget _icon(String kind, dynamic type) {
    final String image = type.toString().toLowerCase().replaceAll(' ', '_');
    if (image == 'all') return Container();
    return _infoIcon(child: Image.asset('assets/icons/$kind/$image.png'));
  }

  Widget _locationIcon(dynamic location) {
    const Map<String, String> map = <String, String>{
      'Europe': 'EU',
      'North America': 'NA',
      'South America': 'SA',
    };
    if (location is! String || !map.containsKey(location)) return Container();
    return _infoIcon(
      backgroundColor: AppColors.black87,
      padding: const EdgeInsets.all(1.5),
      child: SvgImage(asset: 'assets/icons/location/${map[location]}.svg'),
    );
  }
}
