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
  MyHttpResponse response = MyHttpResponse();
  RxBool isLoadingNpc = false.obs;

  TextController searchController = TextController();

  Future<MyHttpResponse?> getAll() async {
    if (isLoading.value) return null;
    if (_rawList.isNotEmpty) return null;

    isLoading.value = true;
    // Clear a stale error (e.g. from a failed transcript load) so the
    // page's "Try again" action can actually recover the list.
    response = MyHttpResponse();

    try {
      final String raw = await rootBundle.loadString('assets/npcs/npc_list.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      for (final dynamic e in data) {
        if (e is Map<String, dynamic>) _rawList.add(NPC.fromJson(e));
      }

      filterList();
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
    } catch (_) {
      // A missing asset must never leave the row stuck on a spinner with
      // retries disabled: report the failure and always reset the flag.
      response = MyHttpResponse(statusCode: 500);
    } finally {
      isLoadingNpc.value = false;
    }
    return response;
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
