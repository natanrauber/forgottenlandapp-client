import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';

class NpcsController extends Controller {
  final List<NPC> _rawList = <NPC>[];
  RxList<NPC> npcs = <NPC>[].obs;

  // List-load state only: the page blanks the whole list when this is an
  // error, so a single NPC's transcript failure must never write here
  // (issue #18). Note MyHttpResponse() with no statusCode counts as an
  // error (success is only 200/201/202/204), so the healthy state has to
  // carry an explicit 200.
  MyHttpResponse response = MyHttpResponse(statusCode: 200);
  RxBool isLoadingNpc = false.obs;

  TextController searchController = TextController();

  Future<MyHttpResponse?> getAll() async {
    if (isLoading.value) return null;
    if (_rawList.isNotEmpty) {
      // The list is already loaded, so there is nothing to reload — but
      // still clear a stale error before returning, otherwise the page's
      // "Try again" action can never recover from one (issue #18).
      // filterList() mutates the RxList the page's Obx watches, which is
      // what makes it rebuild past the error state.
      if (response.error) {
        response = MyHttpResponse(statusCode: 200);
        filterList();
      }
      return response;
    }

    isLoading.value = true;
    // Clear a stale error (e.g. from a failed transcript load) so the
    // page's "Try again" action can actually recover the list.
    response = MyHttpResponse(statusCode: 200);

    try {
      final String raw = await rootBundle.loadString('assets/npcs/npc_list.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      // Build into a temp list first: a failure halfway through parsing
      // must not leave _rawList non-empty, or the early return above
      // would make every retry a no-op with a partial list.
      final List<NPC> loaded = <NPC>[
        for (final dynamic e in data)
          if (e is Map<String, dynamic>) NPC.fromJson(e),
      ];
      _rawList.addAll(loaded);

      filterList();
      response = MyHttpResponse(statusCode: 200);
    } catch (_) {
      response = MyHttpResponse(statusCode: 500);
    } finally {
      isLoading.value = false;
    }
    return response;
  }

  Future<MyHttpResponse?> getTranscripts(NPC npc) async {
    if (isLoadingNpc.value) return null;

    isLoadingNpc.value = true;
    try {
      final String name = npc.name?.replaceAll(' ', '_') ?? '';
      final String raw = await rootBundle.loadString('assets/npcs/text/Rookgaard/$name.txt');
      npc.updateFromJson(<String, dynamic>{'data': raw});
      return MyHttpResponse(statusCode: 200);
    } catch (_) {
      // A missing asset must never leave the row stuck on a spinner with
      // retries disabled: report the failure to the caller and always
      // reset the flag. The failure is returned, not stored in the
      // shared list `response` — storing it there blanked the whole
      // NPCs page (issue #18).
      return MyHttpResponse(statusCode: 500);
    } finally {
      isLoadingNpc.value = false;
    }
  }

  void filterList() {
    npcs.clear();
    for (final NPC e in _rawList) {
      if (_matchFilter(e, searchController.text)) npcs.add(e);
    }
  }

  bool _matchFilter(NPC npc, String text) {
    if (npc.name?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    return false;
  }
}
