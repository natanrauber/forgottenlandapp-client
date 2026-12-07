import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../controllers/library_controller.dart';
import '../../models/library_entry.dart';

class LibraryEntryWidget extends StatefulWidget {
  const LibraryEntryWidget(this.entry);

  final LibraryEntry entry;

  @override
  State<LibraryEntryWidget> createState() => _LibraryEntryWidgetState();
}

class _LibraryEntryWidgetState extends State<LibraryEntryWidget> {
  bool expandedView = false;

  LibraryController libraryCtrl = Get.find<LibraryController>();

  @override
  Widget build(BuildContext context) => Container(
        decoration: _decoration(context),
        child: expandedView ? _expandedBody() : _header(),
      );

  BoxDecoration _decoration(BuildContext context) => BoxDecoration(
        color: AppColors.bgPaper,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.bgPaper),
      );

  Widget _header() => ClickableContainer(
        onTap: _toggleView,
        padding: const EdgeInsets.all(12),
        color: AppColors.bgPaper,
        hoverColor: AppColors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: <Widget>[
            _sprite(),
            const SizedBox(width: 10),
            Expanded(child: _name()),
            const SizedBox(width: 5),
            _categoryLabel(),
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

  Widget _sprite() {
    final String? image = widget.entry.image;
    if (image == null) return Container(width: 32);
    final String folder = widget.entry.category == 'spell' ? 'spells' : 'creatures';
    return WebImage(
      '${env[EnvVar.pathTibiaArchive]}/images/$folder/$image',
      backgroundColor: Colors.transparent,
      borderColor: Colors.transparent,
    );
  }

  Widget _name() {
    if (expandedView) {
      return Text(
        widget.entry.name ?? '',
        style: const TextStyle(
          fontSize: 13,
          height: 16 / 13,
          color: AppColors.primary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.entry.name ?? '',
      style: const TextStyle(
        fontSize: 13,
        height: 32 / 13,
        color: AppColors.primary,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _categoryLabel() => Text(
        widget.entry.category == 'spell' ? 'Spell' : 'Creature',
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textSecondary,
        ),
      );

  Widget _divider({EdgeInsetsGeometry? margin}) => Container(
        margin: margin,
        child: const Divider(height: 1, color: AppColors.bgDefault),
      );

  Widget _text() => Padding(
        padding: const EdgeInsets.all(12),
        child: BetterText(
          _resultText,
          style: const TextStyle(
            fontSize: 12,
            height: 18 / 12,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.left,
        ),
      );

  String get _resultText {
    final String filter = libraryCtrl.searchController.text;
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
        color: AppColors.bgPaper,
        hoverColor: AppColors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          expandedView ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
          size: 17,
        ),
      );

  void _toggleView() => setState(() => expandedView = !expandedView);
}
