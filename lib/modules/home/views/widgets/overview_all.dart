import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../settings/controllers/settings_controller.dart';
import 'widgets.dart';

class OverviewAll extends StatefulWidget {
  const OverviewAll({super.key});

  @override
  State<OverviewAll> createState() => _OverviewAllState();
}

class _OverviewAllState extends State<OverviewAll> {
  final SettingsController settingsCtrl = Get.find<SettingsController>();
  Timer? _sinceSaveTimer;

  bool get _eventsEnabled =>
      settingsCtrl.isFeatureEnabled('Events', enabledWhenMissing: true);

  @override
  void initState() {
    super.initState();
    _sinceSaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sinceSaveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Shimmer(
        child: Container(
          // width: 400,
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.bgPaper,
            borderRadius: BorderRadius.circular(AppRadius.iosCard),
            border: Border.all(color: context.colors.separator),
          ),
          child: Column(
            children: <Widget>[
              _sinceServerSave(),
              const SizedBox(height: 12),
              OverviewExpgain(),
              const SizedBox(height: 20),
              OverviewOnlinetime(),
              if (_eventsEnabled) ...<Widget>[
                const SizedBox(height: 20),
                LatestEvents(),
              ],
              const SizedBox(height: 20),
              OverviewRookmaster(),
              const SizedBox(height: 20),
              OverviewExperience(),
              const SizedBox(height: 20),
              OverviewOnline(),
            ],
          ),
        ),
      );

  Widget _sinceServerSave() => Text(
        _sinceServerSaveValue,
        maxLines: 1,
        textAlign: TextAlign.right,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: AppTypography.caption,
          height: 22 / 11,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          color: context.colors.textSecondary,
        ),
      );

  String get _sinceServerSaveValue {
    final DateTime tibiaNow = DT.tibia.now();
    final String hours = tibiaNow.hour.toString().padLeft(2, '0');
    final String minutes = tibiaNow.minute.toString().padLeft(2, '0');
    return '${hours}h${minutes}m since last server save';
  }
}
