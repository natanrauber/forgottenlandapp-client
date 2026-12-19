import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'components/card_app_info.dart';
import 'components/card_donate.dart';

class AppFooter extends AppBar {
  @override
  State<AppFooter> createState() => _AppFooterState();
}

class _AppFooterState extends State<AppFooter> {
  @override
  Widget build(BuildContext context) => const Column(
        children: <Widget>[
          SizedBox(height: AppSpacing.xl),
          CardDonate(),
          SizedBox(height: AppSpacing.xl),
          CardAppInfo(),
          SizedBox(height: AppSpacing.xl),
        ],
      );
}
