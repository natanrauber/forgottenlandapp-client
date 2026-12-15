import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../highscores/highscores.dart';
import '../../../settings/controllers/settings_controller.dart';
import 'feature_buttons.dart';
import 'grid_button_model.dart';

class HomeScreenGrid extends StatefulWidget {
  @override
  State<HomeScreenGrid> createState() => _HomeScreenGridState();
}

class _HomeScreenGridState extends State<HomeScreenGrid> {
  late final FeatureButtons _featureButtons = FeatureButtons(
    highscoresCtrl: Get.find<HighscoresController>(),
    settingsCtrl: Get.find<SettingsController>(),
  );

  List<GridButtonModel> get _highscoresButtons => _featureButtons.highscores;
  List<GridButtonModel> get _libraryButtons => _featureButtons.library;
  List<GridButtonModel> get _otherButtons => _featureButtons.other;

  final double crossAxisSpacing = 12;

  @override
  Widget build(BuildContext context) => Obx(() {
        _featureButtons.settingsCtrl.features.length;
        return Builder(
          builder: (_) {
            if (MediaQuery.of(context).size.width >= 1000) return _gridWide();
            if (MediaQuery.of(context).size.width >= 856) return _gridMedium();
            return _gridNarrow();
          },
        );
      });

  Widget _gridWide() => _grid(
        list: _highscoresButtons + _otherButtons + _libraryButtons,
        asRow: true,
      );

  Widget _gridNarrow() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _grid(name: 'Highscores', list: _highscoresButtons),
          const SizedBox(height: 16),
          _grid(name: 'Other', list: _otherButtons),
          const SizedBox(height: 16),
          _grid(name: 'Library', list: _libraryButtons),
        ],
      );

  Widget _gridMedium() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _grid(name: 'Highscores', list: _highscoresButtons),
              const SizedBox(
                width: 16,
              ),
              _grid(name: 'Other', list: _otherButtons),
            ],
          ),
          const SizedBox(height: 16),
          _grid(name: 'Library', list: _libraryButtons),
        ],
      );

  Widget _grid(
      {String? name, required List<GridButtonModel> list, bool asRow = false}) {
    final int crossAxisCount = asRow ? list.length : 4;
    double screenWidth = MediaQuery.of(context).size.width;
    screenWidth = screenWidth > 436 && !asRow ? 436 : screenWidth;
    if (screenWidth > 1280) screenWidth = 1280;
    final double spacing = (crossAxisCount - 1) * crossAxisSpacing;
    final double buttonWidth =
        (screenWidth - spacing - 32 - 24) / crossAxisCount;
    final double buttonHeight = buttonWidth + (asRow ? 23 : 36);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (name != null) _title(name),
        if (name != null) const SizedBox(height: 3),
        Container(
          constraints: asRow ? null : const BoxConstraints(maxWidth: 404),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          decoration: context.colors.cardDecoration(
            color: asRow && MediaQuery.of(context).size.width >= 1280
                ? context.colors.bgDefault
                : context.colors.bgPaper,
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: crossAxisSpacing,
              childAspectRatio: buttonWidth /
                  (buttonHeight < (asRow ? 109 : 122)
                      ? buttonHeight
                      : (asRow ? 109 : 122)),
            ),
            itemCount: list.length,
            itemBuilder: (_, int index) =>
                _gridItemBuilder(list, index, crossAxisCount, asRow),
          ),
        ),
      ],
    );
  }

  Widget _title(String text) => SectionHeader(
        title: text,
        selectable: true,
      );

  Widget _gridItemBuilder(
      List<GridButtonModel> list, int index, int crossAxisCount, bool asRow) {
    final GridButtonModel item = list[index];

    return Column(
      children: <Widget>[
        _buttonBody(item, crossAxisCount, asRow),
        SizedBox(height: !asRow && item.name.contains('\n') ? 4 : 8),
        _buttonName(item, asRow),
      ],
    );
  }

  Widget _buttonBody(GridButtonModel item, int crossAxisCount, bool asRow) {
    double screenWidth = MediaQuery.of(context).size.width;
    screenWidth = screenWidth > 436 && !asRow ? 436 : screenWidth;
    if (screenWidth > 1280) screenWidth = 1280;
    final double spacing = (crossAxisCount - 1) * crossAxisSpacing;
    final double buttonSize =
        (screenWidth - spacing - 32 - 24) / crossAxisCount;

    return ClickableContainer(
      enabled: item.enabled,
      onTap: item.onTap,
      semanticLabel: item.shortName ?? item.name.replaceAll('\n', ' '),
      analyticsLabel:
          'home_grid_${(item.shortName ?? item.name).toLowerCase().replaceAll('\n', '_').replaceAll(' ', '_')}',
      height: buttonSize,
      width: buttonSize,
      constraints: const BoxConstraints(maxHeight: 86, maxWidth: 86),
      // Center the 54px tile at its true size: without alignment the
      // tight height/width propagate into the tile, stretching it
      // over the whole button and covering the hover fill and the
      // focus/splash tint painted behind it.
      alignment: Alignment.center,
      // Solid fill, no translucent button background (audit).
      color: asRow && MediaQuery.of(context).size.width >= 1280
          ? context.colors.bgPaper
          : context.colors.bgDefault,
      hoverColor: context.colors.bgHover,
      decoration: context.colors.insetDecoration(
        color: asRow && MediaQuery.of(context).size.width >= 1280
            ? context.colors.bgPaper
            : context.colors.bgDefault,
      ),
      child: FeatureIconTile(
        icon: item.icon,
        color: item.iconColor,
        size: 54,
        enabled: item.enabled,
      ),
    );
  }

  Widget _buttonName(GridButtonModel item, bool asRow) => Text(
        asRow ? item.shortName ?? item.name : item.name,
        textAlign: TextAlign.center,
        maxLines: 2,
        style: TextStyle(
          fontSize: AppTypography.caption,
          height: 14 / 11,
          fontWeight: FontWeight.w600,
          color: item.enabled
              ? context.colors.textPrimary
              : context.colors.textSecondary,
          overflow: TextOverflow.ellipsis,
        ),
      );
}
