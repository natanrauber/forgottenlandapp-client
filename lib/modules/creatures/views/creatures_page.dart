import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import 'widgets/creatures_filter_bar.dart';
import '../controllers/creature_controller.dart';
import '../models/creature_entry.dart';
import 'components/creature_entry_widget.dart';

class CreaturesPage extends StatefulWidget {
  @override
  State<CreaturesPage> createState() => _CreaturesPageState();
}

class _CreaturesPageState extends State<CreaturesPage> {
  CreatureController creatureCtrl = Get.find<CreatureController>();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 800;
    return AppPage(
      screenName: 'creatures',
      postFrameCallback: creatureCtrl.getAll,
      onRefresh: creatureCtrl.getAll,
      padding:
          wide ? const EdgeInsets.fromLTRB(16, 16, 16, 60) : EdgeInsets.zero,
      topWidget: wide ? CreaturesFilterBar() : null,
      body: Column(
        children: <Widget>[
          if (!wide) CreaturesFilterBar(),
          if (!wide) const SizedBox(height: 5),
          Padding(
            padding: wide
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 16),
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
        margin: const EdgeInsets.only(top: 10, bottom: 20),
        child: const Divider(height: 1),
      );

  Widget _body() => Obx(
        () {
          if (creatureCtrl.isLoading.value) return _loading();
          if (creatureCtrl.response.error) {
            return ErrorBuilder(
              'Internal server error',
              reloadButtonText: 'Try again',
              onTapReload: creatureCtrl.getAll,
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
            child: CircularProgressIndicator(
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
          ),
        ),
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
