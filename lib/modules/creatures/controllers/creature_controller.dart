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
    'Normal',
    'Bosses',
    'Quest',
    'Inaccessible',
  ];

  final List<CreatureEntry> _rawList = <CreatureEntry>[];
  RxList<CreatureEntry> entries = <CreatureEntry>[].obs;
  // MyHttpResponse.error is true unless statusCode is 2xx, so the
  // idle/success state must carry 200 or the page always shows error.
  MyHttpResponse response = MyHttpResponse(statusCode: 200);

  TextController searchController = TextController();
  RxString selectedCategory = 'All'.obs;

  Future<MyHttpResponse?> getAll() async {
    if (isLoading.value) return null;
    if (_rawList.isNotEmpty) return null;

    isLoading.value = true;
    // Clear a stale error (e.g. from a failed asset load) so the
    // page's "Try again" action can actually recover the list.
    response = MyHttpResponse(statusCode: 200);

    try {
      final String raw =
          await rootBundle.loadString('assets/creatures/creature_entries.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      for (final dynamic e in data) {
        if (e is Map<String, dynamic>) _rawList.add(CreatureEntry.fromJson(e));
      }

      filterList();
      response = MyHttpResponse(statusCode: 200);
    } catch (_) {
      // A missing or malformed asset must never leave the page stuck on
      // a spinner: report the failure and always reset the flag.
      response = MyHttpResponse(statusCode: 500);
    } finally {
      isLoading.value = false;
    }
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
