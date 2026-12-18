import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenland/modules/events/models/event_entry.dart';
import 'package:forgottenlandapp_utils/utils.dart';

void main() {
  final String today = DT.tibia.today();

  test('deaths today are never provisional (no in-progress clock)', () {
    // Enriched death (real death_time).
    final EventEntry enriched = EventEntry(
      type: 'death',
      date: today,
      deathTime: '${today}T19:35:09.000Z',
    );
    expect(enriched.isProvisional, isFalse);
    expect(enriched.displayDate, 'Today');

    // Placeholder death (sentinel death_time, enrichment pending): the
    // detected death already persists, so no clock either.
    final EventEntry placeholder = EventEntry(
      type: 'death',
      date: today,
      deathTime: '${today}T00:00:00Z',
    );
    expect(placeholder.isProvisional, isFalse);
    expect(placeholder.displayDate, 'Today');
  });

  test('level rows today stay provisional (in-progress clock)', () {
    expect(EventEntry(type: 'advancement', date: today).isProvisional, isTrue);
    expect(EventEntry(type: 'regression', date: today).isProvisional, isTrue);
  });
}
