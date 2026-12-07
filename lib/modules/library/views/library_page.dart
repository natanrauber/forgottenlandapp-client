import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../controllers/library_controller.dart';
import '../models/library_entry.dart';
import 'components/library_entry_widget.dart';

class LibraryPage extends StatefulWidget {
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  LibraryController libraryCtrl = Get.find<LibraryController>();

  Timer searchTimer = Timer(Duration.zero, () {});

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'library',
        postFrameCallback: libraryCtrl.getAll,
        onRefresh: libraryCtrl.getAll,
        body: Column(
          children: <Widget>[
            _title(),
            _divider(),
            _searchBar(),
            const SizedBox(height: 10),
            _categoryChips(),
            const SizedBox(height: 10),
            _body(),
          ],
        ),
      );

  Widget _title() => SelectableText(
        'Tibia Library',
        style: appTheme().textTheme.titleMedium,
      );

  Widget _divider() => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 20),
        child: const Divider(height: 1),
      );

  Widget _searchBar() => CustomTextField(
        loading: libraryCtrl.isLoading.isTrue,
        label: 'Search',
        controller: libraryCtrl.searchController,
        onChanged: (_) {
          if (searchTimer.isActive) searchTimer.cancel();

          searchTimer = Timer(
            const Duration(milliseconds: 250),
            () => libraryCtrl.filterList(),
          );
        },
      );

  Widget _categoryChips() => Obx(
        () => Row(
          children: <Widget>[
            _chip('all', 'All'),
            const SizedBox(width: 10),
            _chip('creature', 'Creatures'),
            const SizedBox(width: 10),
            _chip('spell', 'Spells'),
          ],
        ),
      );

  Widget _chip(String value, String label) {
    final bool selected = libraryCtrl.category.value == value;
    return ClickableContainer(
      onTap: () => libraryCtrl.setCategory(value),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppColors.bgPaper,
      hoverColor: AppColors.bgHover,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.bgDefault,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: selected ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _body() => Obx(
        () {
          if (libraryCtrl.isLoading.value) return _loading();
          if (libraryCtrl.response.error) {
            return ErrorBuilder(
              'Internal server error',
              reloadButtonText: 'Try again',
              onTapReload: libraryCtrl.getAll,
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
        itemCount: libraryCtrl.entries.length,
        itemBuilder: _itemBuilder,
      );

  Widget _itemBuilder(BuildContext context, int index) {
    final LibraryEntry entry = libraryCtrl.entries[index];

    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
      child: LibraryEntryWidget(entry),
    );
  }
}
