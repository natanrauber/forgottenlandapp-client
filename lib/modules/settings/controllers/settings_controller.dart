import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';
import '../../../main.dart';
import '../models/feature_model.dart';

class SettingsController extends Controller {
  SettingsController(this.httpClient);

  final IHttpClient httpClient;

  RxList<Feature> features = <Feature>[].obs;

  /// Whether [name] is enabled in the features table.
  ///
  /// A missing row counts as disabled unless [enabledWhenMissing] is
  /// set — used by Events so it stays visible until its row is
  /// inserted, and only an explicit `enabled = false` row turns it
  /// off. That includes the not-yet-loaded state: an empty list has
  /// no row for [name], so it must not override [enabledWhenMissing]
  /// (previously Events stayed hidden until the first load landed,
  /// and vanished again whenever a refresh emptied the list).
  bool isFeatureEnabled(String name, {bool enabledWhenMissing = false}) {
    for (final Feature e in features) {
      if (e.name == name) return e.enabled;
    }
    return enabledWhenMissing;
  }

  Future<MyHttpResponse?> getFeatures({bool force = false}) async {
    if (isLoading.value) return null;
    if (!force && features.isNotEmpty) return null;

    isLoading.value = true;
    try {
      // Never clear [features] up front: pull-to-refresh used to empty
      // the list for the whole request, so every flag-gated button and
      // the Latest events widget flickered or vanished until the
      // response landed (and stayed gone when it failed). Build the
      // replacement locally and swap it in atomically on success;
      // on failure the previous flags stay in effect.
      final MyHttpResponse response = await httpClient
          .get('${env[EnvVar.pathForgottenLandApi]}/settings/features');

      if (response.success && response.dataAsMap['data'] is List) {
        final List<Feature> loaded = <Feature>[
          for (final dynamic e in response.dataAsMap['data'] as List<dynamic>)
            if (e is Map<String, dynamic>) Feature.fromJson(e),
        ];
        features.assignAll(loaded);
      }

      return response;
    } finally {
      isLoading.value = false;
    }
  }
}
