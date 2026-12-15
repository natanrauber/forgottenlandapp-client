import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

import '../../controllers/npcs_controller.dart';

class NpcWidget extends StatefulWidget {
  const NpcWidget(this.npc, {this.index = 0, this.itemCount = 1});

  final NPC npc;

  /// Position in the grouped list, for first/last corner radius.
  final int index;
  final int itemCount;

  @override
  State<NpcWidget> createState() => _NpcWidgetState();
}

class _NpcWidgetState extends State<NpcWidget> {
  bool isLoading = false;
  bool expandedView = false;
  bool transcriptLoadFailed = false;

  NpcsController npcsCtrl = Get.find<NpcsController>();

  bool get _isFirst => widget.index == 0;
  bool get _isLast => widget.index == widget.itemCount - 1;

  // Grouped inset row (radius 12 + hairline), like books/creatures.
  @override
  Widget build(BuildContext context) => GroupedListRow(
        isFirst: _isFirst,
        isLast: _isLast,
        padding: EdgeInsets.zero,
        child: expandedView ? _expandedBody() : _header(),
      );

  Widget _header() => ClickableContainer(
        onTap: _toggleView,
        analyticsLabel: 'npc_card_toggle',
        semanticLabel:
            '${expandedView ? 'Collapse' : 'Expand'} ${widget.npc.name ?? 'NPC'}',
        semanticExpanded: expandedView,
        padding: const EdgeInsets.all(12),
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
            top: _isFirst
                ? const Radius.circular(AppRadius.iosCard)
                : Radius.zero,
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

  // Same SQM anchoring as creatures: at least 32x32, sprite
  // bottom-right, larger sprites expand the box.
  Widget _sprite() => Container(
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        alignment: Alignment.bottomRight,
        child: WebImage(
          '${env[EnvVar.pathTibiaArchive]}/images/npcs/${widget.npc.name?.replaceAll(' ', '_')}.png',
          fit: BoxFit.none,
          backgroundColor: Colors.transparent,
          borderColor: Colors.transparent,
          semanticLabel: widget.npc.name,
        ),
      );

  Widget _name() {
    if (expandedView) {
      return Text(
        widget.npc.name ?? '',
        style: TextStyle(
          fontSize: 15,
          height: 20 / 15,
          fontWeight: FontWeight.w600,
          color: context.colors.textPrimary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.npc.name ?? '',
      style: TextStyle(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w600,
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
            fontSize: AppTypography.body,
            height: 18 / 13,
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.left,
        ),
      );

  String get _resultText {
    // A failed transcript load is not the same as an NPC with no known
    // dialogues, and it only affects this row — never the whole list
    // page (issue #18). Collapsing and re-expanding retries the load.
    if (transcriptLoadFailed) {
      return 'Could not load this NPC\'s transcript. Collapse and expand to try again.';
    }
    if (widget.npc.transcripts == null) return 'There are no records of known dialogues from this NPC.';
    final StringBuffer buffer = StringBuffer();
    final List<String> aux = (widget.npc.transcripts ?? '').split('\n');
    for (String e in aux) {
      e = e.contains('Player:')
          ? '<blue>${e.trim()}<blue>'
          : '<lBlue>${e.trim()}<lBlue>';
      buffer.write(buffer.isEmpty ? e : '\n$e');
    }
    return buffer.toString();
  }

  // Chevron only: header is the single toggle action (audit).
  Widget _toggleViewButton() => ExcludeSemantics(
        child: SizedBox(
          height: 44,
          width: 44,
          child: Center(
            child: isLoading
                ? _loading()
                : Icon(
                    expandedView
                        ? CupertinoIcons.chevron_up
                        : CupertinoIcons.chevron_down,
                    size: 17,
                    color: context.colors.textSecondary,
                  ),
          ),
        ),
      );

  Future<void> _toggleView() async {
    if (expandedView) return setState(() => expandedView = false);
    if (!expandedView && widget.npc.transcripts != null)
      return setState(() => expandedView = true);

    setState(() => isLoading = true);
    final MyHttpResponse? result = await npcsCtrl.getTranscripts(widget.npc);
    if (!mounted) return;
    setState(() {
      isLoading = false;
      expandedView = true;
      transcriptLoadFailed = result?.error ?? true;
    });
  }

  Widget _loading() => SizedBox(
        height: 17,
        width: 17,
        child: Center(
          child: LoadingIndicator(color: context.colors.primary),
        ),
      );
}
