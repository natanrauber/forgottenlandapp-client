import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';
import '../models/creature_entry.dart';

class CreatureController extends Controller {
  static const List<String> categories = <String>[
    'All',
    'Creatures',
    'Bosses',
    'Quest',
    'Inaccessible',
  ];

  final List<CreatureEntry> _rawList = <CreatureEntry>[];
  RxList<CreatureEntry> entries = <CreatureEntry>[].obs;
  MyHttpResponse response = MyHttpResponse();

  TextController searchController = TextController();
  RxString selectedCategory = 'All'.obs;

  Future<MyHttpResponse?> getAll() async {
    if (isLoading.value) return null;
    if (_rawList.isNotEmpty) return null;

    isLoading.value = true;

    final String raw = await rootBundle.loadString('assets/creatures/creature_entries.json');
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    for (final dynamic e in data) {
      if (e is Map<String, dynamic>) _rawList.add(CreatureEntry.fromJson(e));
    }

    filterList();
    isLoading.value = false;
    return response;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    filterList();
  }

  void filterList() {
    entries.clear();
    for (final CreatureEntry e in _rawList) {
      if (_matchFilter(e, searchController.text)) entries.add(e);
    }
  }

  bool _matchFilter(CreatureEntry entry, String text) {
    if (selectedCategory.value != 'All' &&
        entry.category != selectedCategory.value) {
      return false;
    }
    if (entry.name?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    if (entry.text?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    return false;
  }
}
