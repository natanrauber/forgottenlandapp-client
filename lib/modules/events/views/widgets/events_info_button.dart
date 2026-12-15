import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

/// Info (i) button explaining the events feed, master dialog style
/// (primary-yellow dialog from appTheme, like other master dialogs).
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
              child: SizedBox(
                width: 28,
                height: 22,
                child: Icon(Icons.info_outline,
                    size: size, color: AppColors.textSecondary),
              ),
            ),
          ),
        ),
      );

  Future<void> _showInfo(BuildContext context) {
    DsAnalytics.componentTap('icon_button', 'events_info');
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('About events',
            style: TextStyle(color: AppColors.bgDefault)),
        content: const SingleChildScrollView(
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
            'experience lost.\n\n'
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
            style: TextStyle(
                fontSize: 13, height: 20 / 13, color: AppColors.bgDefault),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close',
                style: TextStyle(color: AppColors.bgDefault)),
          ),
        ],
      ),
    );
  }
}
