import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../shared/views/widgets/other/blinking_circle.dart';
import '../../controllers/home_controller.dart';

/// "Online now" sidebar preview: up to 25 online characters plus a
/// "See all" footer, rendered through the design system's shared
/// [FeaturePreview] like every other sidebar preview. It is the one
/// preview whose body is not a tap target when it has data (rows are
/// display-only, the footer button navigates); the empty state is
/// the reload tap target.
class OverviewOnline extends StatefulWidget {
  @override
  State<OverviewOnline> createState() => _OverviewOnlineState();
}

class _OverviewOnlineState extends State<OverviewOnline> {
  final HomeController homeCtrl = Get.find<HomeController>();

  bool get _isEmpty => homeCtrl.overviewOnline.isEmpty;
  bool get _isLoading => homeCtrl.isLoadingOverview.value;

  @override
  Widget build(BuildContext context) => Obx(
        () => FeaturePreview(
          title: 'Online now',
          isLoading: _isEmpty && _isLoading,
          // Only the empty/reload state is one button node. With data,
          // no container label: rows and the See all button stay
          // individually reachable instead of being excluded behind a
          // disabled 'Online now' container (audit 2026-12-13).
          semanticLabel: _isEmpty && !_isLoading ? 'Reload online now' : null,
          analyticsLabel: _isEmpty ? 'sidebar_online_reload' : null,
          enabled: !_isLoading && _isEmpty,
          onTap: homeCtrl.getOverview,
          bodyHeight: _bodyHeight(context),
          bodyPadding: const EdgeInsets.all(12),
          rowHeight: _itemHeight(context),
          rowPadding: EdgeInsets.zero,
          rowSpacing: 6,
          separatorAfterLastRow: true,
          stateChild: !_isEmpty
              ? null
              : _isLoading
                  ? _loading()
                  : _reloadButton(context),
          rows: <FeaturePreviewRow>[
            for (final HighscoresEntry item
                in homeCtrl.overviewOnline.take(25))
              _row(context, item),
          ],
          footer: Align(
            alignment: Alignment.center,
            child: _buttonSeeAll(context),
          ),
        ),
      );

  FeaturePreviewRow _row(BuildContext context, HighscoresEntry item) =>
      FeaturePreviewRow(
        leading: _isLoading
            ? const SizedBox(width: 10)
            : const Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: BlinkingCircle(),
              ),
        leadingSpacing: 9,
        title: item.name ?? '',
        valueSpacing: 10,
        valueWidget: BetterText(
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
        ),
      );

  Widget _reloadButton(BuildContext context) => Center(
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

  double _scale(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
  double _itemHeight(BuildContext context) => 18 * _scale(context);
  double _bodyHeight(BuildContext context) =>
      24 + 25 * (_itemHeight(context) + 6) + 44;

  Widget _buttonSeeAll(BuildContext context) => ClickableContainer(
        onTap: () => Get.toNamed<dynamic>(Routes.online.name),
        semanticLabel: 'See all online characters',
        analyticsLabel: 'sidebar_online_see_all',
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        // Raised fill inside the inset preview body (the inverse of
        // the old bgDefault button on a bgPaper body), same outline
        // as the other inset buttons.
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        alignment: Alignment.center,
        decoration: context.colors.insetDecoration(
          color: context.colors.bgPaper,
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
