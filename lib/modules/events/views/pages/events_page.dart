import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../character/controllers/character_controller.dart';
import '../../../shared/views/widgets/other/app_page.dart';
import '../../controllers/events_controller.dart';
import '../widgets/event_item_card.dart';
import '../widgets/events_filter_bar.dart';
import '../../models/event_entry.dart';

class EventsPage extends StatefulWidget {
  const EventsPage();

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final CharacterController characterCtrl = Get.find<CharacterController>();
  final EventsController eventsCtrl = Get.find<EventsController>();

  Future<void> _postFrameCallback() async {
    // Always refetch on entry: today's events are provisional and update
    // hourly, so a list kept from an earlier visit would go stale.
    // loadEvents guards against overlapping loads.
    _loadEvents();
  }

  Future<void> _loadEvents({bool newPage = false}) async {
    await eventsCtrl.loadEvents(newPage: newPage);
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 800;

    return AppPage(
      screenName: 'events',
      postFrameCallback: _postFrameCallback,
      onRefresh: _loadEvents,
      onNotification: _onScrollNotification,
      padding: wide ? const EdgeInsets.fromLTRB(16, 16, 16, 60) : EdgeInsets.zero,
      topWidget: wide ? EventsFilterBar() : null,
      body: Column(
        children: <Widget>[
          //
          if (!wide) EventsFilterBar(),
          if (!wide) const SizedBox(height: 5),

          Padding(
            padding: wide ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16),
            child: _body(),
          ),
        ],
      ),
    );
  }

  bool _onScrollNotification(ScrollNotification scrollInfo) {
    double maxScroll;
    double currentScroll;

    maxScroll = scrollInfo.metrics.maxScrollExtent;
    currentScroll = scrollInfo.metrics.pixels;

    if (scrollInfo.metrics.axis == Axis.horizontal) return true;
    if (currentScroll != maxScroll) return true;
    if (eventsCtrl.isLoading.value) return true;
    if (eventsCtrl.pageCtrl.value == 20) return true;
    if (eventsCtrl.loadedAll.value) return true;

    _loadEvents(newPage: true);
    return true;
  }

  Widget _body() => Obx(
        () {
          if (eventsCtrl.list.isNotEmpty) return _listBuilder();
          if (eventsCtrl.isLoading.value) return _loading();
          return _reloadButton();
        },
      );

  Widget _listBuilder() {
    final int listLength = eventsCtrl.list.length;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: listLength + 1,
      itemBuilder: (BuildContext context, int index) => _itemBuilder(context, index, listLength),
    );
  }

  Widget _itemBuilder(BuildContext context, int index, int itemCount) {
    if (index == itemCount) {
      if (eventsCtrl.loadedAll.value) return Container();
      if (eventsCtrl.isLoading.value) return _loading();
      return _reloadButton();
    }

    final EventEntry item = eventsCtrl.list[index];

    return EventItemCard(
      item: item,
      index: index,
      characterCtrl: characterCtrl,
      eventsCtrl: eventsCtrl,
    );
  }

  Widget _loading() => Center(
        child: Container(
          height: 100,
          width: 100,
          padding: const EdgeInsets.all(37.5),
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
          ),
        ),
      );

  Widget _reloadButton() {
    if (eventsCtrl.pageCtrl.value >= 20) return Container(height: 100);
    if (eventsCtrl.loadedAll.value) return Container(height: 100);

    return GestureDetector(
      onTap: () => _loadEvents(newPage: true),
      child: Container(
        height: 100,
        width: 100,
        padding: const EdgeInsets.all(30),
        child: const Icon(
          Icons.refresh,
          size: 40,
          color: AppColors.bgPaper,
        ),
      ),
    );
  }
}
