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
  /// Before the features are loaded (empty list) everything counts as
  /// disabled, matching the feature buttons. Once loaded, a missing row
  /// counts as disabled unless [enabledWhenMissing] is set — used by
  /// Events so it stays visible until its row is inserted, and only an
  /// explicit `enabled = false` row turns it off.
  bool isFeatureEnabled(String name, {bool enabledWhenMissing = false}) {
    if (features.isEmpty) return false;
    for (final Feature e in features) {
      if (e.name == name) return e.enabled;
    }
    return enabledWhenMissing;
  }

  /// Whether [name] has an explicit `enabled = false` row. Unlike
  /// [isFeatureEnabled], this is false before the features load and when
  /// the row is missing, so callers can skip work only once the flag is
  /// known to be off (never suppressing the initial load).
  bool isFeatureExplicitlyDisabled(String name) =>
      features.any((Feature e) => e.name == name && !e.enabled);

  Future<MyHttpResponse?> getFeatures({bool force = false}) async {
    if (isLoading.value) return null;
    if (!force && features.isNotEmpty) return null;

    isLoading.value = true;
    if (force) features.clear();

    final MyHttpResponse response = await httpClient
        .get('${env[EnvVar.pathForgottenLandApi]}/settings/features');

    if (response.success && response.dataAsMap['data'] is List) {
      for (final dynamic e in response.dataAsMap['data'] as List<dynamic>) {
        if (e is Map<String, dynamic>) features.add(Feature.fromJson(e));
      }
    }

    isLoading.value = false;
    return response;
  }
}
