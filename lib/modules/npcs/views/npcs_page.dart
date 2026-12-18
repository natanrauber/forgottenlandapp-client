import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../../shared/views/widgets/other/list_page_widgets.dart';
import '../controllers/npcs_controller.dart';
import 'components/npc_widget.dart';
import 'widgets/npcs_filter_bar.dart';

class NpcsPage extends StatefulWidget {
  @override
  State<NpcsPage> createState() => _NpcsPageState();
}

class _NpcsPageState extends State<NpcsPage> {
  NpcsController npcsCtrl = Get.find<NpcsController>();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 800;
    return AppPage(
      screenName: 'npcs',
      postFrameCallback: npcsCtrl.getAll,
      onRefresh: npcsCtrl.getAll,
      padding: wide ? const EdgeInsets.fromLTRB(8, 8, 8, 64) : EdgeInsets.zero,
      topWidget: wide ? NpcsFilterBar() : null,
      body: Column(
        children: <Widget>[
          if (!wide) NpcsFilterBar(),
          if (!wide) const SizedBox(height: 5),
          Padding(
            padding: wide ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 8),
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
        'Rookgaard NPCs transcripts',
        style: appTheme().textTheme.titleMedium,
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 20),
        child: const Divider(height: 1),
      );

  Widget _body() => Obx(
        () {
          if (npcsCtrl.isLoading.value) return const PageLoading();
          if (npcsCtrl.response.error) PageReloadButton(onPressed: npcsCtrl.getAll);
          return _listBuilder();
        },
      );

  Widget _listBuilder() => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: npcsCtrl.npcs.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final NPC npc = npcsCtrl.npcs[index];

    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
      child: NpcWidget(npc),
    );
  }
}
