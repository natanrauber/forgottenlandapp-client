import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenland/modules/home/views/widgets/overview_calendar.dart';

void main() {
  test('calendar shows both events before they start', () {
    final List<CalendarEvent> visible =
        OverviewCalendar.visibleOn(DateTime(2026, 12, 21));
    expect(visible.length, 2);
    expect(visible[0].statusOn(DateTime(2026, 12, 21)), 'Tomorrow');
    expect(visible[1].statusOn(DateTime(2026, 12, 21)), 'in 2 days');
  });

  test('double XP is active Dec 23-27 and gone at the Dec 28 save', () {
    expect(
      OverviewCalendar.events[1].statusOn(DateTime(2026, 12, 23)),
      'Active',
    );
    final List<CalendarEvent> visible =
        OverviewCalendar.visibleOn(DateTime(2026, 12, 28));
    expect(visible.length, 1);
    expect(visible.single.name, 'Winterlight Solstice');
  });

  test('winterlight reward week, then the calendar hides itself', () {
    expect(
      OverviewCalendar.events[0].statusOn(DateTime(2027, 1, 11)),
      'Reward week',
    );
    expect(OverviewCalendar.visibleOn(DateTime(2027, 1, 17)), isEmpty);
  });
}
