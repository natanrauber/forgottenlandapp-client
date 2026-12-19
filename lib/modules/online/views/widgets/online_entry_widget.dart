import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../character/controllers/character_controller.dart';
import '../../../shared/views/widgets/other/blinking_circle.dart';
import '../../controllers/online_controller.dart';

class OnlineEntryWidget extends StatefulWidget {
  const OnlineEntryWidget({
    required this.index,
    required this.item,
    required this.characterCtrl,
    required this.onlineCtrl,
  });

  final int index;
  final HighscoresEntry item;
  final CharacterController characterCtrl;
  final OnlineController onlineCtrl;

  @override
  State<OnlineEntryWidget> createState() => _OnlineEntryWidgetState();
}

class _OnlineEntryWidgetState extends State<OnlineEntryWidget> {
  @override
  Widget build(BuildContext context) => ClickableContainer(
        onTap: _onTap,
        padding: EdgeInsets.all(AppSpacing.md),
        color: widget.index.isEven ? context.colors.bgPaper : context.colors.bgPaper.withValues(alpha: 0.5),
        hoverColor: context.colors.bgHover,
        decoration: _decoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 20,
              child: Row(
                children: <Widget>[
                  const BlinkingCircle(size: 12),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: _name()),
                  const SizedBox(width: AppSpacing.legacy10),
                  _info('Level <blue>${widget.item.level ?? ''}<blue>'),
                ],
              ),
            ),
            _info(widget.item.world?.name ?? ''),
          ],
        ),
      );

  void _onTap() {
    dismissKeyboard(context);
    _loadCharacter();
  }

  Future<void> _loadCharacter() async {
    if (widget.item.name == null) return;
    widget.characterCtrl.searchCtrl.text = widget.item.name!;
    Get.toNamed<dynamic>(Routes.character.name);
    widget.characterCtrl.searchCharacter();
  }

  BoxDecoration get _decoration => BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(widget.index == 0 ? 8 : 0),
          topRight: Radius.circular(widget.index == 0 ? 8 : 0),
          bottomLeft: Radius.circular(widget.index == widget.onlineCtrl.filteredList.length - 1 ? 8 : 0),
          bottomRight: Radius.circular(widget.index == widget.onlineCtrl.filteredList.length - 1 ? 8 : 0),
        ),
        border: widget.item.supporterTitle == null ? null : Border.all(color: AppColors.primary),
      );

  Widget _name() => Text(
        widget.item.name ?? '',
        style: const TextStyle(
          height: 20 / 11,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _info(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xxs),
        child: BetterText(
          text,
          selectable: false,
          maxLines: 1,
          style: TextStyle(
            color: context.colors.textSecondary.withValues(alpha: 0.5),
          ),
        ),
      );
}
