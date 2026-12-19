import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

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
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        body: Column(
          children: <Widget>[
            _title(),
            _divider(),
            _description(),
            const SizedBox(height: AppSpacing.legacy10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: _body(),
            ),
          ],
        ),
      );

  Widget _title() => SelectableText(
        'Live streams',
        style: appTheme().textTheme.titleMedium,
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.legacy10, AppSpacing.xl, AppSpacing.xl),
        child: const Divider(height: 1),
      );

  Widget _description() => Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.legacy10, horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: context.colors.bgPaper,
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        child: SelectableText(
          'Live streams on Twitch containing the word "Rookgaard" in their title or tags will be shown here.',
          style: TextStyle(
            fontSize: AppTypography.body,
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

    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
      child: StreamWidget(entry),
    );
  }
}
