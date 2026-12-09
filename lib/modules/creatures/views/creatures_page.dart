import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../controllers/creature_controller.dart';
import '../models/creature_entry.dart';
import 'components/creature_entry_widget.dart';

class CreaturesPage extends StatefulWidget {
  @override
  State<CreaturesPage> createState() => _CreaturesPageState();
}

class _CreaturesPageState extends State<CreaturesPage>
    with SingleTickerProviderStateMixin {
  CreatureController creatureCtrl = Get.find<CreatureController>();

  Timer searchTimer = Timer(Duration.zero, () {});
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(
      length: CreatureController.categories.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'creatures',
        postFrameCallback: creatureCtrl.getAll,
        onRefresh: creatureCtrl.getAll,
        body: Column(
          children: <Widget>[
            _title(),
            _divider(),
            _searchBar(),
            const SizedBox(height: 10),
            _categoryTabs(),
            const SizedBox(height: 10),
            _body(),
          ],
        ),
      );

  Widget _title() => SelectableText(
        'Creatures',
        style: appTheme().textTheme.titleMedium,
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 20),
        child: const Divider(height: 1),
      );

  Widget _searchBar() => CustomTextField(
        loading: creatureCtrl.isLoading.isTrue,
        label: 'Search',
        controller: creatureCtrl.searchController,
        onChanged: (_) {
          if (searchTimer.isActive) searchTimer.cancel();

          searchTimer = Timer(
            const Duration(milliseconds: 250),
            () => creatureCtrl.filterList(),
          );
        },
      );

  Widget _categoryTabs() => TabBar(
        controller: tabController,
        isScrollable: true,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        onTap: (int index) => creatureCtrl
            .selectCategory(CreatureController.categories[index]),
        tabs: CreatureController.categories
            .map((String category) => Tab(text: category))
            .toList(),
      );

  Widget _body() => Obx(
        () {
          if (creatureCtrl.isLoading.value) return _loading();
          if (creatureCtrl.response.error) {
            return ErrorBuilder(
              'Could not load the list',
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
