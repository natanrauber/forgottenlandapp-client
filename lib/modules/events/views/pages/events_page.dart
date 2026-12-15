import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../character/controllers/character_controller.dart';
import '../../../shared/views/widgets/other/app_page.dart';
import '../../controllers/events_controller.dart';
import '../../models/event_entry.dart';
import '../widgets/event_item_card.dart';
import '../widgets/events_filter_bar.dart';

/// Events page in the master page idiom (AppPage + filter bar + list),
/// same structure as the master highscores page.
class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final CharacterController characterCtrl = Get.find<CharacterController>();
  final EventsController eventsCtrl = Get.find<EventsController>();

  Future<void> _postFrameCallback() async {
    // Always refetch on entry: today's events are provisional and update
    // hourly, so a list kept from an earlier visit would go stale.
    await eventsCtrl.loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 800;
    return AppPage(
      screenName: 'events',
      postFrameCallback: _postFrameCallback,
      onRefresh: () => eventsCtrl.loadEvents(),
      onNotification: _onScrollNotification,
      padding:
          wide ? const EdgeInsets.fromLTRB(16, 16, 16, 60) : EdgeInsets.zero,
      topWidget: wide ? EventsFilterBar() : null,
      body: Column(
        children: <Widget>[
          if (!wide) EventsFilterBar(),
          if (!wide) const SizedBox(height: 5),
          Padding(
            padding: wide
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 16),
            child: _body(),
          ),
        ],
      ),
    );
  }

  bool _onScrollNotification(ScrollNotification scrollInfo) {
    if (scrollInfo.metrics.axis == Axis.horizontal) return true;
    if (scrollInfo.metrics.pixels != scrollInfo.metrics.maxScrollExtent)
      return true;
    if (eventsCtrl.isLoading.value || eventsCtrl.loadedAll.value) return true;
    if (eventsCtrl.pageCtrl.value >= 20) {
      return true;
    }
    eventsCtrl.loadEvents(newPage: true);
    return true;
  }

  Widget _body() => Obx(() {
        if (eventsCtrl.list.isNotEmpty) return _listBuilder();
        if (eventsCtrl.isLoading.value) return _loading();
        return _reloadButton();
      });

  Widget _listBuilder() {
    final int count = eventsCtrl.list.length;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count + 1,
      itemBuilder: (BuildContext context, int index) {
        if (index == count) {
          if (eventsCtrl.loadedAll.value) return Container();
          if (eventsCtrl.isLoading.value) return _loading();
          return _reloadButton();
        }
        final EventEntry item = eventsCtrl.list[index];
        return EventItemCard(
          index: index,
          item: item,
          itemCount: count,
          characterCtrl: characterCtrl,
        );
      },
    );
  }

  Widget _loading() => const Center(
        child: SizedBox(
            height: 100, width: 100, child: Center(child: LoadingIndicator())),
      );

  Widget _reloadButton() {
    if (eventsCtrl.pageCtrl.value >= 20 || eventsCtrl.loadedAll.value) {
      return Container(height: 100);
    }
    return IconButton(
      tooltip: 'Reload',
      constraints: const BoxConstraints(minWidth: 100, minHeight: 100),
      onPressed: () => eventsCtrl.loadEvents(newPage: true),
      icon: const Icon(Icons.refresh, size: 40, color: AppColors.textSecondary),
    );
  }
}
