import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

/// One official Tibia event, as served by the FL API `/calendar`
/// (ETL daily cache of the Tibia.com event calendar — no dates are
/// hardcoded in the client). [end] is the server save it ends at, so
/// the event is active on the Tibia days before it; null start/end
/// means it was already/still running at the fetched calendar edge.
class CalendarEvent {
  const CalendarEvent({
    required this.name,
    this.description = '',
    this.start,
    this.end,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        start: _date(json['start'] as String?),
        end: _date(json['end'] as String?),
      );

  final String name;
  final String description;
  final DateTime? start;
  final DateTime? end;

  static DateTime? _date(String? iso) {
    if (iso == null) return null;
    final DateTime parsed = DateTime.parse(iso);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  bool isActiveOn(DateTime day) =>
      (start == null || !day.isBefore(start!)) &&
      (end == null || day.isBefore(end!));

  /// Active now, or starting within [windowDays]: the card appears
  /// by itself as events approach and hides once they all end.
  bool isVisibleOn(DateTime day, {int windowDays = 14}) =>
      isActiveOn(day) ||
      (start != null &&
          start!.isAfter(day) &&
          start!.difference(day).inDays <= windowDays);

  String statusOn(DateTime day) {
    if (isActiveOn(day)) return 'Active';
    final int days = start!.difference(day).inDays;
    return days == 1 ? 'Tomorrow' : 'In $days days';
  }

  String get range {
    if (start == null && end == null) return '';
    if (start == null) return 'Until ${_label(end!)}';
    if (end == null) return '${_label(start!)} – …';
    if (start!.month == end!.month && start!.year == end!.year) {
      return '${_label(start!)} – ${end!.day}';
    }
    return '${_label(start!)} – ${_label(end!)}';
  }

  /// First sentence of the official description, for the detail line.
  String get detail {
    final String text = description.trim();
    final int dot = text.indexOf('. ');
    return dot < 0 ? text : text.substring(0, dot + 1);
  }

  IconData get icon {
    final String lower = name.toLowerCase();
    if (lower.contains('xp') || lower.contains('skill')) {
      return CupertinoIcons.bolt_fill;
    }
    if (lower.contains('winter') || lower.contains('snow')) {
      return CupertinoIcons.snow;
    }
    if (lower.contains('moon')) return CupertinoIcons.moon_fill;
    if (lower.contains('respawn')) return CupertinoIcons.arrow_2_circlepath;
    if (lower.contains('anniversary') || lower.contains('birthday')) {
      return CupertinoIcons.gift_fill;
    }
    return CupertinoIcons.star_fill;
  }

  Color get color {
    final String lower = name.toLowerCase();
    if (lower.contains('xp') || lower.contains('skill'))
      return AppColors.yellow;
    if (lower.contains('winter') || lower.contains('snow')) {
      return AppColors.blue;
    }
    if (lower.contains('moon')) return AppColors.lightBlue;
    return AppColors.orange;
  }

  static String _label(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}';

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
}
