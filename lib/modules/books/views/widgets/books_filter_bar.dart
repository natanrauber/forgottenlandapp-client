import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/views/widgets/other/list_page_widgets.dart';
import '../../controllers/books_controller.dart';

class BooksFilterBar extends StatelessWidget {
  final BooksController booksCtrl = Get.find<BooksController>();
  @override
  Widget build(BuildContext context) => Obx(() => SearchFilterBar(
        controller: booksCtrl.searchController,
        loading: booksCtrl.isLoading.value,
        onSearch: booksCtrl.filterList,
      ));
}
