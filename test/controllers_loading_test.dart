// Regression tests for the Creatures/Books spinner fix (commits 89593a7 and
// ab33052, PRs 11 and 12): CreatureController.getAll and BooksController.getAll
// reset isLoading in a finally block and report a 500 response on asset-load
// failure, so the pages never hang on an infinite spinner. These tests guard
// that behavior: a missing or malformed asset must finish with isLoading false
// and response.error true, and a retry after the failure must re-run the load
// instead of returning early.
// The asset failures are simulated by replacing the test binding's
// 'flutter/assets' message handler: the handler fails the target asset (or
// serves malformed bytes for it) and serves every other asset from disk, so
// the retry-after-recovery tests exercise the real bundled JSON.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';

import 'package:forgottenland/modules/books/controllers/books_controller.dart';
import 'package:forgottenland/modules/creatures/controllers/creature_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const String creaturesAsset = 'assets/creatures/creature_entries.json';
  const String booksAsset = 'assets/books/book_entries.json';

  String? failingAsset;
  String? malformedBody;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (ByteData? message) async {
      final String key = utf8.decode(message!.buffer.asUint8List());
      if (key == failingAsset) {
        if (malformedBody != null) {
          final Uint8List bytes =
              Uint8List.fromList(utf8.encode(malformedBody!));
          return bytes.buffer.asByteData();
        }
        return null;
      }
      final File file = File(key);
      if (!file.existsSync()) {
        return null;
      }
      return file.readAsBytesSync().buffer.asByteData();
    });
  });

  setUp(() {
    failingAsset = null;
    malformedBody = null;
    // rootBundle caches loaded strings: without this, a success test would
    // leave the asset cached and the failure tests would never hit the
    // mocked messenger.
    (rootBundle as CachingAssetBundle).clear();
  });

  group('CreatureController.getAll', () {
    test('loads the bundled creatures and resets isLoading', () async {
      final CreatureController ctrl = CreatureController();
      final MyHttpResponse? result = await ctrl.getAll();
      expect(result, isNotNull);
      expect(result!.error, isFalse);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.entries.length, 43);
    });

    test('missing asset finishes with isLoading false and error true',
        () async {
      failingAsset = creaturesAsset;
      final CreatureController ctrl = CreatureController();
      final MyHttpResponse? result = await ctrl.getAll();
      expect(result, isNotNull);
      expect(result!.error, isTrue);
      expect(result.statusCode, 500);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.entries, isEmpty);
    });

    test('malformed JSON finishes with isLoading false and error true',
        () async {
      failingAsset = creaturesAsset;
      malformedBody = 'this is not json';
      final CreatureController ctrl = CreatureController();
      final MyHttpResponse? result = await ctrl.getAll();
      expect(result, isNotNull);
      expect(result!.error, isTrue);
      expect(result.statusCode, 500);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.entries, isEmpty);
    });

    test('retry after failure re-runs the load instead of returning early',
        () async {
      failingAsset = creaturesAsset;
      final CreatureController ctrl = CreatureController();
      final MyHttpResponse? first = await ctrl.getAll();
      expect(first, isNotNull);
      expect(first!.error, isTrue);
      // Still failing: the retry must run again and report the failure
      // instead of early-returning null.
      final MyHttpResponse? second = await ctrl.getAll();
      expect(second, isNotNull);
      expect(second!.error, isTrue);
      expect(ctrl.isLoading.value, isFalse);
    });

    test('retry after recovery reloads the creatures', () async {
      failingAsset = creaturesAsset;
      final CreatureController ctrl = CreatureController();
      final MyHttpResponse? first = await ctrl.getAll();
      expect(first, isNotNull);
      expect(first!.error, isTrue);
      // The asset is back: the retry must re-run the load and recover.
      // Note: rootBundle caches even failed loadString futures, so the
      // cached failure has to be evicted for the retry to see the asset
      // again (in the shipped app the asset can only come back with a new
      // build, i.e. a fresh bundle).
      failingAsset = null;
      (rootBundle as CachingAssetBundle).clear();
      final MyHttpResponse? second = await ctrl.getAll();
      expect(second, isNotNull);
      expect(second!.error, isFalse);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.entries.length, 43);
    });
  });

  group('BooksController.getAll', () {
    test('loads the bundled books and resets isLoading', () async {
      final BooksController ctrl = BooksController();
      final MyHttpResponse? result = await ctrl.getAll();
      expect(result, isNotNull);
      expect(result!.error, isFalse);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.books.length, 48);
    });

    test('missing asset finishes with isLoading false and error true',
        () async {
      failingAsset = booksAsset;
      final BooksController ctrl = BooksController();
      final MyHttpResponse? result = await ctrl.getAll();
      expect(result, isNotNull);
      expect(result!.error, isTrue);
      expect(result.statusCode, 500);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.books, isEmpty);
    });

    test('malformed JSON finishes with isLoading false and error true',
        () async {
      failingAsset = booksAsset;
      malformedBody = 'this is not json';
      final BooksController ctrl = BooksController();
      final MyHttpResponse? result = await ctrl.getAll();
      expect(result, isNotNull);
      expect(result!.error, isTrue);
      expect(result.statusCode, 500);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.books, isEmpty);
    });

    test('retry after failure re-runs the load instead of returning early',
        () async {
      failingAsset = booksAsset;
      final BooksController ctrl = BooksController();
      final MyHttpResponse? first = await ctrl.getAll();
      expect(first, isNotNull);
      expect(first!.error, isTrue);
      // Still failing: the retry must run again and report the failure
      // instead of early-returning null.
      final MyHttpResponse? second = await ctrl.getAll();
      expect(second, isNotNull);
      expect(second!.error, isTrue);
      expect(ctrl.isLoading.value, isFalse);
    });

    test('retry after recovery reloads the books', () async {
      failingAsset = booksAsset;
      final BooksController ctrl = BooksController();
      final MyHttpResponse? first = await ctrl.getAll();
      expect(first, isNotNull);
      expect(first!.error, isTrue);
      // The asset is back: the retry must re-run the load and recover.
      // Note: rootBundle caches even failed loadString futures, so the
      // cached failure has to be evicted for the retry to see the asset
      // again (in the shipped app the asset can only come back with a new
      // build, i.e. a fresh bundle).
      failingAsset = null;
      (rootBundle as CachingAssetBundle).clear();
      final MyHttpResponse? second = await ctrl.getAll();
      expect(second, isNotNull);
      expect(second!.error, isFalse);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.books.length, 48);
    });
  });
}
