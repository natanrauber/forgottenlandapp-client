import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../../../../core/routes.dart';
import '../../../character/controllers/character_controller.dart';
import '../../controllers/events_controller.dart';
import '../../models/event_entry.dart';

class EventItemCard extends StatelessWidget {
  const EventItemCard({
    required this.index,
    required this.item,
    required this.characterCtrl,
    required this.eventsCtrl,
    this.itemCount,
  });

  final int index;

  /// Visible row count for grouped-list first/last radius; defaults to
  /// the full events list.
  final int? itemCount;
  final EventEntry item;
  final CharacterController characterCtrl;
  final EventsController eventsCtrl;

  /// The event's color, from the design system (EventStyle), used for the
  /// accent bar, the badge, the type label and the level delta, so the type
  /// is readable at a glance while scrolling.
  Color _typeColor(BuildContext context) =>
      EventStyle.colorFor(item.type, context.colors);

  bool get _isDeath => item.type == 'death';

  @override
  Widget build(BuildContext context) => GroupedListRow(
        onTap: () => _onTap(context),
        analyticsLabel: 'event_card_${item.type}',
        semanticLabel: _semanticLabel,
        isFirst: index == 0,
        isLast: index == (itemCount ?? eventsCtrl.list.length) - 1,
        // Hairline aligns with the text column: 12 padding + 32 badge + 10 gap.
        separatorIndent: 54,
        accentColor: _typeColor(context),
        child: _body(context),
      );

  /// One merged screen-reader node per row: name, level, event, amounts,
  /// world and date (plus death reason) instead of fragmented texts.
  String get _semanticLabel {
    final List<String> parts = <String>[
      item.character ?? '',
      'level ${item.level ?? ''}',
      item.label,
      if (!_isDeath) item.levelChange,
      if (item.levelAmountText.isNotEmpty) item.levelAmountText,
      if (item.expAmountText.isNotEmpty) item.expAmountText,
      '${item.world ?? ''}, ${item.displayDate}',
      if (item.isProvisional) 'in progress',
      if (_isDeath && _deathReason.isNotEmpty) _deathReason,
    ];
    return parts.where((String p) => p.trim().isNotEmpty).join(', ');
  }

  Widget _body(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _iconBadge(context),
          const SizedBox(width: 10),
          Expanded(child: _infoColumn(context)),
        ],
      );

  // 32px, matching the sprite slot on creature/book cards (the
  // StatusBadge default of 40 made event cards taller than the rest).
  Widget _iconBadge(BuildContext context) => StatusBadge(
        icon: EventStyle.iconFor(item.type),
        color: _typeColor(context),
        size: 32,
        iconSize: 16,
      );

  /// Aligned rows (Natan's layout):
  ///   name          | Lv N
  ///   world + date  | level gain/loss   (level up/down only)
  ///   event         | exp gain/loss     (level up/down only)
  ///   reason/killer                      (death only, when present)
  /// Deaths show the level badge but no level/exp amounts.
  Widget _infoColumn(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _row(_name(), _levelBadge()),
          _row(_worldDateLine(context),
              _amountText(context, item.levelAmountText)),
          _row(_eventLine(context), _amountText(context, item.expAmountText)),
          if (_isDeath && _deathReason.isNotEmpty) _reasonLine(context),
        ],
      );

  Widget _row(Widget left, Widget right) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: left),
          const SizedBox(width: 10),
          right,
        ],
      );

  // Same 20px first row as the name, so 'Lv' and the character
  // name share a baseline.
  Widget _levelBadge() => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 20),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Lv ${item.level ?? ''}',
            style: const TextStyle(
              fontSize: AppTypography.bodyLarge,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ),
      );

  /// Right-aligned amount ("+2 levels", "-70,000 exp"); empty for
  /// deaths, keeping the row height from the left side.
  Widget _amountText(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          text,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            fontWeight: FontWeight.w600,
            color: EventStyle.textColorFor(item.type, context.colors),
          ),
        ),
      );

  TextStyle _secondaryStyle(BuildContext context) => TextStyle(
        fontSize: AppTypography.bodySmall,
        color: context.colors.textSecondary,
      );

  /// World + date below the name/level row, with the provisional
  /// chip beside it for today's rows ("world · Today [In progress]").
  /// On narrow screens (< 600, the app's mobile breakpoint) the chip
  /// is icon-only so it never crowds out the date.
  Widget _worldDateLine(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          children: <Widget>[
            Flexible(
              child: Text(
                '${item.world ?? ''} · ${item.displayDate}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _secondaryStyle(context),
              ),
            ),
            if (item.isProvisional) ...<Widget>[
              const SizedBox(width: 6),
              _provisionalChip(context),
            ],
          ],
        ),
      );

  /// Event label, with the level transition for level up/down
  /// ("Level down · 38 → 36"); deaths just show the label.
  Widget _eventLine(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            style: _secondaryStyle(context),
            children: <TextSpan>[
              TextSpan(
                text: item.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: EventStyle.textColorFor(item.type, context.colors),
                ),
              ),
              if (!_isDeath) TextSpan(text: ' · ${item.levelChange}'),
            ],
          ),
        ),
      );

  /// Verbatim death reason from the character page (includes killer and
  /// assists), falling back to the killer alone for older rows.
  String get _deathReason {
    if (item.reason?.isNotEmpty ?? false) return item.reason!;
    if (item.killer?.isNotEmpty ?? false) return 'Killed by ${item.killer}';
    return '';
  }

  Widget _reasonLine(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: BetterText(
          _deathReason,
          selectable: false,
          maxLines: 2,
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            color: context.colors.dangerText,
          ),
        ),
      );

  void _onTap(BuildContext context) {
    dismissKeyboard(context);
    _loadCharacter();
  }

  Future<void> _loadCharacter() async {
    if (item.character == null) return;
    characterCtrl.searchCtrl.text = item.character!;
    Get.toNamed<dynamic>(Routes.character.name);
    characterCtrl.searchCharacter();
  }

  // 20px name row, same as the highscores card, so the name baseline
  // sits at the same height as on the other list pages.
  Widget _name() => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            item.character ?? '',
            maxLines: 1,
            style: const TextStyle(
              height: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );

  /// Provisional chip: icon + "In progress" on wider screens,
  /// icon-only below the 600px mobile breakpoint so the world/date
  /// line keeps its full width. Tooltip/semantics keep the label.
  Widget _provisionalChip(BuildContext context) {
    final bool iconOnly = MediaQuery.of(context).size.width < 600;
    return Tooltip(
      message: 'In progress',
      child: Semantics(
        label: 'In progress',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: context.colors.warning.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                MdiIcons.clockOutline,
                size: 11,
                color: context.colors.warning,
              ),
              if (!iconOnly) ...<Widget>[
                const SizedBox(width: 3),
                Text(
                  'In progress',
                  style: TextStyle(
                    fontSize: AppTypography.captionSmall,
                    height: 14 / 11,
                    color: context.colors.warning,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
