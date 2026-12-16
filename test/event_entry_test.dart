import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenland/modules/events/models/event_entry.dart';
import 'package:forgottenlandapp_utils/utils.dart';

void main() {
  final String today = DT.tibia.today();

  test('enriched death today is not provisional (no in-progress clock)', () {
    final EventEntry death = EventEntry(
      type: 'death',
      date: today,
      deathTime: '${today}T19:35:09.000Z',
    );
    expect(death.isProvisional, isFalse);
    expect(death.displayDate, 'Today');
  });

  test('placeholder death and level rows today stay provisional', () {
    expect(
      EventEntry(type: 'death', date: today, deathTime: '${today}T00:00:00Z')
          .isProvisional,
      isTrue,
    );
    expect(EventEntry(type: 'regression', date: today).isProvisional, isTrue);
  });
}
