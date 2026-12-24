import 'dart:async';

import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';
import '../../../core/routes.dart';
import '../../../main.dart';
import '../../events/models/event_entry.dart';
import '../models/calendar_event.dart';

class HomeController extends Controller {
  HomeController(this.httpClient);

  final IHttpClient httpClient;

  RxBool isLoadingOverview = false.obs;
  // True when the last overview fetch failed (API error, or a partial
  // payload with every Supabase-backed list empty). Widgets show a
  // retry state instead of indefinite 'Waiting for data...'.
  RxBool hasOverviewError = false.obs;
  RxList<News> news = <News>[].obs;
  RxList<HighscoresEntry> overviewExpgain = <HighscoresEntry>[].obs;
  RxList<HighscoresEntry> overviewOnlinetime = <HighscoresEntry>[].obs;
  RxList<HighscoresEntry> overviewRookmaster = <HighscoresEntry>[].obs;
  RxList<HighscoresEntry> overviewExperience = <HighscoresEntry>[].obs;
  RxList<HighscoresEntry> overviewOnline = <HighscoresEntry>[].obs;
  RxList<EventEntry> latestEvents = <EventEntry>[].obs;
  RxList<CalendarEvent> calendarEvents = <CalendarEvent>[].obs;
  RxBool isLoadingLatestEvents = false.obs;

  Timer? timerOverview;
  Timer? timerNews;
  Future<MyHttpResponse>? _overviewRequest;

  Future<MyHttpResponse> getNews({bool showLoading = true}) async {
    if (showLoading) isLoading.value = true;
    final MyHttpResponse response =
        await httpClient.get('${env[EnvVar.pathTibiaDataApi]}/news/latest');

    if (response.success) {
      news.value = (response.dataAsMap['news'] as List<dynamic>)
          .map((dynamic e) => News.fromJson(e))
          .toList();
    }

    isLoading.value = false;
    return response;
  }

  /// Official Tibia events from the FL API daily cache of the
  /// Tibia.com event calendar. Empty (card hidden) until the API
  /// serves data; never hardcoded dates.
  Future<void> getCalendar() async {
    try {
      final MyHttpResponse response = await httpClient
          .get('${env[EnvVar.pathForgottenLandApi]}/calendar');
      final dynamic data = response.dataAsMap['data'];
      if (response.success && data is Map<String, dynamic>) {
        final dynamic list = data['events'];
        if (list is List<dynamic>) {
          calendarEvents.value = list
              .whereType<Map<String, dynamic>>()
              .map(CalendarEvent.fromJson)
              .where((CalendarEvent e) => e.name.isNotEmpty)
              .toList();
        }
      }
    } catch (e) {
      customPrint(e, color: PrintColor.red);
    }
  }

  Future<MyHttpResponse> getOverview() async {
    if (_overviewRequest != null) return _overviewRequest!;

    isLoadingOverview.value = true;
    _overviewRequest = _fetchOverview();

    try {
      return await _overviewRequest!;
    } finally {
      _overviewRequest = null;
      isLoadingOverview.value = false;
    }
  }

  Future<MyHttpResponse> _fetchOverview() async {
    final MyHttpResponse response = await httpClient
        .get('${env[EnvVar.pathForgottenLandApi]}/highscores/overview');

    hasOverviewError.value = !response.success;
    if (response.success) {
      final Overview overview = Overview.fromJson(
        (response.dataAsMap['data'] as Map<String, dynamic>?) ??
            <String, dynamic>{},
      );
      overviewExpgain.value = overview.experiencegained.toList();
      overviewOnlinetime.value = overview.onlinetime
          .map((OnlineEntry e) => HighscoresEntry.fromOnlineEntry(e))
          .toList();
      overviewRookmaster.value = overview.rookmaster.toList();
      overviewExperience.value = overview.experience.toList();
      overviewOnline.value = overview.online
          .map((OnlineEntry e) => HighscoresEntry.fromOnlineEntry(e))
          .toList();
      // Latest events ride along with the overview (top 5); the full
      // list is only fetched when the Events page opens. Fallback to the
      // separate endpoint only against an older API without `events`.
      final Map<String, dynamic> data =
          (response.dataAsMap['data'] as Map<String, dynamic>?) ??
              <String, dynamic>{};
      // Against an API that still returns a partial 200 when every
      // Supabase source is down: experience (TibiaData) present but all
      // Supabase-backed lists empty is an outage, not empty data.
      hasOverviewError.value = overview.experiencegained.isEmpty &&
          overview.onlinetime.isEmpty &&
          overview.rookmaster.isEmpty &&
          overview.online.isEmpty &&
          overview.events.isEmpty;
      if (data.containsKey('events')) {
        latestEvents.value =
            overview.events.map(EventEntry.fromJson).take(5).toList();
      } else {
        getLatestEvents();
      }
    }

    return response;
  }

  /// Latest 5 events for the "Latest events" widget, from the same
  /// endpoint as the Events page (first page, all worlds/types).
  Future<void> getLatestEvents() async {
    if (isLoadingLatestEvents.value) return;
    isLoadingLatestEvents.value = true;
    try {
      final MyHttpResponse response = await httpClient.get(
        '${env[EnvVar.pathForgottenLandApi]}/events/all/all/1',
      );
      if (response.success && response.dataAsMap['data'] is List<dynamic>) {
        final List<dynamic> rows = response.dataAsMap['data'] as List<dynamic>;
        latestEvents.value = rows
            .whereType<Map<String, dynamic>>()
            .map(EventEntry.fromJson)
            .take(5)
            .toList();
      }
    } catch (e) {
      customPrint(e, color: PrintColor.red);
    }
    isLoadingLatestEvents.value = false;
  }

  void runTimer() {
    if (timerOverview == null) {
      timerOverview = Timer.periodic(
        const Duration(minutes: 5),
        (_) {
          // Latest events refresh with the overview.
          if (isLoadingOverview.value) return;
          getOverview();
        },
      );
      customPrint('Periodic timer started: overview [5 min]');
    }
    if (timerNews == null) {
      timerNews = Timer.periodic(
        const Duration(hours: 1),
        (_) async {
          if (Get.currentRoute != Routes.home.name) return;
          do {
            await Future<dynamic>.delayed(const Duration(seconds: 5));
          } while (isLoading.value);
          getNews(showLoading: false);
        },
      );
      customPrint('Periodic timer started: news [1 hour]');
    }
  }
}
