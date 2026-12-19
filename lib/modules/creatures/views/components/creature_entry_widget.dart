import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../controllers/creature_controller.dart';
import '../../models/creature_entry.dart';

class CreatureEntryWidget extends StatefulWidget {
  const CreatureEntryWidget(this.entry);

  final CreatureEntry entry;

  @override
  State<CreatureEntryWidget> createState() => _CreatureEntryWidgetState();
}

class _CreatureEntryWidgetState extends State<CreatureEntryWidget> {
  bool expandedView = false;

  CreatureController creatureCtrl = Get.find<CreatureController>();

  @override
  Widget build(BuildContext context) => Container(
        decoration: _decoration(context),
        child: expandedView ? _expandedBody() : _header(),
      );

  BoxDecoration _decoration(BuildContext context) => BoxDecoration(
        color: context.colors.bgPaper,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: context.colors.bgPaper),
      );

  Widget _header() => ClickableContainer(
        onTap: _toggleView,
        padding: EdgeInsets.all(AppSpacing.md),
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        child: Row(
          children: <Widget>[
            _sprite(),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _name()),
            const SizedBox(width: AppSpacing.compact),
            _toggleViewButton(),
          ],
        ),
      );

  Widget _expandedBody() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          _divider(margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md)),
          _text(),
        ],
      );

  Widget _sprite() {
    final String? image = widget.entry.image;
    if (image == null) return Container(width: 32);
    return WebImage(
      '${env[EnvVar.pathTibiaArchive]}/images/creatures/$image',
      backgroundColor: Colors.transparent,
      borderColor: Colors.transparent,
    );
  }

  Widget _name() {
    if (expandedView) {
      return Text(
        widget.entry.name ?? '',
        style: const TextStyle(
          color: AppColors.primary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.entry.name ?? '',
      style: const TextStyle(
        color: AppColors.primary,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _divider({EdgeInsetsGeometry? margin}) => Container(
        margin: margin,
        child: Divider(height: 1, color: context.colors.bgDefault),
      );

  Widget _text() => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: BetterText(
          _resultText,
          style: TextStyle(
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.left,
        ),
      );

  String get _resultText {
    final String filter = creatureCtrl.searchController.text;
    String result = widget.entry.text ?? '';
    if (filter.isEmpty) return result;
    result = result.replaceAll(filter, '<primary>$filter<primary>');
    result = result.replaceAll(filter.toLowerCase(), '<primary>${filter.toLowerCase()}<primary>');
    result = result.replaceAll(filter.toUpperCase(), '<primary>${filter.toUpperCase()}<primary>');
    result = result.replaceAll(
      filter.substring(0, 1).toUpperCase() + filter.substring(1).toLowerCase(),
      '<primary>${filter.substring(0, 1).toUpperCase() + filter.substring(1).toLowerCase()}<primary>',
    );
    result = result.replaceAll('<primary><primary>', '<primary>');
    return result;
  }

  Widget _toggleViewButton() => ClickableContainer(
        onTap: _toggleView,
        height: 32,
        width: 32,
        alignment: Alignment.center,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        child: Icon(
          expandedView ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
          size: AppIconSize.lg,
        ),
      );

  void _toggleView() => setState(() => expandedView = !expandedView);
}
