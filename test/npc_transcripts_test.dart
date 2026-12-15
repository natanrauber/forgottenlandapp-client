// Regression tests for the NPC transcripts loaded from local assets.
// Guards against the pubspec asset-registration bug where the transcript
// txt files (nested two levels under assets/npcs/) were silently left out
// of the asset bundle, and against getTranscripts hanging on load failure.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_models/models.dart';

import 'package:forgottenland/modules/npcs/controllers/npcs_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('npc_list.json loads and names derive from paths', () async {
    final String raw = await rootBundle.loadString('assets/npcs/npc_list.json');
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    expect(data.length, 22);
    final List<NPC> npcs = <NPC>[
      for (final dynamic e in data) if (e is Map<String, dynamic>) NPC.fromJson(e),
    ];
    for (final NPC npc in npcs) {
      expect(npc.name, isNotNull, reason: 'NPC with null name in $data');
      expect(npc.name, isNotEmpty);
    }
    // ignore: avoid_print
    print('NPC names: ${npcs.map((NPC n) => n.name).join(', ')}');
  });

  test('every transcript txt loads via rootBundle', () async {
    final String raw = await rootBundle.loadString('assets/npcs/npc_list.json');
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    for (final dynamic e in data) {
      final NPC npc = NPC.fromJson(e as Map<String, dynamic>);
      final String fileName = '${npc.name?.replaceAll(' ', '_')}.txt';
      final String txt =
          await rootBundle.loadString('assets/npcs/text/Rookgaard/$fileName');
      // ignore: avoid_print
      print('${npc.name} -> $fileName (${txt.length} chars)');
    }
  });

  test('NpcsController.getTranscripts populates transcripts and resets flag', () async {
    final NpcsController ctrl = NpcsController();
    await ctrl.getAll();
    expect(ctrl.npcs.length, 22);
    final NPC npc = ctrl.npcs.firstWhere((NPC n) => n.name == 'Al Dee');
    await ctrl.getTranscripts(npc);
    expect(ctrl.isLoadingNpc.value, isFalse);
    expect(npc.transcripts, isNotNull);
    expect(npc.transcripts, isNotEmpty);
    // Second call: already-loaded path must not hang.
    await ctrl.getTranscripts(npc);
    expect(ctrl.isLoadingNpc.value, isFalse);
  });

  test('getTranscripts never hangs on a missing transcript file', () async {
    final NpcsController ctrl = NpcsController();
    final NPC npc = NPC.fromJson(<String, dynamic>{
      'path': 'data/npcs/text/Rookgaard/Nonexistent.txt',
    });
    // Must not throw: the row's spinner has to clear and retries must stay
    // possible even when the asset cannot be loaded.
    final MyHttpResponse? result = await ctrl.getTranscripts(npc);
    expect(ctrl.isLoadingNpc.value, isFalse);
    expect(npc.transcripts, isNull);
    expect(result, isNotNull);
    expect(result!.error, isTrue);
    // Issue #18: the failure is reported to the caller only. It must not
    // land in the shared list response, which the page treats as "the
    // whole list failed to load" and blanks the page for.
    expect(ctrl.response.error, isFalse);
    // A retry after the failure must run again instead of returning early.
    await ctrl.getTranscripts(npc);
    expect(ctrl.isLoadingNpc.value, isFalse);
  });

  test('failed transcript load keeps the loaded list and Try again works',
      () async {
    final NpcsController ctrl = NpcsController();
    final MyHttpResponse? listResult = await ctrl.getAll();
    expect(listResult, isNotNull);
    expect(listResult!.error, isFalse);
    expect(ctrl.npcs.length, 22);

    final NPC missing = NPC.fromJson(<String, dynamic>{
      'path': 'data/npcs/text/Rookgaard/Nonexistent.txt',
    });
    final MyHttpResponse? result = await ctrl.getTranscripts(missing);
    expect(result, isNotNull);
    expect(result!.error, isTrue);
    // The list page state is untouched by the transcript failure.
    expect(ctrl.response.error, isFalse);
    expect(ctrl.npcs.length, 22);

    // Even with a stale list error, "Try again" (getAll with the list
    // already loaded) must clear it instead of returning early forever.
    ctrl.response = MyHttpResponse(statusCode: 500);
    final MyHttpResponse? retry = await ctrl.getAll();
    expect(retry, isNotNull);
    expect(retry!.error, isFalse);
    expect(ctrl.response.error, isFalse);
    expect(ctrl.npcs.length, 22);
  });
}
