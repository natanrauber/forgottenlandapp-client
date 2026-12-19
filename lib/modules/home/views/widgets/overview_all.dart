import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';

import 'widgets.dart';

class OverviewAll extends StatefulWidget {
  const OverviewAll({super.key});

  @override
  State<OverviewAll> createState() => _OverviewAllState();
}

class _OverviewAllState extends State<OverviewAll> {
  Timer? _sinceSaveTimer;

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
          padding: EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: context.colors.bgDefault,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            children: <Widget>[
              _sinceServerSave(),
              const SizedBox(height: AppSpacing.md),
              OverviewExpgain(),
              const SizedBox(height: AppSpacing.md),
              OverviewOnlinetime(),
              const SizedBox(height: AppSpacing.md),
              OverviewEvents(),
              const SizedBox(height: AppSpacing.md),
              OverviewRookmaster(),
              const SizedBox(height: AppSpacing.md),
              OverviewExperience(),
              const SizedBox(height: AppSpacing.md),
              OverviewOnline(),
            ],
          ),
        ),
      );

  Widget _sinceServerSave() => Container(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.colors.bgPaper,
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          _sinceServerSaveValue,
          maxLines: 1,
          textAlign: TextAlign.right,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 22 / 11,
            color: context.colors.textSecondary.withValues(alpha: 0.8),
          ),
        ),
      );

  String get _sinceServerSaveValue {
    final DateTime tibiaNow = DT.tibia.now();
    final String hours = tibiaNow.hour.toString().padLeft(2, '0');
    final String minutes = tibiaNow.minute.toString().padLeft(2, '0');
    return '${hours}h${minutes}m since last server save.';
  }
}
