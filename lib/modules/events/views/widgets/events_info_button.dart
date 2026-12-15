import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

/// Info (i) button explaining how the events feed works. Used in the
/// "Latest events" sidebar widget title row and in the events page
/// filter bar. Phase D: opens the DS app sheet — a solid bottom sheet
/// on narrow screens, a centered dialog on wide ones — and the hit
/// area is 44pt even though the glyph stays small.
class EventsInfoButton extends StatelessWidget {
  const EventsInfoButton({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'About events',
        child: Semantics(
          container: true,
          button: true,
          label: 'About events',
          onTap: () => _showInfo(context),
          child: ExcludeSemantics(
            child: InkWell(
              onTap: () => _showInfo(context),
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  MdiIcons.informationOutline,
                  size: size,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );

  Future<void> _showInfo(BuildContext context) => showAppSheet(
        context,
        title: 'About events',
        analyticsLabel: 'events_info',
        child: SelectableText(
          
              "Today's events update hourly. They show the net movement so "
              'far today and are provisional — marked "Today" with a clock '
              '— so they can still change or disappear until server save '
              'finalizes the day. Previous days are final.\n\n'
              'Events are the net movement of level 30+ Rookgaard '
              'characters, computed by comparing experience snapshots. '
              'A level up entry (at most one per character per day) shows '
              'how many levels and how much experience were gained that '
              'day, and a level down entry shows the levels and '
              'experience lost. For a level down to 29 the exact '
              'experience below level 30 is not known, so the '
              'experience lost is shown as "up to" that amount.\n\n'
              'Below the level down entries come the deaths, with their '
              'details but no level or experience amounts. Multiple '
              'deaths in a day still collapse into a single entry for '
              'now; they will show as separate entries once that is '
              'ready. Dying and advancing back on the same day may show '
              'as a death or as nothing at all, depending on the current '
              'experience.\n\n'
              'Death entries show the killer, assists and reason from the '
              'character page when available; that can lag behind the event '
              'itself, and older deaths may not have them.',
          style: const TextStyle(
            fontSize: AppTypography.body,
            height: 20 / 13,
          ),
        ),
      );
}
