import 'package:forgottenlandapp_utils/utils.dart';
import 'package:intl/intl.dart';

class EventEntry {
  EventEntry({
    this.character,
    this.world,
    this.type,
    this.level,
    this.previousLevel,
    this.expBefore,
    this.expAfter,
    this.date,
    this.killer,
    this.reason,
  });

  EventEntry.fromJson(Map<String, dynamic> json) {
    character = json['character'] as String?;
    world = json['world'] as String?;
    type = json['type'] as String?;
    level = (json['level'] as num?)?.toInt();
    previousLevel = (json['previous_level'] as num?)?.toInt();
    expBefore = (json['exp_before'] as num?)?.toInt();
    expAfter = (json['exp_after'] as num?)?.toInt();
    date = json['date'] as String?;
    killer = json['killer'] as String?;
    reason = json['reason'] as String?;
  }

  String? character;
  String? world;
  String? type;
  int? level;
  int? previousLevel;
  int? expBefore;
  int? expAfter;
  String? date;
  String? killer;
  String? reason;

  String get label {
    switch (type) {
      case 'advancement':
        return 'Level up';
      case 'regression':
        return 'Level down';
      case 'death':
        return 'Death';
      default:
        return type ?? '';
    }
  }

  String get levelChange => '${previousLevel ?? ''} → ${level ?? ''}';

  /// Signed level change: +1/+2 for advancements, -1/-2 for level
  /// downs, 0 for deaths.
  int get levelDelta => (level ?? 0) - (previousLevel ?? 0);

  /// Signed exp change that day, or null when either snapshot is missing.
  int? get expDelta =>
      expBefore == null || expAfter == null ? null : expAfter! - expBefore!;

  bool get _showsAmounts => type == 'advancement' || type == 'regression';

  /// Total experience required to reach [level] in Tibia:
  /// 50/3 * (level^3 - 6*level^2 + 17*level - 12). Same formula the ETL
  /// uses for its boundary rows (forgottenlandapp-etl _minExpForLevel).
  static int _minExpForLevel(int level) =>
      (50 * (level * level * level - 6 * level * level + 17 * level - 12)) ~/ 3;

  /// Boundary regression (e.g. 30 -> 29, issue #31): snapshots only
  /// contain level 30+ characters, so when a character drops below 30
  /// the ETL cannot see their real exp and stores exp_after as the
  /// minimum exp for the new level — a floor, with the real value
  /// somewhere between that floor and exp_before. The exp lost derived
  /// from it is therefore a maximum ("up to"), not an exact amount.
  /// The API passes rows through with no flag for this, so it is
  /// inferred here: a regression from 30+ to below 30 whose exp_after
  /// is exactly that floor. (If the ETL ever stores the real exp_after,
  /// it will differ from the floor and the amount shows as exact again.)
  bool get _expAfterIsFloor =>
      type == 'regression' &&
      level != null &&
      level! < 30 &&
      (previousLevel ?? 0) >= 30 &&
      expAfter != null &&
      expAfter == _minExpForLevel(level!);

  /// "+2 levels" / "-1 level" for level up/down; deaths show no amounts.
  String get levelAmountText {
    if (!_showsAmounts || levelDelta == 0) return '';
    final String sign = levelDelta > 0 ? '+' : '-';
    final int n = levelDelta.abs();
    return '$sign$n ${n == 1 ? 'level' : 'levels'}';
  }

  /// "+1,234,567 exp" / "-70,000 exp" (thousand separators, like the
  /// bazaar's NumberFormat.decimalPattern); deaths show no amounts.
  /// Boundary regressions (30 -> 29) read "up to -37,900 exp": exp_after
  /// is only a floor there, so the loss shown is the most it can be.
  String get expAmountText {
    final int? delta = expDelta;
    if (!_showsAmounts || delta == null || delta == 0) return '';
    final String sign = delta > 0 ? '+' : '-';
    final String amount =
        '$sign${NumberFormat.decimalPattern().format(delta.abs())} exp';
    return _expAfterIsFloor && delta < 0 ? 'up to $amount' : amount;
  }

  /// Compact amounts for the 30px widget rows: "+2 · +1.2M exp" /
  /// "-1 · -70k exp"; deaths show no amounts. Boundary regressions
  /// (30 -> 29) read "-1 · up to -38k exp", rounded up so the "up to"
  /// amount never understates the maximum loss.
  String get compactAmountText {
    if (!_showsAmounts || levelDelta == 0) return '';
    final String level = '${levelDelta > 0 ? '+' : ''}$levelDelta';
    final int? delta = expDelta;
    if (delta == null || delta == 0) return level;
    final int abs = delta.abs();
    final String sign = delta > 0 ? '+' : '-';
    final bool upTo = _expAfterIsFloor && delta < 0;
    final String exp;
    if (abs >= 1000000) {
      final double millions =
          upTo ? (abs / 100000).ceil() / 10 : abs / 1000000;
      exp = '$sign${millions.toStringAsFixed(1)}M exp';
    } else if (abs >= 1000) {
      final int thousands = upTo ? (abs / 1000).ceil() : (abs / 1000).round();
      exp = '$sign${thousands}k exp';
    } else {
      exp = '$sign$abs exp';
    }
    return upTo ? '$level · up to $exp' : '$level · $exp';
  }

  /// Provisional while the Tibia day is still in progress: today's rows are
  /// recomputed hourly from the net movement so far and only become final
  /// at server save. There is no provisional flag in the API, so it is
  /// inferred from the date — the current Tibia day (Germany time minus
  /// 10h, the same DT.tibia the ETL dates rows with).
  bool get isProvisional => date == DT.tibia.today();

  /// "Today" for provisional rows, the raw date for finalized ones.
  String get displayDate => isProvisional ? 'Today' : date ?? '';
}
