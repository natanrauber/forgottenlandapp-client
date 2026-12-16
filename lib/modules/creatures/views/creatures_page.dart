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

class _CreaturesPageState extends State<CreaturesPage> {
  CreatureController creatureCtrl = Get.find<CreatureController>();

  Timer searchTimer = Timer(Duration.zero, () {});

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'creatures',
        postFrameCallback: creatureCtrl.getAll,
        onRefresh: creatureCtrl.getAll,
        body: Column(
          children: <Widget>[
            _title(),
            _divider(),
            _categoryTabs(),
            const SizedBox(height: 10),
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
          'Creatures',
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

  // Phase D: category switch is a scrollable segmented control
  // (5 categories; "Inaccessible" is too long for equal widths on
  // narrow screens). Selection state lives in the controller, as
  // it did with the TabBar.
  Widget _categoryTabs() => Obx(
        () => AppSegmentedControl<String>(
          semanticLabel: 'Creature category',
          analyticsLabel: 'creatures_category',
          isScrollable: true,
          selected: creatureCtrl.selectedCategory.value,
          onChanged: creatureCtrl.selectCategory,
          segments: CreatureController.categories
              .map(
                (String category) => AppSegment<String>(
                  value: category,
                  label: category,
                ),
              )
              .toList(),
        ),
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
            child: LoadingIndicator(),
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

    return CreatureEntryWidget(
      entry,
      index: index,
      itemCount: creatureCtrl.entries.length,
    );
  }
}
