import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

/// Info (i) button explaining how the events feed works. Used in the
/// "Latest events" sidebar widget title row and in the events page
/// filter bar. Opens a dialog (themed by the designsystem dialogTheme).
class EventsInfoButton extends StatelessWidget {
  const EventsInfoButton({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'About events',
        child: InkWell(
          onTap: () => _showInfo(context),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Icon(
              MdiIcons.informationOutline,
              size: size,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );

  Future<void> _showInfo(BuildContext context) => showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: const Text('About events'),
          content: const SingleChildScrollView(
            child: SelectableText(
              'Events are computed once a day by comparing daily experience '
              'snapshots taken after server save — they are not real time. '
              'New events appear in the morning, after the daily snapshot.\n\n'
              'They show the net daily movement of level 30+ Rookgaard '
              'characters: advancements, regressions, and deaths only when '
              'the day ends with less experience at the same level.\n\n'
              'For example, dying, losing a level and advancing back on the '
              'same day may show as a death or as nothing at all, depending '
              'on the final experience. Multiple deaths in a day collapse '
              'into a single entry.\n\n'
              'Death entries show the killer, assists and reason from the '
              'character page when available; older deaths may not have '
              'them.',
              style: TextStyle(
                fontSize: 13,
                height: 20 / 13,
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
      );
}
