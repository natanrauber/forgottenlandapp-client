import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../../../../core/routes.dart';
import '../../../events/models/event_entry.dart';
import '../../../events/views/widgets/events_info_button.dart';
import '../../../settings/controllers/settings_controller.dart';
import '../../controllers/home_controller.dart';

/// "Latest events" sidebar widget: the 5 most recent character events
/// (level up, level down and deaths), sized exactly like the other
/// overview sidebar widgets (22 title + 150 body, 5 rows of 30).
/// Like the exp gain / online time widgets, the whole preview is one
/// tap target opening the full feed; rows do not open the character.
/// Today's provisional rows carry a clock icon.
class LatestEvents extends StatefulWidget {
  @override
  State<LatestEvents> createState() => _LatestEventsState();
}

class _LatestEventsState extends State<LatestEvents> {
  final HomeController homeCtrl = Get.find<HomeController>();
  final SettingsController settingsCtrl = Get.find<SettingsController>();

  /// Hidden entirely when the Events feature flag is off. A missing
  /// Events row counts as enabled until it is inserted.
  bool get _eventsEnabled =>
      settingsCtrl.isFeatureEnabled('Events', enabledWhenMissing: true);

  @override
  void initState() {
    super.initState();
    // The sidebar also shows on pages other than home, where nothing else
    // triggers the load.
    if (homeCtrl.latestEvents.isEmpty) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => homeCtrl.getLatestEvents());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_eventsEnabled) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _header(),
        const SizedBox(height: 3),
        _body(),
      ],
    );
  }

  Widget _header() => SectionHeader(
        title: 'Latest events',
        onTap: _openEvents,
        trailing: const EventsInfoButton(size: 15),
      );

  Widget _body() => Obx(
        () => ShimmerLoading(
          isLoading: homeCtrl.isLoadingLatestEvents.value &&
              homeCtrl.latestEvents.isEmpty,
          child: ClickableContainer(
            // Same pattern as the overview widgets: one tap target for
            // the whole body; with no data yet, tapping retries the load.
            onTap: _onBodyTap,
            semanticLabel: _semanticLabel,
            analyticsLabel: 'sidebar_latest_events',
            height: _bodyHeight,
            alignment: homeCtrl.latestEvents.isEmpty
                ? Alignment.center
                : Alignment.topLeft,
            // Inset fill + outline, same as overview widgets.
            color: context.colors.bgDefault,
            hoverColor: context.colors.bgHover,
            decoration:
                context.colors.cardDecoration(color: context.colors.bgDefault),
            child: Builder(
              builder: (_) {
                if (homeCtrl.latestEvents.isEmpty) return _empty();
                return Column(
                  children: <Widget>[
                    for (int i = 0;
                        i < homeCtrl.latestEvents.length && i < 5;
                        i++)
                      _row(i, homeCtrl.latestEvents[i]),
                  ],
                );
              },
            ),
          ),
        ),
      );

  Widget _empty() => EmptyState(
        leading: Image.asset('assets/creatures/skeleton.gif'),
      );

  double get _rowHeight =>
      30 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
  double get _bodyHeight => _rowHeight * 5;

  Widget _row(int index, EventEntry item) => Container(
        height: _rowHeight,
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
        decoration: BoxDecoration(
          color: context.colors.bgDefault,
          border: index < 4 && index < homeCtrl.latestEvents.length - 1
              ? Border(
                  bottom: BorderSide(color: context.colors.separator),
                )
              : null,
        ),
        child: Row(
          children: <Widget>[
            // 13px slot, matching the single-digit rank column
            // ('1.') of the other overview widgets, so character
            // names start at the same x as exp gain / online time.
            SizedBox(
              width: 13,
              child: Icon(
                EventStyle.iconFor(item.type),
                size: 13,
                color: EventStyle.colorFor(item.type, context.colors),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                item.character ?? '',
                maxLines: 1,
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textPrimary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 2),
            if (MediaQuery.of(context).size.width >= 1280)
              Text(
                item.world ?? '',
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  color: context.colors.textSecondary,
                ),
              ),
            if (MediaQuery.of(context).size.width >= 1280)
              const SizedBox(width: 10),
            if (item.isProvisional) ...<Widget>[
              Icon(
                MdiIcons.clockOutline,
                size: 11,
                color: context.colors.link,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              _valueText(item),
              style: TextStyle(
                fontSize: AppTypography.body,
                height: 18 / 13,
                fontWeight: FontWeight.w600,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                color: EventStyle.colorFor(item.type, context.colors),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  String get _semanticLabel {
    if (homeCtrl.latestEvents.isEmpty) {
      return homeCtrl.isLoadingLatestEvents.value
          ? 'Latest events, loading'
          : 'Latest events, reload';
    }
    final String rows = homeCtrl.latestEvents
        .take(5)
        .map((EventEntry e) => '${e.character ?? ''}, ${_valueText(e)}'
            '${e.isProvisional ? ', in progress' : ''}')
        .join('; ');
    return 'Latest events: $rows';
  }

  String _valueText(EventEntry item) {
    // Single 30px row, so the card's three-row layout compresses to
    // name | value: compact level/exp amounts for level up/down;
    // deaths show the level and label, no exp amount.
    if (item.type == 'death') return 'Lv ${item.level ?? ''} · Death';
    return item.compactAmountText;
  }

  void _onBodyTap() {
    if (homeCtrl.latestEvents.isEmpty) {
      homeCtrl.getLatestEvents();
      return;
    }
    _openEvents();
  }

  void _openEvents() {
    // The sidebar also shows on the events page itself; there, tapping
    // the preview just refreshes the widget instead of stacking /events.
    if (Get.currentRoute == Routes.events.name) {
      homeCtrl.getLatestEvents();
      return;
    }
    Get.toNamed<dynamic>(Routes.events.name);
  }
}
