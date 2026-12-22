import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../models/calendar_event.dart';

export '../../models/calendar_event.dart';

/// Automatic events calendar: renders whatever the API serves from
/// the official Tibia.com calendar. Visuals come from the DS
/// EventCalendarCard (which hides itself when entries are empty);
/// this widget only filters by Tibia day and maps to DS entries.
class OverviewCalendar extends StatelessWidget {
  const OverviewCalendar({super.key, this.spacing = AppSpacing.md});

  /// Gap below the calendar; omitted entirely once it hides itself.
  final double spacing;

  static List<CalendarEvent> visibleOn(
    DateTime day,
    List<CalendarEvent> events,
  ) =>
      events.where((CalendarEvent e) => e.isVisibleOn(day)).toList()
        ..sort((CalendarEvent a, CalendarEvent b) =>
            (a.start ?? day).compareTo(b.start ?? day));

  @override
  Widget build(BuildContext context) {
    final HomeController homeCtrl = Get.find<HomeController>();
    final DateTime tibiaNow = DT.tibia.now();
    final DateTime today =
        DateTime(tibiaNow.year, tibiaNow.month, tibiaNow.day);
    return Obx(
      () => EventCalendarCard(
        title: 'Events calendar',
        spacing: spacing,
        entries: <EventCalendarEntry>[
          for (final CalendarEvent event
              in visibleOn(today, homeCtrl.calendarEvents))
            EventCalendarEntry(
              name: event.name,
              detail: event.detail,
              range: event.range,
              status: event.statusOn(today),
              icon: event.icon,
              color: event.color,
            ),
        ],
      ),
    );
  }
}
