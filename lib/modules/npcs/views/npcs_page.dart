import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../controllers/npcs_controller.dart';
import 'components/npc_widget.dart';

class NpcsPage extends StatefulWidget {
  @override
  State<NpcsPage> createState() => _NpcsPageState();
}

class _NpcsPageState extends State<NpcsPage> {
  NpcsController npcsCtrl = Get.find<NpcsController>();

  Timer searchTimer = Timer(Duration.zero, () {});

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'npcs',
        postFrameCallback: npcsCtrl.getAll,
        onRefresh: npcsCtrl.getAll,
        body: Column(
          children: <Widget>[
            _title(),
            _divider(),
            _searchBar(),
            const SizedBox(height: 10),
            _body(),
          ],
        ),
      );

  // Library scaffold: same section-header hierarchy as home/sidebar.
  Widget _title() => Semantics(
        header: true,
        child: SelectableText(
          'Rookgaard NPCs transcripts',
          style: TextStyle(
            fontSize: 15,
            height: 20 / 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 20),
        child: Divider(height: 1, color: context.colors.separator),
      );

  Widget _searchBar() => CustomTextField(
        loading: npcsCtrl.isLoading.isTrue,
        label: 'Search',
        controller: npcsCtrl.searchController,
        onChanged: (_) {
          if (searchTimer.isActive) searchTimer.cancel();

          searchTimer = Timer(
            const Duration(milliseconds: 250),
            () => npcsCtrl.filterList(),
          );
        },
      );

  Widget _body() => Obx(
        () {
          if (npcsCtrl.isLoading.value) return _loading();
          if (npcsCtrl.response.error) {
            return ErrorBuilder(
              'Could not load the list',
              reloadButtonText: 'Try again',
              onTapReload: npcsCtrl.getAll,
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
        itemCount: npcsCtrl.npcs.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final NPC npc = npcsCtrl.npcs[index];

    return NpcWidget(
      npc,
      index: index,
      itemCount: npcsCtrl.npcs.length,
    );
  }
}
