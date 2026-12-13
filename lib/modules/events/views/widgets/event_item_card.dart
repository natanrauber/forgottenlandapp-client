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
  });

  final int index;
  final EventEntry item;
  final CharacterController characterCtrl;
  final EventsController eventsCtrl;

  /// The event's color, from the design system (EventStyle), used for the
  /// accent bar, the badge, the type label and the level delta, so the type
  /// is readable at a glance while scrolling.
  Color get _typeColor => EventStyle.colorFor(item.type);

  bool get _isDeath => item.type == 'death';

  @override
  Widget build(BuildContext context) => ClickableContainer(
        onTap: () => _onTap(context),
        analyticsLabel: 'event_card_${item.type}',
        padding: const EdgeInsets.all(AppSpacing.md),
        color: index.isEven
            ? AppColors.bgPaper
            : AppColors.bgPaper.withValues(alpha: 0.5),
        hoverColor: AppColors.bgHover,
        decoration: _decoration,
        child: _body(context),
      );

  Widget _body(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _iconBadge(),
          const SizedBox(width: 10),
          Expanded(child: _infoColumn(context)),
        ],
      );

  // 32px, matching the sprite slot on creature/book cards (the
  // StatusBadge default of 40 made event cards taller than the rest).
  Widget _iconBadge() => StatusBadge(
        icon: EventStyle.iconFor(item.type),
        color: _typeColor,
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
          _row(_worldDateLine(context), _amountText(item.levelAmountText)),
          _row(_eventLine(), _amountText(item.expAmountText)),
          if (_isDeath && _deathReason.isNotEmpty) _reasonLine(),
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
  Widget _levelBadge() => SizedBox(
        height: 20,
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
  Widget _amountText(String text) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          text,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            fontWeight: FontWeight.w600,
            color: _typeColor,
          ),
        ),
      );

  TextStyle get _secondaryStyle => TextStyle(
        fontSize: AppTypography.bodySmall,
        color: AppColors.textSecondary.withValues(alpha: 0.5),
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
                style: _secondaryStyle,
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
  Widget _eventLine() => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            style: _secondaryStyle,
            children: <TextSpan>[
              TextSpan(
                text: item.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _typeColor,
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

  Widget _reasonLine() => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: BetterText(
          _deathReason,
          selectable: false,
          maxLines: 2,
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            color: AppColors.red.withValues(alpha: 0.8),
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

  BoxDecoration get _decoration => BoxDecoration(
        border: Border(left: BorderSide(color: _typeColor, width: 3)),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(index == 0 ? 8 : 0),
          topRight: Radius.circular(index == 0 ? 8 : 0),
          bottomLeft:
              Radius.circular(index == eventsCtrl.list.length - 1 ? 8 : 0),
          bottomRight:
              Radius.circular(index == eventsCtrl.list.length - 1 ? 8 : 0),
        ),
      );

  // 20px name row, same as the highscores card, so the name baseline
  // sits at the same height as on the other list pages.
  Widget _name() => SizedBox(
        height: 20,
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
            color: AppColors.warning.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                MdiIcons.clockOutline,
                size: 11,
                color: AppColors.warning,
              ),
              if (!iconOnly) ...<Widget>[
                const SizedBox(width: 3),
                const Text(
                  'In progress',
                  style: TextStyle(
                    fontSize: AppTypography.captionSmall,
                    height: 14 / 11,
                    color: AppColors.warning,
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
