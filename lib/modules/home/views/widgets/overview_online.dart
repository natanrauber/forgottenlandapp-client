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

  Widget _title() => Container(
        constraints: const BoxConstraints(minHeight: 22),
        padding: const EdgeInsets.only(left: 3),
        child: SelectableText(
          'Online now',
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 22 / 13,
          ),
        ),
      );

  Widget _body() => ShimmerLoading(
        isLoading: homeCtrl.overviewOnline.isEmpty && homeCtrl.isLoadingOverview.value,
        child: ClickableContainer(
          semanticLabel: 'Online now',
          height: _bodyHeight,
          enabled: !homeCtrl.isLoadingOverview.value && homeCtrl.overviewOnline.isEmpty,
          onTap: homeCtrl.getOverview,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(12),
          color: context.colors.bgPaper,
          hoverColor: context.colors.bgHover,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
          ),
          child: Builder(
            builder: (_) {
              if (homeCtrl.overviewOnline.isEmpty && homeCtrl.isLoadingOverview.value) return _loading();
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
            itemCount: homeCtrl.overviewOnline.length > 25 ? 25 : homeCtrl.overviewOnline.length,
            itemBuilder: (_, int index) => _item(homeCtrl.overviewOnline[index]),
          ),
          Expanded(child: Container()),
          _buttonSeeAll(),
        ],
      );

  double get _scale =>
      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
  double get _itemHeight => 19 * _scale;
  double get _bodyHeight => 24 + 25 * (_itemHeight + 6) + 44;

  Widget _item(HighscoresEntry item) => Container(
        height: _itemHeight,
        margin: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: <Widget>[
            if (homeCtrl.isLoadingOverview.value) const SizedBox(width: 10) else _onlineIndicator(),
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
          style: const TextStyle(
            fontSize: AppTypography.captionSmall,
            height: 19 / 11,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );

  Widget _itemValue(HighscoresEntry item) => BetterText(
        '${item.world?.name ?? ''} <blue>${item.level?.toString() ?? ''}<blue>',
        selectable: false,
        style: TextStyle(
          fontSize: AppTypography.captionSmall,
          height: 19 / 11,
          color: context.colors.textSecondary,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _buttonSeeAll() => ClickableContainer(
        onTap: () => Get.toNamed<dynamic>(Routes.online.name),
        semanticLabel: 'See all online characters',
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        color: context.colors.bgDefault,
        hoverColor: context.colors.bgHover,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'See all',
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            color: context.colors.primary,
          ),
        ),
      );
}
