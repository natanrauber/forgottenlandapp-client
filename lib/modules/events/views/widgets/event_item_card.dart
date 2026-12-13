import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../../../../core/routes.dart';
import '../../../../utils/utils.dart';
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

  /// Level change shown on the right: "+1" for advancements, "-1" for
  /// regressions, and the exp lost ("-70k exp") for deaths.
  String get _deltaText {
    final int delta = item.levelDelta;
    if (item.type == 'death') {
      final int lost = (item.expBefore ?? 0) - (item.expAfter ?? 0);
      if (lost <= 0) return '';
      if (lost >= 1000000) return '-${(lost / 1000000).toStringAsFixed(1)}M exp';
      if (lost >= 1000) return '-${(lost / 1000).toStringAsFixed(0)}k exp';
      return '-$lost exp';
    }
    if (delta > 0) return '+$delta';
    if (delta < 0) return '$delta';
    return '';
  }

  @override
  Widget build(BuildContext context) => ClickableContainer(
        onTap: () => _onTap(context),
        padding: const EdgeInsets.all(12),
        color: index.isEven ? AppColors.bgPaper : AppColors.bgPaper.withValues(alpha: 0.5),
        hoverColor: AppColors.bgHover,
        decoration: _decoration,
        child: _body(context),
      );

  Widget _body(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _iconBadge(),
          const SizedBox(width: 12),
          Expanded(child: _infoColumn()),
          const SizedBox(width: 12),
          _levelBadge(),
        ],
      );

  Widget _iconBadge() => StatusBadge(
        icon: EventStyle.iconFor(item.type),
        color: _typeColor,
      );

  Widget _infoColumn() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _name(),
          const SizedBox(height: 2),
          _infoLine(),
          _dateLine(),
          if (item.type == 'death' && _deathReason.isNotEmpty)
            _reasonLine(),
        ],
      );

  Widget _levelBadge() => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            'Lv ${item.level ?? ''}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          if (_deltaText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _deltaText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _typeColor,
                ),
              ),
            ),
        ],
      );

  Widget _infoLine() => RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          children: <TextSpan>[
            TextSpan(
              text: item.label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _typeColor,
              ),
            ),
            TextSpan(text: ' · ${item.levelChange} · ${item.world ?? ''}'),
          ],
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
            fontSize: 12,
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
          bottomLeft: Radius.circular(index == eventsCtrl.list.length - 1 ? 8 : 0),
          bottomRight: Radius.circular(index == eventsCtrl.list.length - 1 ? 8 : 0),
        ),
      );

  Widget _name() => Text(
        item.character ?? '',
        style: const TextStyle(
          height: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );

  /// Finalized rows show their raw date; today's provisional rows show
  /// "Today" plus a chip, since they can still change or disappear until
  /// server save finalizes the day.
  Widget _dateLine() => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          children: <Widget>[
            BetterText(
              item.displayDate,
              selectable: false,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
            ),
            if (item.isProvisional) ...<Widget>[
              const SizedBox(width: 6),
              _provisionalChip(),
            ],
          ],
        ),
      );

  Widget _provisionalChip() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              MdiIcons.clockOutline,
              size: 11,
              color: AppColors.warning,
            ),
            const SizedBox(width: 3),
            const Text(
              'In progress',
              style: TextStyle(
                fontSize: 10,
                height: 1,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
      );
}
