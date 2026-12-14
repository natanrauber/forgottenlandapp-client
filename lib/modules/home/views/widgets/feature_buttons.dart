import 'package:flutter/cupertino.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../core/routes.dart';
import '../../../highscores/highscores.dart';
import '../../../settings/controllers/settings_controller.dart';
import '../../../settings/models/feature_model.dart';
import 'grid_button_model.dart';

class FeatureButtons {
  FeatureButtons({
    required this.highscoresCtrl,
    required this.settingsCtrl,
  });

  final HighscoresController highscoresCtrl;
  final SettingsController settingsCtrl;

  bool _isEnabled(String name) =>
      settingsCtrl.features
          .firstWhereOrNull((Feature e) => e.name == name)
          ?.enabled ??
      false;

  GridButtonModel get home => GridButtonModel(
        enabled: true,
        name: 'Home',
        icon: CupertinoIcons.house_fill,
        iconColor: FeatureIconColors.home,
        onTap: () => Get.toNamed<dynamic>(Routes.home.name),
      );

  List<GridButtonModel> get highscores => <GridButtonModel>[
        _highscores(),
        _rookmaster(),
        _expgained(),
        _onlineTime(),
      ];

  // Events leads Other (2026-12-14); Live streams hidden for now —
  // route kept for direct links, just no menu/grid entry.
  List<GridButtonModel> get other => <GridButtonModel>[
        _events(),
        _onlineCharacters(),
        _characters(),
        _bazaar(),
      ];

  List<GridButtonModel> get library => <GridButtonModel>[
        _books(),
        _npcs(),
        _creatures(),
        _about(),
      ];

  GridButtonModel _highscores() => GridButtonModel(
        enabled: _isEnabled('Highscores'),
        name: 'Highscores',
        icon: CupertinoIcons.chart_bar_alt_fill,
        iconColor: FeatureIconColors.highscores,
        onTap: _goToHighscoresPage,
      );

  Future<void> _goToHighscoresPage() async {
    final String c = highscoresCtrl.category.value;
    final String p = highscoresCtrl.timeframe.value;
    String route = '${Routes.highscores.name}/$c';
    if (c == 'Experience gained' || c == 'Online time') route = '$route/$p';

    return Get.toNamed(route.toLowerCase().replaceAll(' ', ''));
  }

  GridButtonModel _expgained() => GridButtonModel(
        enabled: _isEnabled('Highscores'),
        name: 'Exp\ngained',
        shortName: 'Exp gained',
        icon: CupertinoIcons.graph_square_fill,
        iconColor: FeatureIconColors.expGained,
        onTap: () {
          final String timeframe =
              highscoresCtrl.timeframe.value.toLowerCase().replaceAll(' ', '');
          return Get.toNamed<dynamic>(
              '${Routes.highscores.name}/experiencegained/$timeframe');
        },
      );

  GridButtonModel _rookmaster() => GridButtonModel(
        enabled: _isEnabled('Highscores'),
        name: 'Rook\nMaster',
        shortName: 'Rook Master',
        icon: CupertinoIcons.star_fill,
        iconColor: FeatureIconColors.rookMaster,
        onTap: () =>
            Get.toNamed<dynamic>('${Routes.highscores.name}/rookmaster'),
      );

  GridButtonModel _onlineTime() => GridButtonModel(
        enabled: _isEnabled('Highscores'),
        name: 'Online\ntime',
        shortName: 'Online time',
        icon: CupertinoIcons.clock_fill,
        iconColor: FeatureIconColors.onlineTime,
        onTap: () {
          final String timeframe =
              highscoresCtrl.timeframe.value.toLowerCase().replaceAll(' ', '');
          return Get.toNamed<dynamic>(
              '${Routes.highscores.name}/onlinetime/$timeframe');
        },
      );

  GridButtonModel _events() => GridButtonModel(
        // Events has its own flag; missing row = enabled until inserted.
        enabled:
            settingsCtrl.isFeatureEnabled('Events', enabledWhenMissing: true),
        name: 'Events',
        icon: CupertinoIcons.bell_fill,
        iconColor: FeatureIconColors.events,
        onTap: () => Get.toNamed<dynamic>(Routes.events.name),
      );

  GridButtonModel _onlineCharacters() => GridButtonModel(
        enabled: _isEnabled('Online'),
        name: 'Who is\nonline',
        shortName: 'Online',
        icon: CupertinoIcons.person_2_fill,
        iconColor: FeatureIconColors.online,
        onTap: () => Get.toNamed<dynamic>(Routes.online.name),
      );

  GridButtonModel _characters() => GridButtonModel(
        enabled: _isEnabled('Characters'),
        name: 'Characters',
        icon: CupertinoIcons.person_fill,
        iconColor: FeatureIconColors.characters,
        onTap: () => Get.toNamed<dynamic>(Routes.character.name),
      );

  GridButtonModel _bazaar() => GridButtonModel(
        enabled: _isEnabled('Bazaar'),
        name: 'Char\nBazaar',
        shortName: 'Bazaar',
        icon: CupertinoIcons.cart_fill,
        iconColor: FeatureIconColors.bazaar,
        onTap: () => Get.toNamed<dynamic>(Routes.bazaar.name),
      );

  GridButtonModel _books() => GridButtonModel(
        enabled: _isEnabled('Books'),
        name: 'Books',
        icon: CupertinoIcons.book_fill,
        iconColor: FeatureIconColors.books,
        onTap: () => Get.toNamed<dynamic>(Routes.books.name),
      );

  GridButtonModel _npcs() => GridButtonModel(
        enabled: _isEnabled('NPCs'),
        name: 'NPCs\ntranscripts',
        shortName: 'Transcripts',
        icon: CupertinoIcons.doc_text_fill,
        iconColor: FeatureIconColors.npcs,
        onTap: () => Get.toNamed<dynamic>(Routes.npcs.name),
      );

  GridButtonModel _creatures() => GridButtonModel(
        enabled: _isEnabled('Creatures'),
        name: 'Creatures',
        icon: CupertinoIcons.paw_solid,
        iconColor: FeatureIconColors.creatures,
        onTap: () => Get.toNamed<dynamic>(Routes.creatures.name),
      );

  GridButtonModel _about() => GridButtonModel(
        enabled: _isEnabled('About'),
        name: 'About\nFL',
        shortName: 'About FL',
        icon: CupertinoIcons.shield_fill,
        iconColor: FeatureIconColors.about,
        onTap: () => Get.toNamed<dynamic>(Routes.guild.name),
      );
}
