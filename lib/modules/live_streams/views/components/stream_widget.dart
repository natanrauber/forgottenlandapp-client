import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../character/controllers/character_controller.dart';

class StreamWidget extends StatefulWidget {
  const StreamWidget(this.item, {this.index = 0, this.itemCount = 1});

  final LiveStream item;
  final int index;
  final int itemCount;

  @override
  State<StreamWidget> createState() => _StreamWidgetState();
}

class _StreamWidgetState extends State<StreamWidget> {
  final CharacterController characterCtrl = Get.find<CharacterController>();

  // Grouped inset row: radius 12, hairline, button semantics with
  // streamer/title/viewers in the label, analytics (audit).
  @override
  Widget build(BuildContext context) => GroupedListRow(
        onTap: _onTap,
        analyticsLabel: 'stream_card',
        semanticLabel: _semanticLabel,
        isFirst: widget.index == 0,
        isLast: widget.index == widget.itemCount - 1,
        separatorIndent: 12,
        padding: const EdgeInsets.all(12),
        child: MediaQuery.of(context).size.width < 770
            ? _verticalLayout()
            : _horizontalLayout(),
      );

  String get _semanticLabel {
    final List<String> parts = <String>[
      widget.item.userName ?? '',
      widget.item.title ?? '',
      '${widget.item.viewerCount ?? 0} viewers',
      if (widget.item.tags.isNotEmpty) 'tags ${widget.item.tags.join(', ')}',
    ];
    return parts.where((String p) => p.trim().isNotEmpty).join(', ');
  }

  Widget _horizontalLayout() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          //
          _thumbnail(height: 200),

          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _userNameRow(),
                    _viewerCountRow(),
                  ],
                ),
                _title(),
                _tags(widget.item.tags, 10),
                if (_tagCount(widget.item.tags) < widget.item.tags.length)
                  _tags(
                      widget.item.tags.sublist(_tagCount(widget.item.tags)), 5),
              ],
            ),
          ),
        ],
      );

  Widget _verticalLayout() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          //
          _thumbnail(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _userNameRow(),
              _viewerCountRow(),
            ],
          ),
          _title(),
          _tags(widget.item.tags, 10),
          if (_tagCount(widget.item.tags) < widget.item.tags.length)
            _tags(widget.item.tags.sublist(_tagCount(widget.item.tags)), 5),
        ],
      );

  Widget _thumbnail({double? height}) => WebImage(
        widget.item.thumbUrl,
        height: height,
        borderRadius: BorderRadius.circular(AppRadius.iosCard),
        borderThickness: 1,
        borderColor: context.colors.primary,
      );

  Widget _userNameRow() => SizedBox(
        height: 20,
        child: Row(
          children: <Widget>[
            Semantics(
                label: 'Streamer',
                image: true,
                child: ExcludeSemantics(
                    child: Icon(CupertinoIcons.person_fill, size: 18))),
            const SizedBox(width: 4),
            _name(),
          ],
        ),
      );

  Widget _viewerCountRow() => SizedBox(
        height: 20,
        child: Row(
          children: <Widget>[
            Semantics(
                label: 'Viewers',
                image: true,
                child: ExcludeSemantics(
                    child: Icon(CupertinoIcons.eye_fill, size: 16))),
            const SizedBox(width: 4),
            _viewerCount(),
          ],
        ),
      );

  void _onTap() {
    dismissKeyboard(context);
    _openLivestreamExternal();
  }

  Widget _name() => Text(
        widget.item.userName ?? '',
        maxLines: 1,
        style: TextStyle(
          fontSize: 15,
          height: 20 / 15,
          fontWeight: FontWeight.w600,
          color: context.colors.textPrimary,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _viewerCount() => Text(
        widget.item.viewerCount?.toString() ?? '',
        maxLines: 1,
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          fontWeight: FontWeight.w600,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          color: context.colors.textPrimary,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _title() => Container(
        margin: const EdgeInsets.only(top: 8),
        child: BetterText(
          widget.item.title ?? '',
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            color: context.colors.textSecondary,
          ),
        ),
      );

  Widget _tags(List<String> tags, double marginTop) => Container(
        margin: EdgeInsets.only(top: marginTop),
        height: 20,
        child: ListView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemCount: _tagCount(tags),
          itemBuilder: (_, int index) => _tagBuilder(tags, index),
        ),
      );

  int _tagCount(List<String> tags) {
    int count = 0;
    String result = '';
    for (String tag in tags) {
      if (tag.length > 10) tag = tag.substring(0, 10);
      // ignore: use_string_buffers
      result = '$result$tag ';
      if (result.length > (MediaQuery.of(context).size.width > 770 ? 35 : 30))
        return count;
      count++;
    }
    return count;
  }

  Widget _tagBuilder(List<String> tags, int index) {
    final String tag = tags[index];

    return Container(
      margin: const EdgeInsets.only(right: 5),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      height: 20,
      decoration: BoxDecoration(
        color: context.colors.bgDefault,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        children: <Widget>[
          Text(
            _tagText(tag),
            style: TextStyle(
              fontSize: AppTypography.caption,
              height: 20 / 11,
              color: tag == 'Verified'
                  ? context.colors.success
                  : context.colors.textSecondary,
            ),
          ),
          if (tag.length > 10) const SizedBox(width: 1),
          if (tag.length > 10)
            Text(
              '...',
              style: TextStyle(
                fontSize: AppTypography.caption,
                height: 20 / 11,
                letterSpacing: -4,
                color: context.colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  String _tagText(String tag) {
    if (tag.length > 10) return tag.substring(0, 8);
    if (tag == 'Verified') return '$tag ✔️';
    return tag;
  }

  Future<void> _openLivestreamExternal() async {
    launchUrlString(
        'https://twitch.tv/${widget.item.userName?.toLowerCase() ?? ''}');
  }
}
