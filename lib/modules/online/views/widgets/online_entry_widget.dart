import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../shared/views/widgets/other/blinking_circle.dart';
import '../../../character/controllers/character_controller.dart';
import '../../controllers/online_controller.dart';

class OnlineEntryWidget extends StatefulWidget {
  const OnlineEntryWidget({
    required this.index,
    required this.item,
    required this.characterCtrl,
    required this.onlineCtrl,
    this.itemCount,
  });

  final int index;

  /// Visible row count for grouped-list first/last radius; defaults to
  /// the full filtered list.
  final int? itemCount;
  final HighscoresEntry item;
  final CharacterController characterCtrl;
  final OnlineController onlineCtrl;

  @override
  State<OnlineEntryWidget> createState() => _OnlineEntryWidgetState();
}

class _OnlineEntryWidgetState extends State<OnlineEntryWidget> {
  @override
  Widget build(BuildContext context) => GroupedListRow(
        onTap: _onTap,
        analyticsLabel: 'online_card',
        semanticLabel: '${widget.item.name ?? ''}, online, '
            'level ${widget.item.level ?? ''}, ${widget.item.world?.name ?? ''}',
        isFirst: widget.index == 0,
        isLast: widget.index ==
            (widget.itemCount ?? widget.onlineCtrl.filteredList.length) - 1,
        borderColor:
            widget.item.supporterTitle == null ? null : context.colors.primary,
        separatorIndent: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 20),
              child: Row(
                children: <Widget>[
                  const BlinkingCircle(size: 12),
                  const SizedBox(width: 8),
                  Expanded(child: _name()),
                  const SizedBox(width: 10),
                  _amount('Level <blue>${widget.item.level ?? ''}<blue>'),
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

  // Events hierarchy: name 15/20 semibold, info/amount 13/18.
  Widget _name() => Text(
        widget.item.name ?? '',
        maxLines: 1,
        style: TextStyle(
          fontSize: 15,
          height: 20 / 15,
          fontWeight: FontWeight.w600,
          color: context.colors.textPrimary,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _info(String text) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 18),
        child: BetterText(
          text,
          selectable: false,
          maxLines: 1,
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            color: context.colors.textSecondary,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );

  Widget _amount(String text) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 18),
        child: BetterText(
          text,
          selectable: false,
          maxLines: 1,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            color: context.colors.textSecondary,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );

  // Widget _infoIcons(BuildContext context) => Column(
  //       crossAxisAlignment: CrossAxisAlignment.end,
  //       children: <Widget>[
  //         _battleyeTypeIcon(),
  //         _pvpType(),
  //       ],
  //     );

  // Widget _infoIcon({required Widget child}) => Container(
  //       height: 20,
  //       margin: const EdgeInsets.only(bottom: 4),
  //       child: child,
  //     );

  // Widget _battleyeTypeIcon() => _infoIcon(
  //       child: Image.asset(
  //         'assets/icons/battleye_type/${widget.item.world?.battleyeType?.toLowerCase()}.png',
  //       ),
  //     );

  // Widget _pvpType() => _infoIcon(
  //       child: Image.asset(
  //         'assets/icons/pvp_type/${widget.item.world?.pvpType?.toLowerCase().replaceAll(' ', '_')}.png',
  //       ),
  //     );
}
