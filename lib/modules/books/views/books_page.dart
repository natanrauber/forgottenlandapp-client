import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../../shared/views/widgets/other/list_page_widgets.dart';
import '../controllers/books_controller.dart';
import 'components/book_widget.dart';
import 'widgets/books_filter_bar.dart';

class BooksPage extends StatefulWidget {
  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  BooksController booksCtrl = Get.find<BooksController>();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= AppBreakpoints.menu;
    return AppPage(
      screenName: 'books',
      postFrameCallback: booksCtrl.getAll,
      onRefresh: booksCtrl.getAll,
      padding: wide ? const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 64) : EdgeInsets.zero,
      topWidget: wide ? BooksFilterBar() : null,
      body: Column(
        children: <Widget>[
          if (!wide) BooksFilterBar(),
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
        'Rookgaard Books',
        style: appTheme().textTheme.titleMedium,
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.only(top: AppSpacing.legacy10, bottom: AppSpacing.xl),
        child: const Divider(height: 1),
      );

  Widget _body() => Obx(
        () {
          if (booksCtrl.isLoading.value) return const PageLoading();
          if (booksCtrl.response.error) PageReloadButton(onPressed: booksCtrl.getAll);
          return _listBuilder();
        },
      );

  Widget _listBuilder() => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: booksCtrl.books.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final Book book = booksCtrl.books[index];

    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
      child: BookWidget(book),
    );
  }
}
