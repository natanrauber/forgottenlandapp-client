import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';
import '../../../main.dart';
import '../../shared/controllers/worlds_controller.dart';
import '../models/event_entry.dart';

class EventsController extends Controller {
  EventsController(this.httpClient);

  final IHttpClient httpClient;

  final WorldsController _worldsCtrl = Get.find<WorldsController>();

  RxInt pageCtrl = 1.obs;

  RxList<EventEntry> list = <EventEntry>[].obs;
  Rx<World> world = World(name: 'All').obs;
  RxString type = 'all'.obs;
  RxBool loadedAll = false.obs;

  Future<void> loadEvents({bool newPage = false}) async {
    pageCtrl.value = newPage ? pageCtrl.value + 1 : 1;
    if (!newPage) {
      loadedAll.value = false;
      list.clear();
    }
    if (pageCtrl.value > 20) {
      loadedAll.value = true;
      isLoading.value = false;
      return;
    }

    isLoading.value = true;

    if (_worldsCtrl.list.isEmpty) await _worldsCtrl.getWorlds();

    try {
      final MyHttpResponse response = await httpClient.get(
        '${env[EnvVar.pathForgottenLandApi]}/events/${world.value.name}/${type.value}/$pageCtrl'
            .toLowerCase()
            .replaceAll(' ', ''),
      );

      if (response.statusCode == 204 || response.statusCode == 404) {
        loadedAll.value = true;
      } else if (response.success && response.dataAsMap['data'] == null) {
        loadedAll.value = true;
      } else if (response.success) {
        final List<dynamic> rows = response.dataAsMap['data'] as List<dynamic>? ?? <dynamic>[];
        for (final dynamic row in rows) {
          if (row is Map<String, dynamic>) list.add(EventEntry.fromJson(row));
        }
        if (rows.length < 50) loadedAll.value = true;
      } else {
        // Roll the page back so the next "load more" retries this page.
        pageCtrl.value = pageCtrl.value - 1;
      }
    } catch (e) {
      customPrint(e, color: PrintColor.red);
      pageCtrl.value = pageCtrl.value - 1;
    }

    isLoading.value = false;
  }
}
