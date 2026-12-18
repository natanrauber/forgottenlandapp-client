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
    this.assists,
    this.reason,
    this.deathTime,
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
    assists = json['assists'] as String?;
    reason = json['reason'] as String?;
    deathTime = json['death_time'] as String?;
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
  String? assists;
  String? reason;
  String? deathTime;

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

  /// Level shown on the row: the player's level at the time of the
  /// event. Enriched death rows already carry the level at death, but
  /// placeholder deaths (sentinel death_time, killer not enriched yet)
  /// and pre-expansion rows carry the post-death level, so for those
  /// the level at death is previousLevel (39 -> died -> 38 shows 39;
  /// the paired level-down row shows 38).
  int? get displayLevel => type == 'death' &&
          (deathTime?.startsWith('${date}T00:00:00') ?? true) &&
          (previousLevel ?? 0) > (level ?? 0)
      ? previousLevel
      : level;

  String get levelChange => '${previousLevel ?? ''} → ${level ?? ''}';

  /// Signed level change: +1/+2 for advancements, -1/-2 for level
  /// downs, 0 for deaths.
  int get levelDelta => (level ?? 0) - (previousLevel ?? 0);

  /// Signed exp change that day, or null when either snapshot is missing.
  int? get expDelta =>
      expBefore == null || expAfter == null ? null : expAfter! - expBefore!;

  bool get _showsAmounts => type == 'advancement' || type == 'regression';

  /// "+2 levels" / "-1 level" for level up/down; deaths show no amounts.
  String get levelAmountText {
    if (!_showsAmounts || levelDelta == 0) return '';
    final String sign = levelDelta > 0 ? '+' : '-';
    final int n = levelDelta.abs();
    return '$sign$n ${n == 1 ? 'level' : 'levels'}';
  }

  /// "+1,234,567 exp" / "-70,000 exp" (thousand separators, like the
  /// bazaar's NumberFormat.decimalPattern); deaths show no amounts.
  String get expAmountText {
    final int? delta = expDelta;
    if (!_showsAmounts || delta == null || delta == 0) return '';
    final String sign = delta > 0 ? '+' : '-';
    return '$sign${NumberFormat.decimalPattern().format(delta.abs())} exp';
  }

  /// Compact amounts for the 30px widget rows: "+2 · +1.2M exp" /
  /// "-1 · -70k exp"; deaths show no amounts.
  String get compactAmountText {
    if (!_showsAmounts || levelDelta == 0) return '';
    final String level = '${levelDelta > 0 ? '+' : ''}$levelDelta';
    final int? delta = expDelta;
    if (delta == null || delta == 0) return level;
    final int abs = delta.abs();
    final String sign = delta > 0 ? '+' : '-';
    final String exp = abs >= 1000000
        ? '$sign${(abs / 1000000).toStringAsFixed(1)}M exp'
        : abs >= 1000
            ? '$sign${(abs / 1000).toStringAsFixed(0)}k exp'
            : '$sign$abs exp';
    return '$level · $exp';
  }

  /// Provisional while the Tibia day is still in progress: today's level
  /// rows are recomputed hourly from the net movement so far and only
  /// become final at server save, so they carry the in-progress clock.
  /// A detected death is never lost — the row persists even if the
  /// player recovers the level (only killer/reason enrichment may still
  /// be pending on a placeholder) — so deaths are never provisional and
  /// never show the clock, though today's still read "Today" via
  /// displayDate. There is no provisional flag in the API, so it is
  /// inferred from the date — the current Tibia day (Germany time minus
  /// 10h, the same DT.tibia the ETL dates rows with).
  bool get isProvisional => date == DT.tibia.today() && type != 'death';

  /// "Today" for today's rows, the raw date for older ones.
  String get displayDate => date == DT.tibia.today() ? 'Today' : date ?? '';
}
