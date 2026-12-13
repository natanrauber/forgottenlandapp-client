import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../../../utils/utils.dart';
import '../../controllers/creature_controller.dart';
import '../../models/creature_entry.dart';

class CreatureEntryWidget extends StatefulWidget {
  const CreatureEntryWidget(this.entry, {this.index = 0, this.itemCount = 1});

  final CreatureEntry entry;

  /// Position in the grouped list, for first/last corner radius.
  final int index;
  final int itemCount;

  @override
  State<CreatureEntryWidget> createState() => _CreatureEntryWidgetState();
}

class _CreatureEntryWidgetState extends State<CreatureEntryWidget> {
  bool expandedView = false;

  CreatureController creatureCtrl = Get.find<CreatureController>();

  @override
  bool get _isFirst => widget.index == 0;
  bool get _isLast => widget.index == widget.itemCount - 1;

  // Grouped row shell owns bgPaper/radius/separator; the header keeps
  // its own tap target so expanded text stays selectable.
  Widget build(BuildContext context) => GroupedListRow(
        isFirst: _isFirst,
        isLast: _isLast,
        padding: EdgeInsets.zero,
        child: expandedView ? _expandedBody() : _header(),
      );

  Widget _header() => ClickableContainer(
        onTap: _toggleView,
        analyticsLabel: 'creature_card_toggle',
        semanticLabel: expandedView ? 'Collapse creature' : 'Expand creature',
        semanticExpanded: expandedView,
        padding: const EdgeInsets.all(12),
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
            top: _isFirst ? const Radius.circular(AppRadius.iosCard) : Radius.zero,
            bottom: !expandedView && _isLast
                ? const Radius.circular(AppRadius.iosCard)
                : Radius.zero,
          ),
        ),
        child: Row(
          children: <Widget>[
            _sprite(),
            const SizedBox(width: 10),
            Expanded(child: _name()),
            const SizedBox(width: 5),
            _toggleViewButton(),
          ],
        ),
      );

  Widget _expandedBody() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          _divider(margin: const EdgeInsets.symmetric(horizontal: 12)),
          _text(),
        ],
      );

  // Tibia sprites are anchored to the bottom-right of their SQM
  // (32x32). Keep at least one SQM so smaller creatures (rabbits,
  // rats) sit where they would in game; larger sprites expand the box.
  Widget _sprite() {
    final String? image = widget.entry.image;
    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      alignment: Alignment.bottomRight,
      child: image == null
          ? const SizedBox(width: 32, height: 32)
          : WebImage(
              '${env[EnvVar.pathTibiaArchive]}/images/creatures/$image',
              fit: BoxFit.none,
              backgroundColor: Colors.transparent,
              borderColor: Colors.transparent,
              semanticLabel: widget.entry.name,
            ),
    );
  }

  Widget _name() {
    if (expandedView) {
      return Text(
        widget.entry.name ?? '',
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 16 / 13,
          color: context.colors.textPrimary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.entry.name ?? '',
      style: TextStyle(
        fontSize: AppTypography.body,
        height: 32 / 13,
        color: context.colors.textPrimary,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _divider({EdgeInsetsGeometry? margin}) => Container(
        margin: margin,
        child: Divider(height: 1, color: context.colors.separator),
      );

  Widget _text() => Padding(
        padding: const EdgeInsets.all(12),
        child: BetterText(
          _resultText,
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            height: 18 / 12,
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.left,
        ),
      );

  String get _resultText {
    final String filter = creatureCtrl.searchController.text;
    return highlightSearchMatches(widget.entry.text ?? '', filter);
  }

  Widget _toggleViewButton() => ClickableContainer(
        onTap: _toggleView,
        analyticsLabel: 'creature_card_toggle',
        semanticLabel: expandedView ? 'Collapse creature' : 'Expand creature',
        semanticExpanded: expandedView,
        height: 44,
        width: 44,
        alignment: Alignment.center,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(
          expandedView ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
          size: 17,
          color: context.colors.textSecondary,
        ),
      );

  void _toggleView() => setState(() => expandedView = !expandedView);
}
