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
      return assists.isEmpty || reason.contains(assists)
          ? reason
          : '$reason Assisted by $assists.';
    }
    final String killer = item.killer?.trim() ?? '';
    return killer.isEmpty ? '' : 'Killed by $killer';
  }

  String get _semanticLabel => <String>[
        item.character ?? '',
        'level ${item.level ?? ''}',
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
            padding: const EdgeInsets.all(12),
            color: index.isEven
                ? AppColors.bgPaper
                : AppColors.bgPaper.withValues(alpha: 0.5),
            hoverColor: AppColors.bgHover,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(index == 0 ? AppRadius.card : 0),
                topRight: Radius.circular(index == 0 ? AppRadius.card : 0),
                bottomLeft: Radius.circular(
                    index == itemCount - 1 ? AppRadius.card : 0),
                bottomRight: Radius.circular(
                    index == itemCount - 1 ? AppRadius.card : 0),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(_style.icon, size: 22, color: _style.color),
                const SizedBox(width: 10),
                Expanded(child: _info()),
              ],
            ),
          ),
        ),
      );

  Widget _info() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _row(
            Text(item.character ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, height: 20 / 13)),
            Text('Lv ${item.level ?? ''}',
                style: const TextStyle(
                    fontSize: 13, height: 20 / 13, color: AppColors.primary)),
          ),
          _row(
            _secondary('${item.world ?? ''} · ${item.displayDate}'),
            _amount(item.levelAmountText),
          ),
          _row(
            Row(children: <Widget>[
              Text(item.label,
                  style: TextStyle(
                      fontSize: 12, height: 18 / 12, color: _style.color)),
              if (!_isDeath && item.levelChange.trim() != '→')
                _secondary('  ${item.levelChange}'),
              if (item.isProvisional) ...<Widget>[
                const SizedBox(width: 6),
                const Icon(Icons.schedule, size: 12, color: AppColors.blue),
                const Text(' In progress',
                    style: TextStyle(
                        fontSize: 11, height: 18 / 11, color: AppColors.blue)),
              ],
            ]),
            _amount(item.expAmountText),
          ),
          if (_isDeath && _deathReason.isNotEmpty)
            Text(_deathReason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12,
                    height: 18 / 12,
                    color: AppColors.textSecondary)),
        ],
      );

  Widget _row(Widget left, Widget right) => Row(
        children: <Widget>[
          Expanded(child: left),
          const SizedBox(width: 10),
          right
        ],
      );

  Widget _secondary(String text) => Text(text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          fontSize: 12,
          height: 18 / 12,
          color: AppColors.textSecondary.withValues(alpha: 0.8)));

  Widget _amount(String text) => Text(text,
      style: TextStyle(fontSize: 12, height: 18 / 12, color: _style.color));

  void _onTap() {
    DsAnalytics.componentTap('event_card', 'event_card_${item.type}');
    if (item.character == null) return;
    characterCtrl.searchCtrl.text = item.character!;
    Get.toNamed<dynamic>(Routes.character.name);
    characterCtrl.searchCharacter();
  }
}
