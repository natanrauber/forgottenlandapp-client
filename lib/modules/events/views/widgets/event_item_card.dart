import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) => ClickableContainer(
        onTap: () => _onTap(context),
        padding: const EdgeInsets.all(12),
        color: index.isEven ? AppColors.bgPaper : AppColors.bgPaper.withValues(alpha: 0.5),
        hoverColor: AppColors.bgHover,
        decoration: _decoration,
        child: _body(context),
      );

  Widget _body(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 20,
          child: Row(
            children: <Widget>[
              Expanded(child: _name()),
              if (wide) const SizedBox(width: 10),
              if (wide) _info(item.date ?? '', opacity: 0.5),
            ],
          ),
        ),
        _info('${item.label} · ${item.levelChange} · ${item.world ?? ''}', opacity: 0.5),
        if (!wide) _info(item.date ?? '', opacity: 0.5),
        if (item.type == 'death' && (item.killer?.isNotEmpty ?? false))
          _info('Killed by ${item.killer}', opacity: 0.5),
      ],
    );
  }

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
