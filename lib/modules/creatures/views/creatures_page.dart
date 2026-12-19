import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../../shared/views/widgets/other/list_page_widgets.dart';
import '../controllers/creature_controller.dart';
import '../models/creature_entry.dart';
import 'components/creature_entry_widget.dart';
import 'widgets/creatures_filter_bar.dart';

class CreaturesPage extends StatefulWidget {
  @override
  State<CreaturesPage> createState() => _CreaturesPageState();
}

class _CreaturesPageState extends State<CreaturesPage> {
  CreatureController creatureCtrl = Get.find<CreatureController>();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= AppBreakpoints.menu;
    return AppPage(
      screenName: 'creatures',
      postFrameCallback: creatureCtrl.getAll,
      onRefresh: creatureCtrl.getAll,
      padding: wide ? const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 64) : EdgeInsets.zero,
      topWidget: wide ? CreaturesFilterBar() : null,
      body: Column(
        children: <Widget>[
          if (!wide) CreaturesFilterBar(),
          if (!wide) const SizedBox(height: AppSpacing.legacy5),
          Padding(
            padding: wide ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Column(
              children: <Widget>[
                _title(),
                _divider(),
                _body(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title() => SelectableText(
        'Creatures',
        style: appTheme().textTheme.titleMedium,
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.only(top: AppSpacing.legacy10, bottom: AppSpacing.xl),
        child: const Divider(height: 1),
      );

  Widget _body() => Obx(
        () {
          if (creatureCtrl.isLoading.value) return const PageLoading();
          if (creatureCtrl.response.error) PageReloadButton(onPressed: creatureCtrl.getAll);
          return _listBuilder();
        },
      );

  Widget _listBuilder() => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: creatureCtrl.entries.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final CreatureEntry entry = creatureCtrl.entries[index];

    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
      child: CreatureEntryWidget(entry),
    );
  }
}
