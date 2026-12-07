import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';
import '../models/library_entry.dart';

class LibraryController extends Controller {
  final List<LibraryEntry> _rawList = <LibraryEntry>[];
  RxList<LibraryEntry> entries = <LibraryEntry>[].obs;
  MyHttpResponse response = MyHttpResponse();
  RxString category = 'all'.obs;

  TextController searchController = TextController();

  Future<MyHttpResponse?> getAll() async {
    if (isLoading.value) return null;
    if (_rawList.isNotEmpty) return null;

    isLoading.value = true;

    final String raw = await rootBundle.loadString('assets/library/library_entries.json');
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    for (final dynamic e in data) {
      if (e is Map<String, dynamic>) _rawList.add(LibraryEntry.fromJson(e));
    }

    filterList();
    isLoading.value = false;
    return response;
  }

  void filterList() {
    entries.clear();
    for (final LibraryEntry e in _rawList) {
      if (_matchCategory(e) && _matchFilter(e, searchController.text)) entries.add(e);
    }
  }

  bool _matchCategory(LibraryEntry entry) {
    if (category.value == 'all') return true;
    return entry.category == category.value;
  }

  bool _matchFilter(LibraryEntry entry, String text) {
    if (entry.name?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    if (entry.text?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    return false;
  }

  void setCategory(String value) {
    category.value = value;
    filterList();
  }
}
