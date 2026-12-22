import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenland/modules/home/views/widgets/overview_calendar.dart';

void main() {
  // Shape served by the FL API /calendar (official Tibia.com
  // calendar via ETL cache); dates here are fixture data only.
  final List<CalendarEvent> events = <Map<String, dynamic>>[
    <String, dynamic>{
      'name': 'Winterlight Solstice',
      'description': 'The Percht Queen awakens. Boat from Svargrond.',
      'start': '2026-12-22',
      'end': '2027-01-10',
    },
    <String, dynamic>{
      'name': 'XP/Skill Event',
      'description': 'Double experience and skill.',
      'start': '2026-12-23',
      'end': '2026-12-28',
    },
    <String, dynamic>{
      'name': 'Full Moon',
      'description': '',
      'start': '2026-12-12',
      'end': '2026-12-15',
    },
    <String, dynamic>{
      'name': 'Tibia Anniversary',
      'description': '',
      'start': '2027-01-07',
      'end': '2027-01-10',
    },
  ].map(CalendarEvent.fromJson).toList();

  test('shows active + starting within 14 days, hides past/far', () {
    final List<CalendarEvent> visible =
        OverviewCalendar.visibleOn(DateTime(2026, 12, 22), events);
    expect(visible.map((CalendarEvent e) => e.name),
        <String>['Winterlight Solstice', 'XP/Skill Event']);
    expect(visible[0].statusOn(DateTime(2026, 12, 22)), 'Active');
    expect(visible[1].statusOn(DateTime(2026, 12, 22)), 'Tomorrow');
    expect(visible[1].range, 'Dec 23 – 28');
    expect(visible[0].range, 'Dec 22 – Jan 10');
    expect(visible[0].detail, 'The Percht Queen awakens.');
  });

  test('event drops out at its ending server save', () {
    final List<CalendarEvent> visible =
        OverviewCalendar.visibleOn(DateTime(2026, 12, 28), events);
    expect(visible.map((CalendarEvent e) => e.name),
        contains('Winterlight Solstice'));
    expect(visible.map((CalendarEvent e) => e.name),
        isNot(contains('XP/Skill Event')));
  });

  test('card hides itself when nothing is active or upcoming', () {
    expect(OverviewCalendar.visibleOn(DateTime(2027, 2, 1), events), isEmpty);
    expect(
        OverviewCalendar.visibleOn(DateTime(2026, 12, 22), const []), isEmpty);
  });
}
