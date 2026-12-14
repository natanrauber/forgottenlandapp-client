import 'package:flutter/cupertino.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../highscores/highscores.dart';
import '../../../settings/controllers/settings_controller.dart';
import 'feature_buttons.dart';
import 'grid_button_model.dart';

class FeaturesMenu extends StatefulWidget {
  @override
  State<FeaturesMenu> createState() => _FeaturesMenuState();
}

class _FeaturesMenuState extends State<FeaturesMenu> {
  late final FeatureButtons _featureButtons = FeatureButtons(
    highscoresCtrl: Get.find<HighscoresController>(),
    settingsCtrl: Get.find<SettingsController>(),
  );

  List<GridButtonModel> get _allButtons => <GridButtonModel>[
        _featureButtons.home,
        ..._featureButtons.highscores,
        ..._featureButtons.other,
        ..._featureButtons.library,
      ];

  @override
  Widget build(BuildContext context) => Obx(() {
        // Rebuild when feature flags load/refresh; plain list left
        // library buttons stuck disabled after async load.
        _featureButtons.settingsCtrl.features.length;
        return Container(
          width: 225,
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.bgPaper,
            borderRadius: BorderRadius.circular(AppRadius.iosCard),
            border: Border.all(color: context.colors.separator),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _allButtons.length,
            itemBuilder: _itemBuilder,
          ),
        );
      });

  Widget _itemBuilder(_, int index) {
    GridButtonModel item = _allButtons[index];

    return Column(
      children: <Widget>[
        if (index != 0) SizedBox(height: 10, width: 10),
        ClickableContainer(
          constraints: const BoxConstraints(minHeight: 45),
          enabled: item.enabled,
          onTap: item.onTap,
          semanticLabel: item.shortName ?? item.name.replaceAll('\n', ' '),
          analyticsLabel:
              'sidebar_feature_${(item.shortName ?? item.name).toLowerCase().replaceAll('\n', '_').replaceAll(' ', '_')}',
          color: context.colors.bgPaper,
          hoverColor: context.colors.bgHover,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.iosCard),
            border: Border.all(color: context.colors.separator),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: <Widget>[
              Icon(
                item.icon,
                size: 26 + item.resizeBy,
                color: item.enabled
                    ? context.colors.textPrimary
                    : context.colors.textSecondary,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2),
                  child: Text(
                    item.shortName ?? item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      height: 18 / 13,
                      fontSize: AppTypography.body,
                      fontWeight: FontWeight.w600,
                      color: item.enabled
                          ? context.colors.textPrimary
                          : context.colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
