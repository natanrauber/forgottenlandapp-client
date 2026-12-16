import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../shared/views/widgets/other/list_page_widgets.dart';
import '../../controllers/creature_controller.dart';

class CreaturesFilterBar extends StatelessWidget {
  final CreatureController creatureCtrl = Get.find<CreatureController>();
  @override
  Widget build(BuildContext context) => Obx(() => SearchFilterBar(
        controller: creatureCtrl.searchController,
        loading: creatureCtrl.isLoading.value,
        onSearch: creatureCtrl.filterList,
        header: AppSegmentedControl<String>(
          semanticLabel: 'Creature category',
          analyticsLabel: 'creatures_category',
          isScrollable: true,
          selected: creatureCtrl.selectedCategory.value,
          onChanged: creatureCtrl.selectCategory,
          segments: CreatureController.categories
              .map((String category) =>
                  AppSegment<String>(value: category, label: category))
              .toList(),
        ),
      ));
}
