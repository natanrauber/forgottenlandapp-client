import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../shared/views/widgets/other/blinking_circle.dart';
import '../../controllers/home_controller.dart';

class OverviewOnline extends StatefulWidget {
  @override
  State<OverviewOnline> createState() => _OverviewOnlineState();
}

class _OverviewOnlineState extends State<OverviewOnline> {
  final HomeController homeCtrl = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) => Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _title(),
            const SizedBox(height: 3),
            _body(),
          ],
        ),
      );

  Widget _title() => const SectionHeader(
        title: 'Online now',
        selectable: true,
      );

  Widget _body() => ShimmerLoading(
        isLoading:
            homeCtrl.overviewOnline.isEmpty && homeCtrl.isLoadingOverview.value,
        child: ClickableContainer(
          // Only the empty/reload state is one button node. With data,
          // no container label: rows and the See all button stay
          // individually reachable instead of being excluded behind a
          // disabled 'Online now' container (audit 2026-12-13).
          semanticLabel: homeCtrl.overviewOnline.isEmpty &&
                  !homeCtrl.isLoadingOverview.value
              ? 'Reload online now'
              : null,
          analyticsLabel:
              homeCtrl.overviewOnline.isEmpty ? 'sidebar_online_reload' : null,
          height: _bodyHeight,
          enabled: !homeCtrl.isLoadingOverview.value &&
              homeCtrl.overviewOnline.isEmpty,
          onTap: homeCtrl.getOverview,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(12),
          color: context.colors.bgPaper,
          hoverColor: context.colors.bgHover,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.iosCard),
            border: Border.all(color: context.colors.separator),
          ),
          child: Builder(
            builder: (_) {
              if (homeCtrl.overviewOnline.isEmpty &&
                  homeCtrl.isLoadingOverview.value) return _loading();
              if (homeCtrl.overviewOnline.isEmpty) return _reloadButton();
              if (homeCtrl.overviewOnline.isNotEmpty) return _listBuilder();
              return Container();
            },
          ),
        ),
      );

  Widget _reloadButton() => Center(
        child: Container(
          height: 125,
          width: 125,
          padding: const EdgeInsets.all(42.5),
          child: Icon(
            Icons.refresh,
            size: 40,
            color: context.colors.textSecondary,
          ),
        ),
      );

  Widget _loading() => Center(
        child: Container(
          height: 125,
          width: 125,
          padding: const EdgeInsets.all(50),
          child: Center(
            child: LoadingIndicator(),
          ),
        ),
      );

  Widget _listBuilder() => Column(
        children: <Widget>[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: homeCtrl.overviewOnline.length > 25
                ? 25
                : homeCtrl.overviewOnline.length,
            itemBuilder: (_, int index) =>
                _item(homeCtrl.overviewOnline[index]),
          ),
          Expanded(child: Container()),
          _buttonSeeAll(),
        ],
      );

  double get _scale =>
      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
  double get _itemHeight => 18 * _scale;
  double get _bodyHeight => 24 + 25 * (_itemHeight + 6) + 44;

  Widget _item(HighscoresEntry item) => Container(
        height: _itemHeight,
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.colors.separator),
          ),
        ),
        child: Row(
          children: <Widget>[
            if (homeCtrl.isLoadingOverview.value)
              const SizedBox(width: 10)
            else
              _onlineIndicator(),
            const SizedBox(width: 9),
            _itemName(item),
            const SizedBox(width: 10),
            _itemValue(item),
          ],
        ),
      );

  Widget _onlineIndicator() => const Padding(
        padding: EdgeInsets.only(bottom: 1),
        child: BlinkingCircle(),
      );

  Widget _itemName(HighscoresEntry item) => Expanded(
        child: Text(
          item.name ?? '',
          maxLines: 1,
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );

  Widget _itemValue(HighscoresEntry item) => BetterText(
        '${item.world?.name ?? ''} <blue>${item.level?.toString() ?? ''}<blue>',
        selectable: false,
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          fontWeight: FontWeight.w600,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          color: context.colors.textSecondary,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _buttonSeeAll() => ClickableContainer(
        onTap: () => Get.toNamed<dynamic>(Routes.online.name),
        semanticLabel: 'See all online characters',
        analyticsLabel: 'sidebar_online_see_all',
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        color: context.colors.bgDefault,
        hoverColor: context.colors.bgHover,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
        ),
        child: Text(
          'See all',
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            color: context.colors.primary,
          ),
        ),
      );
}
