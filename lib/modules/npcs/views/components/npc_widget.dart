import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../controllers/npcs_controller.dart';

class NpcWidget extends StatefulWidget {
  const NpcWidget(this.npc);

  final NPC npc;

  @override
  State<NpcWidget> createState() => _NpcWidgetState();
}

class _NpcWidgetState extends State<NpcWidget> {
  bool isLoading = false;
  bool expandedView = false;

  NpcsController npcsCtrl = Get.find<NpcsController>();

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

  Widget _sprite() => WebImage(
        '${env[EnvVar.pathTibiaArchive]}/images/npcs/${widget.npc.name?.replaceAll(' ', '_')}.png',
        backgroundColor: Colors.transparent,
        borderColor: Colors.transparent,
      );

  Widget _name() {
    if (expandedView) {
      return Text(
        widget.npc.name ?? '',
        style: const TextStyle(
          color: AppColors.primary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.npc.name ?? '',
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
    if (widget.npc.transcripts == null) return 'There are no records of known dialogues from this NPC.';
    final StringBuffer buffer = StringBuffer();
    final List<String> aux = (widget.npc.transcripts ?? '').split('\n');
    for (String e in aux) {
      e = e.contains('Player:') ? '<blue>${e.trim()}<blue>' : '<lBlue>${e.trim()}<lBlue>';
      buffer.write(buffer.isEmpty ? e : '\n$e');
    }
    return buffer.toString();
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
        child: isLoading
            ? _loading()
            : Icon(
                expandedView ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
                size: AppIconSize.lg,
              ),
      );

  Future<void> _toggleView() async {
    if (expandedView) return setState(() => expandedView = false);
    if (!expandedView && widget.npc.transcripts != null) return setState(() => expandedView = true);

    setState(() => isLoading = true);
    await npcsCtrl.getTranscripts(widget.npc);
    setState(() {
      isLoading = false;
      expandedView = true;
    });
  }

  Widget _loading() => const SizedBox(
        height: 17,
        width: 17,
        child: Center(
          child: LoadingIndicator(color: AppColors.primary),
        ),
      );
}
