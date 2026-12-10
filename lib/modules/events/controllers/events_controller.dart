import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';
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

    // MOCK PREVIEW ONLY — fake events instead of the API call, so the page
    // can be seen before the table exists and the backend is merged.
    // Filtered by the current world/type so the filter bar works.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final List<EventEntry> mock = _mockEvents.where((EventEntry e) {
      if (world.value.name != 'All' && e.world != world.value.name) return false;
      if (type.value != 'all' && e.type != type.value) return false;
      return true;
    }).toList();
    if (pageCtrl.value == 1) list.addAll(mock);
    loadedAll.value = true;

    isLoading.value = false;
  }

  // MOCK PREVIEW ONLY — fake events (level 30+, realistic Rookgaard names).
  static final List<EventEntry> _mockEvents = <EventEntry>[
    EventEntry(character: 'Rookstayer', world: 'Antica', type: 'advancement', previousLevel: 41, level: 42, expBefore: 1234567, expAfter: 1289000, date: '2026-12-10'),
    EventEntry(character: 'Sir Rookgaard', world: 'Antica', type: 'death', previousLevel: 38, level: 38, expBefore: 980000, expAfter: 910000, date: '2026-12-10', killer: 'rotworm'),
    EventEntry(character: 'Old Rook', world: 'Belobra', type: 'advancement', previousLevel: 30, level: 31, expBefore: 368599, expAfter: 400200, date: '2026-12-10'),
    EventEntry(character: 'Rook Legend', world: 'Belobra', type: 'regression', previousLevel: 45, level: 44, expBefore: 1500000, expAfter: 1380000, date: '2026-12-10', killer: 'minotaur'),
    EventEntry(character: 'Master Rook', world: 'Calmera', type: 'advancement', previousLevel: 52, level: 53, expBefore: 2100000, expAfter: 2180000, date: '2026-12-10'),
    EventEntry(character: 'Rookie Hero', world: 'Calmera', type: 'death', previousLevel: 33, level: 33, expBefore: 520000, expAfter: 480000, date: '2026-12-10', killer: 'minotaur'),
    EventEntry(character: 'Elder Rook', world: 'Antica', type: 'advancement', previousLevel: 60, level: 61, expBefore: 2900000, expAfter: 3010000, date: '2026-12-10'),
    EventEntry(character: 'Rook Guardian', world: 'Damora', type: 'advancement', previousLevel: 35, level: 37, expBefore: 700000, expAfter: 820000, date: '2026-12-10'),
    EventEntry(character: 'Tibia Rook', world: 'Belobra', type: 'death', previousLevel: 40, level: 40, expBefore: 1100000, expAfter: 1020000, date: '2026-12-09', killer: 'orc warrior'),
    EventEntry(character: 'Rook Knight', world: 'Calmera', type: 'advancement', previousLevel: 47, level: 48, expBefore: 1650000, expAfter: 1720000, date: '2026-12-09'),
    EventEntry(character: 'Rook Warrior', world: 'Antica', type: 'regression', previousLevel: 55, level: 54, expBefore: 2400000, expAfter: 2250000, date: '2026-12-09', killer: 'demon skeleton'),
    EventEntry(character: 'Rook Hunter', world: 'Damora', type: 'advancement', previousLevel: 31, level: 32, expBefore: 400200, expAfter: 435000, date: '2026-12-09'),
    EventEntry(character: 'Rook Veteran', world: 'Antica', type: 'death', previousLevel: 50, level: 50, expBefore: 1950000, expAfter: 1810000, date: '2026-12-09', killer: 'demon skeleton'),
    EventEntry(character: 'Rook Keeper', world: 'Belobra', type: 'advancement', previousLevel: 36, level: 37, expBefore: 760000, expAfter: 820000, date: '2026-12-09'),
    EventEntry(character: 'Rook Scout', world: 'Calmera', type: 'advancement', previousLevel: 44, level: 45, expBefore: 1420000, expAfter: 1500000, date: '2026-12-09'),
    EventEntry(character: 'Rook Ranger', world: 'Damora', type: 'death', previousLevel: 34, level: 34, expBefore: 580000, expAfter: 530000, date: '2026-12-09', killer: 'troll'),
  ];
}
