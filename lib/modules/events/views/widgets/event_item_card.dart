import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../character/controllers/character_controller.dart';
import '../../models/event_entry.dart';

/// Event row in the master highscores-card idiom: alternating bgPaper
/// rows, 12px padding, master type sizes, master palette only.
/// Layout keeps the agreed hierarchy:
///   name          | Lv N
///   world + date  | level gain/loss   (level up/down only)
///   event         | exp gain/loss     (level up/down only)
///   reason/killer                      (death only, when present)
class EventItemCard extends StatelessWidget {
  const EventItemCard({
    super.key,
    required this.index,
    required this.item,
    required this.itemCount,
    required this.characterCtrl,
  });

  final int index;
  final int itemCount;
  final EventEntry item;
  final CharacterController characterCtrl;

  bool get _isDeath => item.type == 'death';
  EventStyle get _style => EventStyle.of(item.type);

  String get _deathReason {
    final String reason = item.reason?.trim() ?? '';
    if (reason.isNotEmpty) {
      final String assists = item.assists?.trim() ?? '';
      return assists.isEmpty || reason.contains(assists) ? reason : '$reason Assisted by $assists.';
    }
    final String killer = item.killer?.trim() ?? '';
    return killer.isEmpty ? '' : 'Killed by $killer';
  }

  String get _semanticLabel => <String>[
        item.character ?? '',
        'level ${item.displayLevel ?? ''}',
        item.label,
        if (!_isDeath) item.levelChange,
        if (item.levelAmountText.isNotEmpty) item.levelAmountText,
        if (item.expAmountText.isNotEmpty) item.expAmountText,
        '${item.world ?? ''}, ${item.displayDate}',
        if (item.isProvisional) 'in progress',
        if (_isDeath && _deathReason.isNotEmpty) _deathReason,
      ].where((String p) => p.trim().isNotEmpty).join(', ');

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        button: true,
        label: _semanticLabel,
        onTap: _onTap,
        child: ExcludeSemantics(
          child: ClickableContainer(
            onTap: _onTap,
            padding: EdgeInsets.all(AppSpacing.md),
            color: index.isEven ? context.colors.bgPaper : context.colors.bgPaper.withValues(alpha: 0.5),
            hoverColor: context.colors.bgHover,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(index == 0 ? AppRadius.card : 0),
                topRight: Radius.circular(index == 0 ? AppRadius.card : 0),
                bottomLeft: Radius.circular(index == itemCount - 1 ? AppRadius.card : 0),
                bottomRight: Radius.circular(index == itemCount - 1 ? AppRadius.card : 0),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(_style.icon, size: AppIconSize.lg, color: _style.color),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: _info(context)),
              ],
            ),
          ),
        ),
      );

  Widget _info(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _row(
            Text(item.character ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('Lv ${item.displayLevel ?? ''}', style: const TextStyle(color: AppColors.primary)),
          ),
          _row(
            Row(children: <Widget>[
              Flexible(child: _secondary(context, '${item.world ?? ''} · ${item.displayDate}')),
              if (item.isProvisional) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                const Icon(Icons.schedule, size: 12, color: AppColors.orange),
              ],
            ]),
            _amount(item.levelAmountText),
          ),
          _row(
            Row(children: <Widget>[
              Text(item.label, style: TextStyle(color: _style.color)),
              if (!_isDeath && item.levelChange.trim() != '→') _secondary(context, '  ${item.levelChange}'),
            ]),
            _amount(item.expAmountText),
          ),
          if (_isDeath && _deathReason.isNotEmpty)
            Text(_deathReason,
                maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.colors.textSecondary)),
        ],
      );

  Widget _row(Widget left, Widget right) => Row(
        children: <Widget>[Expanded(child: left), const SizedBox(width: AppSpacing.legacy10), right],
      );

  Widget _secondary(BuildContext context, String text) => Text(text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: context.colors.textSecondary.withValues(alpha: 0.8)));

  Widget _amount(String text) => Text(text, style: TextStyle(color: _style.color));

  void _onTap() {
    DsAnalytics.componentTap('event_card', 'event_card_${item.type}');
    if (item.character == null) return;
    characterCtrl.searchCtrl.text = item.character!;
    Get.toNamed<dynamic>(Routes.character.name);
    characterCtrl.searchCharacter();
  }
}
