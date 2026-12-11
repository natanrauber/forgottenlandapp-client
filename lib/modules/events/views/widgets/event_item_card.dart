import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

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

  /// One color per event type, used consistently for the accent bar, the
  /// icon badge, the type label and the level delta, so the type is
  /// readable at a glance while scrolling.
  Color get _typeColor {
    switch (item.type) {
      case 'advancement':
        return AppColors.green;
      case 'death':
        return AppColors.red;
      case 'regression':
        return AppColors.yellow;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _typeIcon {
    switch (item.type) {
      case 'advancement':
        return FontAwesomeIcons.arrowTrendUp;
      case 'death':
        return FontAwesomeIcons.skull;
      case 'regression':
        return FontAwesomeIcons.arrowTrendDown;
      default:
        return FontAwesomeIcons.circle;
    }
  }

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

  Widget _iconBadge() => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _typeColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: FaIcon(
            _typeIcon,
            color: _typeColor,
            size: 18,
          ),
        ),
      );

  Widget _infoColumn() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _name(),
          const SizedBox(height: 2),
          _infoLine(),
          _info(item.date ?? '', opacity: 0.5),
          if (item.type == 'death' && (item.killer?.isNotEmpty ?? false))
            _killerLine(),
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

  Widget _killerLine() => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: BetterText(
          'Killed by ${item.killer}',
          selectable: false,
          maxLines: 1,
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

  Widget _info(String text, {double opacity = 0.75}) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: BetterText(
          text,
          selectable: false,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary.withValues(alpha: opacity),
          ),
        ),
      );
}
