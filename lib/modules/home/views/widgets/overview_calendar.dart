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
    return days == 1 ? 'Tomorrow' : 'In $days days';
  }
}

/// Minimal static events calendar: known Tibia event dates only, no
/// API/ETL. Visuals come from the DS EventCalendarCard; this widget
/// only owns the dates/status and maps them to DS entries. Rows drop
/// out as each event ends; the card hides itself once all are over.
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
    return EventCalendarCard(
      title: 'Events calendar',
      spacing: spacing,
      entries: <EventCalendarEntry>[
        for (final CalendarEvent event in visibleOn(today))
          EventCalendarEntry(
            name: event.name,
            detail: event.detail,
            range: event.range,
            status: event.statusOn(today),
            icon: event.icon,
            color: event.color,
          ),
      ],
    );
  }
}
