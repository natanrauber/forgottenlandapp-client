import 'package:flutter/material.dart';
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

  // Same categories as the mobile home grid.
  List<(String?, List<GridButtonModel>)> get _sections => <(String?, List<GridButtonModel>)>[
        (null, <GridButtonModel>[_featureButtons.home]),
        ('Highscores', _featureButtons.highscores),
        ('Other', _featureButtons.other),
        ('Library', _featureButtons.library),
      ];

  @override
  Widget build(BuildContext context) => Obx(() => Container(
        width: 200,
        padding: EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.colors.bgDefault,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int i = 0; i < _sections.length; i++) ...<Widget>[
              if (i != 0) SizedBox(height: AppSpacing.md),
              _section(_sections[i]),
            ],
          ],
        ),
      ));

  Widget _section((String?, List<GridButtonModel>) section) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (section.$1 != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.legacy3),
              child: SelectableText(
                section.$1!,
                style: TextStyle(fontSize: AppTypography.body, height: 22 / 11),
              ),
            ),
            const SizedBox(height: AppSpacing.legacy3),
          ],
          for (int i = 0; i < section.$2.length; i++) ...<Widget>[
            if (i != 0) SizedBox(height: AppSpacing.legacy10),
            _button(section.$2[i]),
          ],
        ],
      );

  Widget _button(GridButtonModel item) => ClickableContainer(
        height: 45,
        enabled: item.enabled,
        onTap: item.onTap,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.panel),
          border: Border.all(
            width: 2,
            color: context.colors.textSecondary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 45,
              alignment: Alignment.center,
              child: Icon(
                item.icon,
                size: 22 + item.resizeBy,
                color: item.enabled ? AppColors.primary : context.colors.textSecondary.withValues(alpha: 0.5),
              ),
            ),
            SizedBox(width: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                item.shortName ?? item.name,
                style: TextStyle(
                  height: 1,
                  fontSize: AppTypography.body,
                ),
              ),
            ),
          ],
        ),
      );
}
