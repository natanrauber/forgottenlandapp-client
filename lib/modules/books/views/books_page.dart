import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import 'widgets/books_filter_bar.dart';
import '../controllers/books_controller.dart';
import 'components/book_widget.dart';

class BooksPage extends StatefulWidget {
  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  BooksController booksCtrl = Get.find<BooksController>();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 800;
    return AppPage(
      screenName: 'books',
      postFrameCallback: booksCtrl.getAll,
      onRefresh: booksCtrl.getAll,
      padding:
          wide ? const EdgeInsets.fromLTRB(16, 16, 16, 60) : EdgeInsets.zero,
      topWidget: wide ? BooksFilterBar() : null,
      body: Column(
        children: <Widget>[
          if (!wide) BooksFilterBar(),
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

  // Library scaffold: same section-header hierarchy as home/sidebar.
  Widget _title() => Semantics(
        header: true,
        child: SelectableText(
          'Rookgaard Books',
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

  Widget _body() => Obx(
        () {
          if (booksCtrl.isLoading.value) return _loading();
          if (booksCtrl.response.error) {
            return ErrorBuilder(
              'Could not load the list',
              reloadButtonText: 'Try again',
              onTapReload: booksCtrl.getAll,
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
        itemCount: booksCtrl.books.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final Book book = booksCtrl.books[index];

    return BookWidget(
      book,
      index: index,
      itemCount: booksCtrl.books.length,
    );
  }
}
