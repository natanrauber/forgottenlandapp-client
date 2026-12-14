import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../character/controllers/character_controller.dart';

class AuctionWidget extends StatefulWidget {
  const AuctionWidget(this.item, {this.index = 0, this.itemCount = 1});

  final Auction item;
  final int index;
  final int itemCount;

  @override
  State<AuctionWidget> createState() => _AuctionWidgetState();
}

class _AuctionWidgetState extends State<AuctionWidget> {
  final CharacterController characterCtrl = Get.find<CharacterController>();

  // Grouped inset row: radius 12, hairline, button semantics with
  // the full auction in the label, analytics (audit 2026-12-13).
  @override
  Widget build(BuildContext context) => GroupedListRow(
        onTap: _onTap,
        analyticsLabel: 'bazaar_card',
        semanticLabel: _semanticLabel,
        isFirst: widget.index == 0,
        isLast: widget.index == widget.itemCount - 1,
        separatorIndent: 12,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            //
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  //
                  SizedBox(
                    height: 20,
                    child: Row(
                      children: <Widget>[
                        //
                        Semantics(
                          label: 'Tibia Coins',
                          image: true,
                          child: ExcludeSemantics(
                            child: Image.asset(
                                'assets/icons/tibia_coin_trusted.png'),
                          ),
                        ),

                        const SizedBox(width: 4),

                        Expanded(child: _name()),
                      ],
                    ),
                  ),

                  _info('World: ${widget.item.world?.name ?? ''}'),

                  _info('Level: <sb>${widget.item.level ?? ''}<sb>'),

                  if (widget.item.minimumBid != null)
                    _info(
                        'Minimum Bid: <sb>${NumberFormat.decimalPattern().format(widget.item.minimumBid)}<sb>'),

                  if (widget.item.currentBid != null)
                    _info(
                        'Current Bid: <sb>${NumberFormat.decimalPattern().format(widget.item.currentBid)}<sb>'),
                ],
              ),
            ),

            _infoIcons(context),
          ],
        ),
      );

  String get _semanticLabel {
    final List<String> parts = <String>[
      widget.item.name ?? '',
      'world ${widget.item.world?.name ?? ''}',
      'level ${widget.item.level ?? ''}',
      if (widget.item.minimumBid != null)
        'minimum bid ${NumberFormat.decimalPattern().format(widget.item.minimumBid)}',
      if (widget.item.currentBid != null)
        'current bid ${NumberFormat.decimalPattern().format(widget.item.currentBid)}',
      if (widget.item.world?.battleyeType != null)
        'BattlEye ${widget.item.world!.battleyeType}',
      if (widget.item.world?.pvpType != null)
        '${widget.item.world!.pvpType} PvP',
    ];
    return parts.where((String p) => p.trim().isNotEmpty).join(', ');
  }

  void _onTap() {
    dismissKeyboard(context);
    _openAuctionExternal();
  }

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
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            color: context.colors.textSecondary,
          ),
        ),
      );

  Widget _infoIcons(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          _battleyeTypeIcon(),
          _pvpType(),
        ],
      );

  Widget _infoIcon({required Widget child}) => Container(
        height: 20,
        margin: const EdgeInsets.only(bottom: 4),
        child: child,
      );

  Widget _battleyeTypeIcon() => Semantics(
        label: 'BattlEye ${widget.item.world?.battleyeType ?? ''}',
        image: true,
        child: ExcludeSemantics(
          child: _infoIcon(
            child: Image.asset(
              'assets/icons/battleye_type/${widget.item.world?.battleyeType?.toLowerCase()}.png',
            ),
          ),
        ),
      );

  Widget _pvpType() => Semantics(
        label: '${widget.item.world?.pvpType ?? ''} PvP',
        image: true,
        child: ExcludeSemantics(
          child: _infoIcon(
            child: Image.asset(
              'assets/icons/pvp_type/${widget.item.world?.pvpType?.toLowerCase().replaceAll(' ', '_')}.png',
            ),
          ),
        ),
      );

  Future<void> _openAuctionExternal() async {
    if (widget.item.url == null) return;
    launchUrlString(widget.item.url!);
  }
}
