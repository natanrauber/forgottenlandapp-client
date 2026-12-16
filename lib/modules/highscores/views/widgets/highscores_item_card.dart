import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../character/controllers/character_controller.dart';
import '../../../home/views/widgets/overview.dart';
import '../../../user/controllers/user_controller.dart';
import '../../controllers/highscores_controller.dart';

class HighscoresItemCard extends StatefulWidget {
  const HighscoresItemCard({
    required this.index,
    required this.item,
    required this.characterCtrl,
    required this.highscoresCtrl,
    required this.userCtrl,
    this.itemCount,
  });

  final int index;

  /// Visible row count for grouped-list first/last radius; defaults to
  /// the full filtered list (the page passes fewer when data is hidden).
  final int? itemCount;
  final HighscoresEntry item;
  final CharacterController characterCtrl;
  final HighscoresController highscoresCtrl;
  final UserController userCtrl;

  @override
  State<HighscoresItemCard> createState() => _HighscoresItemCardState();
}

class _HighscoresItemCardState extends State<HighscoresItemCard> {
  bool expand = false;

  @override
  Widget build(BuildContext context) => GroupedListRow(
        onTap: _onTap,
        analyticsLabel:
            'highscores_card_${widget.highscoresCtrl.category.value}',
        semanticLabel: _semanticLabel,
        isFirst: widget.index == 0,
        isLast: widget.index == _itemCount - 1,
        borderColor:
            widget.item.supporterTitle == null ? null : context.colors.primary,
        separatorIndent: 12,
        child: _body(),
      );

  int get _itemCount =>
      widget.itemCount ?? widget.highscoresCtrl.filteredList.length;

  String get _semanticLabel {
    final String value = _value.replaceAll(RegExp(r'<[^>]+>'), '');
    return 'Rank ${_rankValue ?? ''}, ${widget.item.name ?? ''}, '
        'level ${widget.item.level ?? ''} ${widget.item.world?.name ?? ''}, $value';
  }

  Widget _body() {
    final bool wide = MediaQuery.of(context).size.width >= 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 20),
          child: Row(
            children: <Widget>[
              _rank(),
              const SizedBox(width: 8),
              Expanded(child: _name()),
              if (wide) const SizedBox(width: 10),
              if (wide) _amount(_value, valueColor: _onlineTimeColor),
            ],
          ),
        ),
        _info('${widget.item.level ?? ''} ${widget.item.world?.name ?? ''}'),
        if (!wide)
          Align(
            alignment: Alignment.centerRight,
            child: _amount(_value, valueColor: _onlineTimeColor),
          ),
        if (widget.highscoresCtrl.category.value == 'Rook Master' && expand)
          _skillsPosition(widget.item),
      ],
    );
  }

  void _onTap() {
    dismissKeyboard(context);
    if (widget.highscoresCtrl.category.value == 'Rook Master')
      return setState(() => expand = !expand);
    _loadCharacter(context);
  }

  Future<void> _loadCharacter(BuildContext context) async {
    if (widget.item.name == null) return;
    widget.characterCtrl.searchCtrl.text = widget.item.name!;
    Get.toNamed<dynamic>(Routes.character.name);
    widget.characterCtrl.searchCharacter();
  }

  Widget _rank() => Container(
        height: 18,
        width: 11 + ((_rankValue ?? '').length * 7),
        margin: const EdgeInsets.symmetric(vertical: 1),
        padding: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.primary,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: context.colors.separator),
        ),
        child: Text(
          _rankValue ?? '',
          style: TextStyle(
            fontSize: AppTypography.caption,
            height: 14 / 11,
            fontWeight: FontWeight.w600,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            color: context.colors.onPrimary,
          ),
        ),
      );

  // Widget _rankImage() {
  //   final int length = (_rankValue ?? ' ').length;
  //   final AssetImage? image = widget.highscoresCtrl.images['assets/icons/rank/rank$length.png'];
  //   if (image == null) return Container();
  //   return Image(image: image);
  // }

  String? get _rankValue {
    if (_showFilteredRank) return (widget.index + 1).toString();
    return widget.item.rank?.toString();
  }

  bool get _showFilteredRank {
    // if (widget.highscoresCtrl.category.value == 'Experience gained') return true;
    // if (widget.highscoresCtrl.category.value == 'Online time') return true;
    if (widget.highscoresCtrl.searchController.text.isNotEmpty) return false;
    return widget.highscoresCtrl.rawList.length !=
        widget.highscoresCtrl.filteredList.length;
  }

  // Events hierarchy (audit 2026-12-13): name 15/20 semibold,
  // info 13/18 secondary, amounts 13/18 semibold tabular right.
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

  Widget _amount(String text, {Color? valueColor}) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 18),
        child: valueColor == null
            ? BetterText(
                text,
                selectable: false,
                maxLines: 1,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  color: context.colors.textSecondary,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : Text.rich(
                TextSpan(children: <InlineSpan>[
                  TextSpan(text: text.substring(0, text.lastIndexOf(' ') + 1)),
                  TextSpan(
                      text: text.substring(text.lastIndexOf(' ') + 1),
                      style: TextStyle(color: valueColor)),
                ]),
                maxLines: 1,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  color: context.colors.textSecondary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
      );

  String get _value {
    final bool hideData =
        LIST.premiumCategories.contains(widget.highscoresCtrl.category.value) &&
            widget.userCtrl.isLoggedIn.value != true;

    if (hideData) return '<primary>???<primary>';
    if (_rankName == 'Experience gained')
      return '$_rankName <green>+${widget.item.stringValue}<green>';
    if (_rankName == 'Online time') return _onlineTimeValue;
    return '$_rankName <blue>${widget.item.stringValue ?? ''}<blue>';
  }

  String get _rankName {
    final String name = widget.highscoresCtrl.category.value;
    if (name == 'Rook Master') return 'Total points';
    return name;
  }

  String get _onlineTimeValue => '$_rankName ${widget.item.onlineTime ?? ''}';

  /// Same yellow-to-red heat gradient as the Online time preview
  /// widget, scaled by the timeframe (today: minutes since server
  /// save, like the preview's topValue).
  Color? get _onlineTimeColor {
    if (_rankName != 'Online time') return null;
    final RegExpMatch? m = RegExp(r'(?:(\d+)d)?(\d+)h(\d+)m')
        .firstMatch(widget.item.onlineTime ?? '');
    if (m == null) return null;
    final int minutes = int.parse(m.group(1) ?? '0') * 1440 +
        int.parse(m.group(2)!) * 60 +
        int.parse(m.group(3)!);
    final String timeframe = widget.highscoresCtrl.timeframe.value;
    final int days = timeframe.contains('365')
        ? 365
        : timeframe.contains('30')
            ? 30
            : timeframe.contains('7')
                ? 7
                : 1;
    final int top = timeframe == 'Today'
        ? DT.tibia.now().hour * 60 + DT.tibia.now().minute
        : days * 1440;
    return valueGradientColor(
        context.colors.heatLow, context.colors.heatHigh, minutes, top);
  }

  Widget _skillsPosition(HighscoresEntry entry) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _info(''),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _info('Parameter'),
                  _info(' Level:'),
                  _info(' Fist:'),
                  _info(' Axe:'),
                  _info(' Club:'),
                  _info(' Sword:'),
                  _info(' Distance:'),
                  _info(' Shielding:'),
                  _info(' Fishing:'),
                ],
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _info('Level'),
                  _info(' ${entry.level ?? 'n/a'}'),
                  _info(' ${entry.expanded?.fist.value ?? 'n/a'}'),
                  _info(' ${entry.expanded?.axe.value ?? 'n/a'}'),
                  _info(' ${entry.expanded?.club.value ?? 'n/a'}'),
                  _info(' ${entry.expanded?.sword.value ?? 'n/a'}'),
                  _info(' ${entry.expanded?.distance.value ?? 'n/a'}'),
                  _info(' ${entry.expanded?.shielding.value ?? 'n/a'}'),
                  _info(' ${entry.expanded?.fishing.value ?? 'n/a'}'),
                ],
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _info('Rank'),
                  _info(entry.expanded?.experience.value == null
                      ? ''
                      : ' #${entry.expanded?.experience.position}'),
                  _info(entry.expanded?.fist.value == null
                      ? ''
                      : ' #${entry.expanded?.fist.position}'),
                  _info(entry.expanded?.axe.value == null
                      ? ''
                      : ' #${entry.expanded?.axe.position}'),
                  _info(entry.expanded?.club.value == null
                      ? ''
                      : ' #${entry.expanded?.club.position}'),
                  _info(entry.expanded?.sword.value == null
                      ? ''
                      : ' #${entry.expanded?.sword.position}'),
                  _info(entry.expanded?.distance.value == null
                      ? ''
                      : ' #${entry.expanded?.distance.position}'),
                  _info(entry.expanded?.shielding.value == null
                      ? ''
                      : ' #${entry.expanded?.shielding.position}'),
                  _info(entry.expanded?.fishing.value == null
                      ? ''
                      : ' #${entry.expanded?.fishing.position}'),
                ],
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _info('Points'),
                  _info(entry.expanded?.experience.value == null
                      ? ''
                      : ' +${entry.expanded?.experience.points}'),
                  _info(entry.expanded?.fist.value == null
                      ? ''
                      : ' +${entry.expanded?.fist.points}'),
                  _info(entry.expanded?.axe.value == null
                      ? ''
                      : ' +${entry.expanded?.axe.points}'),
                  _info(entry.expanded?.club.value == null
                      ? ''
                      : ' +${entry.expanded?.club.points}'),
                  _info(entry.expanded?.sword.value == null
                      ? ''
                      : ' +${entry.expanded?.sword.points}'),
                  _info(entry.expanded?.distance.value == null
                      ? ''
                      : ' +${entry.expanded?.distance.points}'),
                  _info(entry.expanded?.shielding.value == null
                      ? ''
                      : ' +${entry.expanded?.shielding.points}'),
                  _info(entry.expanded?.fishing.value == null
                      ? ''
                      : ' +${entry.expanded?.fishing.points}'),
                ],
              ),
            ],
          ),
        ],
      );

  // Widget _infoIcons(BuildContext context) => Column(
  //       crossAxisAlignment: CrossAxisAlignment.end,
  //       children: <Widget>[
  //         if (_showGlobalRank) _globalRank(),
  //         _battleyeTypeIcon(),
  //         _pvpType(),
  //       ],
  //     );

  // Widget _infoIcon({required Widget child}) => Container(
  //       height: 20,
  //       margin: const EdgeInsets.only(bottom: 4),
  //       child: child,
  //     );

  // Widget _battleyeTypeIcon() {
  //   final String? type = widget.item.world?.battleyeType?.toLowerCase();
  //   final AssetImage? image = widget.highscoresCtrl.images['assets/icons/battleye_type/$type.png'];
  //   if (image == null) return _infoIcon(child: Container());
  //   return _infoIcon(child: Image(image: image));
  // }

  // Widget _pvpType() {
  //   final String? type = widget.item.world?.pvpType?.toLowerCase().replaceAll(' ', '_');
  //   final AssetImage? image = widget.highscoresCtrl.images['assets/icons/pvp_type/$type.png'];
  //   if (image == null) return _infoIcon(child: Container());
  //   return _infoIcon(child: Image(image: image));
  // }

  // Widget _globalRank() => _infoIcon(
  //       child: Stack(
  //         alignment: Alignment.center,
  //         children: <Widget>[
  //           _globalRankImage(),
  //           Container(
  //             padding: const EdgeInsets.only(left: 16),
  //             child: Text(
  //               _globalRankValue ?? '',
  //               style: const TextStyle(
  //                 fontSize: AppTypography.captionSmall,
  //                 height: 13 / 11,
  //                 fontWeight: FontWeight.w600,
  //                 color: context.colors.bgDefault,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     );

  // Widget _globalRankImage() {
  //   final int length = (_globalRankValue ?? ' ').length;
  //   final AssetImage? image = widget.highscoresCtrl.images['assets/icons/rank/globalrank$length.png'];
  //   if (image == null) return Container();
  //   return Image(image: image);
  // }

  // String? get _globalRankValue {
  //   if (widget.highscoresCtrl.category.value == 'Experience gained') {
  //     return (widget.highscoresCtrl.rawList.indexOf(widget.item) + 1).toString();
  //   }
  //   if (widget.highscoresCtrl.category.value == 'Online time') {
  //     return (widget.highscoresCtrl.rawList.indexOf(widget.item) + 1).toString();
  //   }
  //   return widget.item.rank.toString();
  // }
}
