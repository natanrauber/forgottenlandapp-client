import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';

import '../../../shared/views/widgets/other/blinking_circle.dart';

/// One overview row: shared layout in OverviewWidget, dedicated
/// leading widget (rank for highscores, icon for events).
class OverviewRow {
  const OverviewRow({
    required this.leading,
    required this.name,
    this.world,
    required this.value,
    this.valueColor,
    this.trailing,
    this.bar,
  });

  final Widget leading;
  final String name;
  final String? world;
  final String value;
  final Color? valueColor;
  final Widget? trailing;
  final Widget? bar;
}

class OverviewWidget extends StatefulWidget {
  const OverviewWidget({
    super.key,
    required this.isEnabled,
    required this.isLoading,
    required this.title,
    required this.onTap,
    required this.list,
    this.customValueText,
    this.showBar = false,
    this.barColorFirst = AppColors.blue,
    this.barColorLast = AppColors.blue,
    this.topValue,
    this.titleTrailing,
    this.customRows,
  });

  final bool isEnabled;
  final bool isLoading;
  final String title;
  final dynamic Function()? onTap;
  final List<HighscoresEntry> list;
  final String Function(HighscoresEntry item)? customValueText;
  final bool showBar;
  final Color barColorFirst;
  final Color barColorLast;
  final int? topValue;
  final Widget? titleTrailing;
  // Rows that are not HighscoresEntry (e.g. Latest events) reuse the
  // same item builder/spacing; only the leading widget is dedicated.
  final List<OverviewRow>? customRows;
  bool get isEmpty => customRows?.isEmpty ?? list.isEmpty;

  @override
  State<OverviewWidget> createState() => _OverviewWidgetState();
}

class _OverviewWidgetState extends State<OverviewWidget> {
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _title(),
          const SizedBox(height: 3),
          _body(),
        ],
      );

  Widget _title() => Container(
        height: 22,
        padding: const EdgeInsets.only(left: 3),
        child: Row(
          children: <Widget>[
            Expanded(
              child: SelectableText(
                widget.title,
                style: TextStyle(fontSize: 11, height: 22 / 11),
              ),
            ),
            if (widget.titleTrailing != null) widget.titleTrailing!,
          ],
        ),
      );

  Widget _body() => ShimmerLoading(
        isLoading: widget.isLoading,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.panel),
          child: ClickableContainer(
            enabled: widget.isEnabled,
            height: 154,
            onTap: widget.onTap,
            alignment: Alignment.centerLeft,
            color: widget.isLoading || widget.isEmpty ? context.colors.bgPaper : Colors.transparent,
            hoverColor: context.colors.bgHover,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                width: 2,
                color: context.colors.textSecondary.withValues(alpha: 0.25),
              ),
            ),
            child: Builder(
              builder: (_) {
                if (widget.isLoading) return _loading();
                if (widget.isEmpty) return _emptyBuilder();
                return _listBuilder();
              },
            ),
          ),
        ),
      );

  Widget _emptyBuilder() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Image.asset('assets/creatures/skeleton.gif'),
          const SizedBox(width: 10),
          Text(
            'Waiting for data...',
            style: TextStyle(
              fontSize: 12,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      );

  Widget _loading() => Center(
        child: Container(
          height: 150,
          width: 150,
          padding: const EdgeInsets.all(50),
          child: Center(
            child: CircularProgressIndicator(
              color: context.colors.textSecondary.withValues(alpha: 0.5),
            ),
          ),
        ),
      );

  Widget _listBuilder() {
    final List<OverviewRow> rows = _rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < 5 && i < rows.length; i++) _item(i, rows[i]),
      ],
    );
  }

  List<OverviewRow> get _rows =>
      widget.customRows ??
      <OverviewRow>[
        for (final HighscoresEntry item in widget.list)
          OverviewRow(
            leading: Stack(
              alignment: Alignment.centerLeft,
              children: <Widget>[
                _itemRank(item),
                if (item.isOnline) _onlineIndicator(),
              ],
            ),
            name: item.name ?? '',
            world: item.world?.name,
            value: widget.customValueText?.call(item) ?? item.stringValue ?? '',
            valueColor: _valueColor(item),
            bar: widget.showBar ? _bar(item) : null,
          ),
      ];

  Widget _item(int index, OverviewRow row) => Container(
        height: 30,
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
        color: index.isOdd ? context.colors.bgPaper : context.colors.bgPaper.withValues(alpha: 0.5),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Container(
                    width: 18,
                    child: row.leading,
                  ),
                  const SizedBox(width: 2),
                  _itemName(row),
                  const SizedBox(width: 2),
                  if (MediaQuery.of(context).size.width >= 1280) _itemWorld(row),
                  if (MediaQuery.of(context).size.width >= 1280) const SizedBox(width: 10),
                  if (row.trailing != null) ...<Widget>[
                    row.trailing!,
                    const SizedBox(width: 6),
                  ],
                  _itemValue(row),
                ],
              ),
            ),
            if (row.bar != null) const SizedBox(height: 3),
            if (row.bar != null) row.bar!,
          ],
        ),
      );

  Widget _itemRank(HighscoresEntry item) => Text(
        '${item.rank}.',
        style: TextStyle(
          fontSize: 11,
          height: 17 / 11,
          color: item.isOnline ? Colors.transparent : context.colors.textSecondary.withValues(alpha: 0.5),
        ),
      );

  Widget _onlineIndicator() => const Padding(
        padding: EdgeInsets.only(bottom: 1),
        child: BlinkingCircle(),
      );

  Widget _itemWorld(OverviewRow row) => Text(
        row.world ?? '',
        style: TextStyle(
          fontSize: 11,
          height: 17 / 11,
          color: context.colors.textSecondary.withValues(alpha: 0.5),
        ),
      );

  Widget _itemName(OverviewRow row) => Expanded(
        child: Text(
          row.name,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 11,
            height: 17 / 11,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );

  Widget _itemValue(OverviewRow row) => BetterText(
        row.value,
        selectable: false,
        style: TextStyle(
          fontSize: 11,
          height: 17 / 11,
          color: row.valueColor,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _bar(HighscoresEntry item) {
    final int top = widget.topValue ?? widget.list.first.value ?? 0;
    final int current = item.value ?? 0;
    double fraction = top <= 0 ? 0 : current / top;
    if (current > 0 && fraction < 0.03) fraction = 0.03;
    fraction = fraction.clamp(0.0, 1.0);

    return SizedBox(
      height: 4,
      child: Stack(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              color: context.colors.bgDefault,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              child: Container(
                decoration: BoxDecoration(
                  color: _valueColor(item),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _valueColor(HighscoresEntry item) => valueGradientColor(
      widget.barColorLast, widget.barColorFirst, item.value ?? 0, widget.topValue ?? widget.list.first.value ?? 0);
}

/// Value gradient shared by the overview previews and the highscores
/// page: [last] at 0, [first] at [top], lerped by value fraction.
Color valueGradientColor(Color last, Color first, int current, int top) {
  final double t = top <= 0 ? 0 : (current / top).clamp(0.0, 1.0);
  return Color.lerp(last, first, t)!;
}
