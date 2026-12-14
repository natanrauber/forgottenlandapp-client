import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../../core/routes.dart';
import '../../../../main/app_controller.dart';
import '../../../../user/controllers/user_controller.dart';
import 'components/account_button.dart';
import 'components/share_button.dart';
import 'components/theme_button.dart';

class AppHeader extends AppBar {
  AppHeader({
    this.returnButton = true,
    this.actionButtons,
    this.screenshotCtrl,
  });

  final bool returnButton;
  final List<Widget>? actionButtons;
  final ScreenshotController? screenshotCtrl;

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  final AppController appCtrl = Get.find<AppController>();
  final UserController userCtrl = Get.find<UserController>();

  @override
  Widget build(BuildContext context) => AppBar(
        title: _logo(),
        automaticallyImplyLeading: false,
        leading: const AccountButton(),
        actions: <Widget>[
          const ThemeButton(),
          ShareButton(
            screenshotCtrl: widget.screenshotCtrl,
          ),
        ],
      );

  Widget _logo() => Semantics(
        container: true,
        button: true,
        label: 'Forgotten Land home',
        onTap: _pushHomeScreen,
        child: ExcludeSemantics(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _pushHomeScreen,
              borderRadius: BorderRadius.circular(AppRadius.iosCard),
              focusColor: context.colors.onBrand.withValues(alpha: 0.18),
              hoverColor: context.colors.onBrand.withValues(alpha: 0.08),
              mouseCursor: SystemMouseCursors.click,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: 44, minHeight: 44),
                child: SvgImage(
                  asset: 'assets/svg/logo.svg',
                  height: 60,
                ),
              ),
            ),
          ),
        ),
      );

  void _pushHomeScreen() {
    DsAnalytics.log('tap', component: 'header_button', label: 'header_home');
    if (ModalRoute.of(context)?.settings.name != Routes.home.name)
      Get.toNamed<dynamic>(Routes.home.name);
  }
}
