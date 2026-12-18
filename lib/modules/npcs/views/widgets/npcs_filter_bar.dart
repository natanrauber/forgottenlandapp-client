import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/views/widgets/other/list_page_widgets.dart';
import '../../controllers/npcs_controller.dart';

class NpcsFilterBar extends StatelessWidget {
  final NpcsController npcsCtrl = Get.find<NpcsController>();
  @override
  Widget build(BuildContext context) => Obx(() => SearchFilterBar(
        controller: npcsCtrl.searchController,
        loading: npcsCtrl.isLoading.value,
        onSearch: npcsCtrl.filterList,
      ));
}
