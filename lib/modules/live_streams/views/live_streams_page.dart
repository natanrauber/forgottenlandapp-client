import 'package:flutter/material.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import 'package:forgottenlandapp_designsystem/designsystem.dart';

import '../../shared/views/widgets/other/app_page.dart';

import '../controllers/live_streams_controller.dart';
import 'components/stream_widget.dart';

class LiveStreamsPage extends StatefulWidget {
  @override
  State<LiveStreamsPage> createState() => _LiveStreamsPageState();
}

class _LiveStreamsPageState extends State<LiveStreamsPage> {
  LiveStreamsController liveStreamsCtrl = Get.find<LiveStreamsController>();

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'live_streams',
        postFrameCallback: liveStreamsCtrl.getStreams,
        onRefresh: liveStreamsCtrl.getStreams,
        padding: const EdgeInsets.symmetric(vertical: 20),
        body: Column(
          children: <Widget>[
            _title(),
            _divider(),
            _description(),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _body(),
            ),
          ],
        ),
      );

  // Library scaffold: same section-header hierarchy as home/sidebar.
  Widget _title() => Semantics(
        header: true,
        child: SelectableText(
          'Live streams',
          style: TextStyle(
            fontSize: 15,
            height: 20 / 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Divider(height: 1, color: context.colors.separator),
      );

  Widget _description() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        decoration: BoxDecoration(
          color: context.colors.bgPaper,
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
          border: Border.all(color: context.colors.separator),
        ),
        child: SelectableText(
          'Live streams on Twitch containing the word "Rookgaard" in their title or tags will be shown here.',
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            color: context.colors.textSecondary,
          ),
        ),
      );

  Widget _body() => Obx(
        () {
          if (liveStreamsCtrl.isLoading.value) return _loading();
          if (liveStreamsCtrl.response.error) {
            return ErrorBuilder(
              'Internal server error',
              reloadButtonText: 'Try again',
              onTapReload: liveStreamsCtrl.getStreams,
            );
          }
          if (liveStreamsCtrl.streams.isEmpty) {
            return ErrorBuilder(
              'No live streams found',
              onTapReload: liveStreamsCtrl.getStreams,
            );
          }
          return _listBuilder();
        },
      );

  Widget _loading() => Center(
        child: Container(
          height: 100,
          width: 100,
          padding: const EdgeInsets.all(37.5),
          child: Center(
            child: LoadingIndicator(),
          ),
        ),
      );

  Widget _listBuilder() => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: liveStreamsCtrl.streams.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final LiveStream entry = liveStreamsCtrl.streams[index];

    return StreamWidget(
      entry,
      index: index,
      itemCount: liveStreamsCtrl.streams.length,
    );
  }
}
