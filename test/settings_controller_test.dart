// Regression tests for issue #52: Events was hidden while the features
// list was empty despite enabledWhenMissing: true, and pull-to-refresh
// cleared the flags for the whole request so flag-gated buttons and the
// Latest events widget flickered or vanished (and stayed gone on a
// failed refresh).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_utils/utils.dart';

import 'package:forgottenland/main.dart' as app;
import 'package:forgottenland/modules/settings/controllers/settings_controller.dart';
import 'package:forgottenland/modules/settings/models/feature_model.dart';

class _FakeHttpClient implements IHttpClient {
  Completer<MyHttpResponse>? pending;
  MyHttpResponse? nextResponse;
  int getCalls = 0;

  @override
  Future<MyHttpResponse> get(String path,
      {Map<String, dynamic>? headers}) async {
    getCalls++;
    if (pending != null) return pending!.future;
    return nextResponse ?? MyHttpResponse(statusCode: 500);
  }

  @override
  Future<MyHttpResponse> post(String path, dynamic data,
          {Map<String, dynamic>? headers}) async =>
      MyHttpResponse(statusCode: 500);
}

MyHttpResponse _featuresResponse(List<Map<String, dynamic>> rows) =>
    MyHttpResponse(
      statusCode: 200,
      data: <String, dynamic>{'data': rows},
    );

void main() {
  setUpAll(() {
    // getFeatures reads the API base path from the global env set up in
    // main(); provide a dummy one (the fake client ignores the path).
    app.env = Env(
      env: const <String, String>{
        'pathForgottenLandApi': 'https://example.invalid',
      },
      required: const <EnvVar>[],
    );
  });

  group('SettingsController.isFeatureEnabled', () {
    test('empty list respects enabledWhenMissing', () {
      final SettingsController ctrl = SettingsController(_FakeHttpClient());
      expect(ctrl.features, isEmpty);
      expect(
        ctrl.isFeatureEnabled('Events', enabledWhenMissing: true),
        isTrue,
      );
      expect(ctrl.isFeatureEnabled('Events'), isFalse);
    });

    test('missing row respects enabledWhenMissing once loaded', () {
      final SettingsController ctrl = SettingsController(_FakeHttpClient());
      ctrl.features.add(Feature(name: 'Highscores', enabled: true));
      expect(
        ctrl.isFeatureEnabled('Events', enabledWhenMissing: true),
        isTrue,
      );
      expect(ctrl.isFeatureEnabled('Events'), isFalse);
    });

    test('explicit row wins over enabledWhenMissing', () {
      final SettingsController ctrl = SettingsController(_FakeHttpClient());
      ctrl.features.add(Feature(name: 'Events', enabled: false));
      expect(
        ctrl.isFeatureEnabled('Events', enabledWhenMissing: true),
        isFalse,
      );
    });
  });

  group('SettingsController.getFeatures', () {
    test('force refresh keeps current flags until the response lands',
        () async {
      final _FakeHttpClient http = _FakeHttpClient();
      final SettingsController ctrl = SettingsController(http);
      ctrl.features.add(Feature(name: 'Events', enabled: true));

      http.pending = Completer<MyHttpResponse>();
      final Future<MyHttpResponse?> refresh = ctrl.getFeatures(force: true);

      // Mid-refresh the old flags must still be in effect: no clearing.
      expect(ctrl.features.length, 1);
      expect(
        ctrl.isFeatureEnabled('Events', enabledWhenMissing: true),
        isTrue,
      );

      http.pending!.complete(_featuresResponse(<Map<String, dynamic>>[
        <String, dynamic>{'name': 'Highscores', 'enabled': true},
        <String, dynamic>{'name': 'Events', 'enabled': true},
      ]));
      final MyHttpResponse? response = await refresh;

      expect(response?.success, isTrue);
      expect(ctrl.isLoading.value, isFalse);
      // Replaced atomically, not appended to the old list.
      expect(
        ctrl.features.map((Feature e) => e.name),
        <String?>['Highscores', 'Events'],
      );
    });

    test('failed force refresh keeps the previous flags', () async {
      final _FakeHttpClient http = _FakeHttpClient()
        ..nextResponse = MyHttpResponse(statusCode: 500);
      final SettingsController ctrl = SettingsController(http);
      ctrl.features.add(Feature(name: 'Events', enabled: true));

      final MyHttpResponse? response = await ctrl.getFeatures(force: true);

      expect(response?.success, isFalse);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.features.length, 1);
      expect(ctrl.features.single.name, 'Events');
    });

    test('reload after an empty successful load does not duplicate rows',
        () async {
      final _FakeHttpClient http = _FakeHttpClient()
        ..nextResponse = _featuresResponse(<Map<String, dynamic>>[]);
      final SettingsController ctrl = SettingsController(http);

      await ctrl.getFeatures();
      expect(ctrl.features, isEmpty);
      // Empty list still counts as enabledWhenMissing for Events.
      expect(
        ctrl.isFeatureEnabled('Events', enabledWhenMissing: true),
        isTrue,
      );

      http.nextResponse = _featuresResponse(<Map<String, dynamic>>[
        <String, dynamic>{'name': 'Events', 'enabled': true},
      ]);
      await ctrl.getFeatures();
      await ctrl.getFeatures(force: true);
      expect(ctrl.features.length, 1);
    });
  });
}
