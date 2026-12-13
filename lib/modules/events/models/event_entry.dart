import 'package:forgottenlandapp_utils/utils.dart';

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

  /// Signed level change: +1/+2 for advancements, -1 for regressions, 0 for
  /// deaths (same level, exp lost instead).
  int get levelDelta => (level ?? 0) - (previousLevel ?? 0);

  /// Provisional while the Tibia day is still in progress: today's rows are
  /// recomputed hourly from the net movement so far and only become final
  /// at server save. There is no provisional flag in the API, so it is
  /// inferred from the date — the current Tibia day (Germany time minus
  /// 10h, the same DT.tibia the ETL dates rows with).
  bool get isProvisional => date == DT.tibia.today();

  /// "Today" for provisional rows, the raw date for finalized ones.
  String get displayDate => isProvisional ? 'Today' : date ?? '';
}
