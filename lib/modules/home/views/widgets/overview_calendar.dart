import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';

/// One static Tibia event. [end] is the server save it ends at, so
/// the event is active on the Tibia days before it.
class CalendarEvent {
  const CalendarEvent({
    required this.name,
    required this.detail,
    required this.range,
    required this.icon,
    required this.color,
    required this.start,
    required this.end,
    this.rewardStart,
  });

  final String name;
  final String detail;
  final String range;
  final IconData icon;
  final Color color;
  final DateTime start;
  final DateTime end;
  final DateTime? rewardStart;

  bool isVisibleOn(DateTime day) => day.isBefore(end);

  String statusOn(DateTime day) {
    if (rewardStart != null && !day.isBefore(rewardStart!)) {
      return 'Reward week';
    }
    if (!day.isBefore(start)) return 'Active';
    final int days = start.difference(day).inDays;
    return days == 1 ? 'Tomorrow' : 'in $days days';
  }
}

/// Minimal static events calendar: known Tibia event dates only, no
/// API/ETL. Rows drop out as each event ends; the widget hides
/// itself once every event is over.
class OverviewCalendar extends StatelessWidget {
  const OverviewCalendar({super.key, this.spacing = 12});

  /// Gap below the calendar; omitted entirely once it hides itself.
  final double spacing;

  static final List<CalendarEvent> events = <CalendarEvent>[
    CalendarEvent(
      name: 'Winterlight Solstice',
      detail: 'Then 1 week of 2× respawn & regen',
      range: 'Dec 22 – Jan 10',
      icon: CupertinoIcons.snow,
      color: AppColors.blue,
      start: DateTime(2026, 12, 22),
      // Reward week runs one week past the Jan 10 server save.
      end: DateTime(2027, 1, 17),
      rewardStart: DateTime(2027, 1, 10),
    ),
    CalendarEvent(
      name: 'Double XP & Skill',
      detail: 'Offline training also doubled',
      range: 'Dec 23 – 28',
      icon: CupertinoIcons.bolt_fill,
      color: AppColors.yellow,
      start: DateTime(2026, 12, 23),
      end: DateTime(2026, 12, 28),
    ),
  ];

  static List<CalendarEvent> visibleOn(DateTime day) =>
      events.where((CalendarEvent e) => e.isVisibleOn(day)).toList();

  @override
  Widget build(BuildContext context) {
    final DateTime tibiaNow = DT.tibia.now();
    final DateTime today = DateTime(tibiaNow.year, tibiaNow.month, tibiaNow.day);
    final List<CalendarEvent> visible = visibleOn(today);
    if (visible.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _title(),
        const SizedBox(height: 3),
        _body(visible, today),
        SizedBox(height: spacing),
      ],
    );
  }

  Widget _title() => Container(
        height: 22,
        padding: const EdgeInsets.only(left: 3),
        child: const SelectableText(
          'Events calendar',
          style: TextStyle(fontSize: 11, height: 22 / 11),
        ),
      );

  Widget _body(List<CalendarEvent> visible, DateTime today) => ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.panel),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              width: 2,
              color: AppColors.textSecondary.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < visible.length; i++) _item(i, visible[i], today),
            ],
          ),
        ),
      );

  Widget _item(int index, CalendarEvent event, DateTime today) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        color: index.isOdd ? AppColors.bgPaper : AppColors.bgPaper.withValues(alpha: 0.5),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 18,
              child: Icon(event.icon, size: 14, color: event.color),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    event.name,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 17 / 11,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    event.detail,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10,
                      height: 15 / 10,
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  event.range,
                  maxLines: 1,
                  style: const TextStyle(fontSize: 11, height: 17 / 11),
                ),
                Text(
                  event.statusOn(today),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10,
                    height: 15 / 10,
                    color: event.color,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
