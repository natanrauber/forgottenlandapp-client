import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/instance_manager.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../controllers/home_controller.dart';

class NewsWidget extends StatefulWidget {
  @override
  State<NewsWidget> createState() => _NewsWidgetState();
}

class _NewsWidgetState extends State<NewsWidget> {
  final HomeController homeCtrl = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _title(),
          const SizedBox(height: 3),
          _body(),
        ],
      );

  Widget _title() => const SectionHeader(
        title: 'Latest news',
        selectable: true,
      );

  Widget _body() => Obx(
        () => ShimmerLoading(
          isLoading: homeCtrl.news.isEmpty && homeCtrl.isLoading.value,
          child: ClickableContainer(
            enabled: homeCtrl.news.isEmpty,
            semanticLabel: homeCtrl.news.isEmpty ? 'Reload news' : null,
            analyticsLabel: homeCtrl.news.isEmpty ? 'home_news_reload' : null,
            onTap: homeCtrl.getNews,
            color: context.colors.bgDefault,
            hoverColor: context.colors.bgHover,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.iosCard),
            ),
            child: Builder(
              builder: (_) {
                if (homeCtrl.news.isEmpty && homeCtrl.isLoading.value)
                  return _loading();
                if (homeCtrl.news.isEmpty) return _reloadButton();
                if (homeCtrl.news.isNotEmpty) return _listBuilder();
                return Container();
              },
            ),
          ),
        ),
      );

  Widget _reloadButton() => Center(
        child: Container(
          height: 100,
          width: 100,
          padding: const EdgeInsets.all(30),
          child: Icon(
            Icons.refresh,
            size: 40,
            color: context.colors.textSecondary,
          ),
        ),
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

  Widget _listBuilder() {
    final bool wideBody = MediaQuery.of(context).size.width >= 600;
    final List<News> items =
        wideBody ? homeCtrl.news.toList() : homeCtrl.news.take(2).toList();

    return Flex(
      direction: wideBody ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 10, width: 10),
          _item(items[i]),
        ],
      ],
    );
  }

  Widget _item(News item) {
    if (MediaQuery.of(context).size.width >= 600) return _itemBody(item);
    return Expanded(child: _itemBody(item));
  }

  Widget _itemBody(News item) => ClickableContainer(
        onTap: () => _openSelectedNews(item),
        semanticLabel:
            '${item.news ?? ''}, ${item.date ?? ''}, ${item.category?.capitalizeString() ?? ''}',
        analyticsLabel: 'home_news_card',
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.all(12),
        alignment: Alignment.centerLeft,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
          // Every card outlined + lifted; today's news keeps the
          // primary highlight instead of the surface outline.
          border: Border.all(
            color: item.date == DT.tibia.today()
                ? context.colors.primary
                : context.colors.surfaceBorder,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
          boxShadow: context.colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            //
            Text(
              item.news ?? '',
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                height: 20 / 15,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            Text(
              '${item.date ?? ''} - ${item.category?.capitalizeString() ?? ''}',
              style: TextStyle(
                fontSize: AppTypography.body,
                height: 18 / 13,
                color: context.colors.textSecondary,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  Future<void> _openSelectedNews(News item) async {
    final String? url = item.url;
    if (url == null) return;
    await launchUrlString(url);
  }
}
