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
/// (level up, level down and deaths), rendered through the design
/// system's shared [FeaturePreview] — the same component as exp
/// gained / online time / rook master / top level / online now — so
/// shell, hover, clipping and row layout cannot drift apart — fill
/// and hover come only from the shared previewFill/previewHoverFill
/// tokens, so this preview cannot render darker than the others. Like
/// the other previews, the whole body is one tap target opening the
/// full feed; rows do not open the character. Today's provisional
/// rows carry a clock icon.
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
    return Obx(
      () => FeaturePreview(
        title: 'Latest events',
        headerSelectable: false,
        onHeaderTap: _openEvents,
        headerTrailing: const EventsInfoButton(size: 15),
        isLoading: homeCtrl.isLoadingLatestEvents.value &&
            homeCtrl.latestEvents.isEmpty,
        // Same pattern as the overview widgets: one tap target for
        // the whole body; with no data yet, tapping retries the load.
        onTap: _onBodyTap,
        semanticLabel: _semanticLabel,
        analyticsLabel: 'sidebar_latest_events',
        bodyHeight: _bodyHeight(context),
        rowHeight: _rowHeight(context),
        alignment: homeCtrl.latestEvents.isEmpty
            ? Alignment.center
            : Alignment.topLeft,
        stateChild: homeCtrl.latestEvents.isEmpty ? _empty() : null,
        rows: <FeaturePreviewRow>[
          for (final EventEntry item in homeCtrl.latestEvents.take(5))
            _row(context, item),
        ],
      ),
    );
  }

  Widget _empty() => EmptyState(
        leading: Image.asset('assets/creatures/skeleton.gif'),
      );

  double _rowHeight(BuildContext context) =>
      30 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
  double _bodyHeight(BuildContext context) => _rowHeight(context) * 5;

  FeaturePreviewRow _row(BuildContext context, EventEntry item) =>
      FeaturePreviewRow(
        // 13px slot, matching the single-digit rank column
        // ('1.') of the other overview widgets, so character
        // names start at the same x as exp gain / online time.
        leading: SizedBox(
          width: 13,
          child: Icon(
            EventStyle.iconFor(item.type),
            size: 13,
            color: EventStyle.colorFor(item.type, context.colors),
          ),
        ),
        title: item.character ?? '',
        secondary:
            MediaQuery.of(context).size.width >= 1280 ? item.world ?? '' : null,
        valueLeading: item.isProvisional
            ? Icon(
                MdiIcons.clockOutline,
                size: 11,
                color: context.colors.link,
              )
            : null,
        valueText: _valueText(item),
        valueColor: EventStyle.colorFor(item.type, context.colors),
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
