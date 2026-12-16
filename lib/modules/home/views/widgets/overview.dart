import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';

import '../../../shared/views/widgets/other/blinking_circle.dart';

/// Ranked sidebar preview (exp gained, online time, rook master,
/// top level): maps highscores entries onto the design system's
/// shared [FeaturePreview] rows (shared previewFill/previewHoverFill
/// tokens), so its shell, hover, clipping and
/// row layout match every other sidebar preview (latest events,
/// online now) exactly. Only the data mapping lives here.
class OverviewWidget extends StatelessWidget {
  const OverviewWidget({
    super.key,
    required this.isEnabled,
    required this.isLoading,
    required this.title,
    required this.onTap,
    required this.list,
    this.customValueText,
    this.showBar = false,
    this.barColorFirst,
    this.barColorLast,
    this.topValue,
  });

  final bool isEnabled;
  final bool isLoading;
  final String title;
  final dynamic Function()? onTap;
  final List<HighscoresEntry> list;
  final String Function(HighscoresEntry item)? customValueText;
  final bool showBar;

  /// Null = themed link token for both ends of the bar gradient.
  final Color? barColorFirst;
  final Color? barColorLast;
  final int? topValue;

  @override
  Widget build(BuildContext context) => FeaturePreview(
        title: title,
        isLoading: isLoading,
        enabled: isEnabled,
        // Label carries the rows, not just the title, so the data
        // is not excluded behind the container (audit 2026-12-13).
        semanticLabel: _semanticLabel,
        analyticsLabel: 'sidebar_${title.toLowerCase().replaceAll(' ', '_')}',
        onTap: onTap == null
            ? null
            : () {
                onTap!();
              },
        bodyHeight: _bodyHeight(context),
        rowHeight: _rowHeight(context),
        stateChild: isLoading
            ? _loading(context)
            : list.isEmpty
                ? _empty()
                : null,
        rows: <FeaturePreviewRow>[
          for (final HighscoresEntry item in list.take(5)) _row(context, item),
        ],
      );

  FeaturePreviewRow _row(BuildContext context, HighscoresEntry item) =>
      FeaturePreviewRow(
        leading: Stack(
          alignment: Alignment.centerLeft,
          children: <Widget>[
            _itemRank(context, item),
            if (item.isOnline) _onlineIndicator(),
          ],
        ),
        title: item.name ?? '',
        secondary: MediaQuery.of(context).size.width >= 1280
            ? item.world?.name ?? ''
            : null,
        valueText: customValueText?.call(item) ?? item.stringValue ?? '',
        valueColor: _valueColor(context, item),
        barFraction: showBar ? _barFraction(item) : null,
        barColor: showBar ? _valueColor(context, item) : null,
      );

  String get _semanticLabel {
    if (isLoading) return '$title, loading';
    if (list.isEmpty) return '$title, reload';
    final String rows = list
        .take(5)
        .map((HighscoresEntry e) => '${e.rank ?? ''}. ${e.name ?? ''}, '
            '${customValueText?.call(e) ?? e.stringValue ?? ''}'
            '${e.isOnline ? ', online' : ''}')
        .join('; ');
    return '$title: $rows';
  }

  Widget _empty() => EmptyState(
        leading: Image.asset('assets/creatures/skeleton.gif'),
      );

  /// 5 rows of 30 at 100% text; grows with text scaling so rows
  /// never clip (Phase E Dynamic Type).
  double _rowHeight(BuildContext context) =>
      30 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
  double _bodyHeight(BuildContext context) => _rowHeight(context) * 5;

  Widget _loading(BuildContext context) => Center(
        child: Container(
          height: _bodyHeight(context),
          width: 150,
          padding: const EdgeInsets.all(50),
          child: Center(
            child: LoadingIndicator(),
          ),
        ),
      );

  Widget _itemRank(BuildContext context, HighscoresEntry item) => Text(
        '${item.rank}.',
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          color:
              item.isOnline ? Colors.transparent : context.colors.textSecondary,
        ),
      );

  Widget _onlineIndicator() => const Padding(
        padding: EdgeInsets.only(bottom: 1),
        child: BlinkingCircle(),
      );

  double _barFraction(HighscoresEntry item) {
    final int top = topValue ?? list.first.value ?? 0;
    final int current = item.value ?? 0;
    double fraction = top <= 0 ? 0 : current / top;
    if (current > 0 && fraction < 0.03) fraction = 0.03;
    return fraction.clamp(0.0, 1.0);
  }

  Color _valueColor(BuildContext context, HighscoresEntry item) =>
      valueGradientColor(
          barColorLast ?? context.colors.link,
          barColorFirst ?? context.colors.link,
          item.value ?? 0,
          topValue ?? list.first.value ?? 0);
}

/// Value gradient shared by the overview previews and the highscores
/// page: [last] at 0, [first] at [top], lerped by value fraction.
Color valueGradientColor(Color last, Color first, int current, int top) {
  final double t = top <= 0 ? 0 : (current / top).clamp(0.0, 1.0);
  return Color.lerp(last, first, t)!;
}
