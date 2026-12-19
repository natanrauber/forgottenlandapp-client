import 'package:flutter/cupertino.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../../shared/views/widgets/other/list_page_widgets.dart';
import '../controllers/bazaar_controller.dart';
import 'components/auction_widget.dart';
import 'components/bazaar_filter_widget.dart';

class BazaarPage extends StatefulWidget {
  @override
  State<BazaarPage> createState() => _BazaarPageState();
}

class _BazaarPageState extends State<BazaarPage> {
  final BazaarController bazaarCtrl = Get.find<BazaarController>();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= AppBreakpoints.menu;

    return AppPage(
      screenName: 'bazaar',
      postFrameCallback: bazaarCtrl.getAuctions,
      onRefresh: bazaarCtrl.getAuctions,
      padding: wide ? const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 64) : EdgeInsets.zero,
      topWidget: wide ? BazaarFilters() : null,
      body: Column(
        children: <Widget>[
          //
          if (!wide) BazaarFilters(),
          if (!wide) const SizedBox(height: AppSpacing.compact),

          Padding(
            padding: wide ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: _body(),
          ),
        ],
      ),
    );
  }

  Widget _body() => Obx(
        () {
          if (bazaarCtrl.isLoading.value) return const PageLoading();
          if (bazaarCtrl.filteredList.isNotEmpty) return _listBuilder();
          if (!bazaarCtrl.isLoading.value) return _reloadButton();
          return Container();
        },
      );

  Widget _listBuilder() => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: bazaarCtrl.filteredList.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final Auction entry = bazaarCtrl.filteredList[index];

    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
      child: AuctionWidget(entry),
    );
  }

  Widget _reloadButton() => GestureDetector(
        onTap: bazaarCtrl.getAuctions,
        child: Container(
          height: 110,
          width: 110,
          padding: const EdgeInsets.all(30),
          child: Icon(
            CupertinoIcons.refresh,
            size: AppIconSize.empty,
            color: context.colors.bgPaper,
          ),
        ),
      );
}
