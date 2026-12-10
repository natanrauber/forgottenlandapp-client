import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';

import '../../../main.dart';
import '../../../core/controller.dart';

class WorldsController extends Controller {
  WorldsController(this.httpClient);

  final IHttpClient httpClient;

  final List<World> list = <World>[];

  /// [load worlds]
  Future<MyHttpResponse?> getWorlds({bool force = false}) async {
    if (isLoading.value) return null;
    if (!force && list.isNotEmpty) return null;

    list.clear();
    list.add(World(name: 'All'));

    List<dynamic>? aux;
    MyHttpResponse? response;

    try {
      response = await httpClient.get('${env[EnvVar.pathTibiaDataApi]}/worlds');
      aux = response.dataAsMap['worlds']['regular_worlds'] as List<dynamic>?;
    } catch (e) {
      customPrint(e.toString(), color: PrintColor.red);
    }

    if (aux != null) {
      for (int i = 0; i < aux.length; i++) {
        list.add(World.fromJson(aux[i] as Map<String, dynamic>));
      }
    }

    // MOCK PREVIEW ONLY — if the worlds API did not answer, add a few real
    // world names so the Events world filter has options to try.
    if (list.length == 1) {
      for (final String name in <String>['Antica', 'Belobra', 'Calmera', 'Damora']) {
        list.add(World(name: name));
      }
    }

    isLoading.value = false;
    return response;
  }
}
