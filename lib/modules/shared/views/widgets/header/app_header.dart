import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../../core/routes.dart';
import '../../../../main/app_controller.dart';
import '../../../../user/controllers/user_controller.dart';
import 'components/account_button.dart';
import 'components/share_button.dart';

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
          Obx(
            () => SizedBox(
              width: 44,
              child: Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: appCtrl.isLightTheme.value,
                  onChanged: appCtrl.setLightTheme,
                  thumbColor: const WidgetStatePropertyAll<Color>(AppColors.primary),
                  trackColor: const WidgetStatePropertyAll<Color>(AppColors.bgDefault),
                  trackOutlineColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
                  thumbIcon: WidgetStateProperty.resolveWith<Icon?>(
                    (Set<WidgetState> states) => Icon(
                      states.contains(WidgetState.selected) ? CupertinoIcons.sun_max_fill : CupertinoIcons.moon_fill,
                      color: AppColors.bgDefault,
                    ),
                  ),
                ),
              ),
            ),
          ),
          ShareButton(
            screenshotCtrl: widget.screenshotCtrl,
          ),
        ],
      );

  Widget _logo() => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _pushHomeScreen,
          child: const SvgImage(
            asset: 'assets/svg/logo.svg',
            height: 60,
          ),
        ),
      );

  void _pushHomeScreen() {
    if (ModalRoute.of(context)?.settings.name != Routes.home.name) Get.toNamed<dynamic>(Routes.home.name);
  }
}
