// Regression tests for issue #31: a 30 -> 29 boundary regression's
// exp_after is only a floor (the ETL stores the minimum exp for level
// 29, 330,400, because snapshots only contain level 30+ characters and
// the character endpoint does not expose current exp). The exp lost
// shown for such rows is a maximum and must read "up to ...", while
// every other event type keeps showing the exact amount.
import 'package:flutter_test/flutter_test.dart';

import 'package:forgottenland/modules/events/models/event_entry.dart';

void main() {
  group('boundary regression 30 -> 29 (exp_after is a floor)', () {
    // expBefore is the minimum exp for level 30; expAfter is the
    // minimum exp for level 29, exactly what the ETL stores.
    final EventEntry entry = EventEntry(
      type: 'regression',
      level: 29,
      previousLevel: 30,
      expBefore: 368300,
      expAfter: 330400,
    );

    test('level amount stays exact', () {
      expect(entry.levelAmountText, '-1 level');
    });

    test('exp amount is an upper bound, not exact', () {
      expect(entry.expAmountText, 'up to -37,900 exp');
    });

    test('compact amount is an upper bound, rounded up', () {
      // 37,900 rounds up to 38k so "up to" never understates the loss.
      expect(entry.compactAmountText, '-1 · up to -38k exp');
    });

    test('dropping from above 30 to 29 is also a boundary row', () {
      final EventEntry multi = EventEntry(
        type: 'regression',
        level: 29,
        previousLevel: 32,
        expBefore: 452600,
        expAfter: 330400,
      );
      expect(multi.levelAmountText, '-3 levels');
      expect(multi.expAmountText, 'up to -122,200 exp');
      expect(multi.compactAmountText, '-3 · up to -123k exp');
    });
  });

  group('exact amounts are unchanged', () {
    test('normal regression above the boundary', () {
      // 31 -> 30: both snapshots are level 30+, so exp_after is the real
      // snapshot value even though it equals the level-30 minimum here.
      final EventEntry entry = EventEntry(
        type: 'regression',
        level: 30,
        previousLevel: 31,
        expBefore: 410000,
        expAfter: 368300,
      );
      expect(entry.expAmountText, '-41,700 exp');
      expect(entry.compactAmountText, '-1 · -42k exp');
    });

    test('regression to 29 with a real exp_after above the floor', () {
      // If the ETL ever stores the real exp_after, it differs from the
      // floor and the amount is exact again.
      final EventEntry entry = EventEntry(
        type: 'regression',
        level: 29,
        previousLevel: 30,
        expBefore: 368300,
        expAfter: 335000,
      );
      expect(entry.expAmountText, '-33,300 exp');
      expect(entry.compactAmountText, '-1 · -33k exp');
    });

    test('advancement', () {
      final EventEntry entry = EventEntry(
        type: 'advancement',
        level: 31,
        previousLevel: 30,
        expBefore: 368300,
        expAfter: 410000,
      );
      expect(entry.levelAmountText, '+1 level');
      expect(entry.expAmountText, '+41,700 exp');
      expect(entry.compactAmountText, '+1 · +42k exp');
    });

    test('death shows no amounts, boundary pair included', () {
      final EventEntry entry = EventEntry(
        type: 'death',
        level: 29,
        previousLevel: 30,
        expBefore: 368300,
        expAfter: 330400,
      );
      expect(entry.levelAmountText, '');
      expect(entry.expAmountText, '');
      expect(entry.compactAmountText, '');
    });
  });
}
