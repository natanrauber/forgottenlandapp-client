import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../main/app_controller.dart';

class ShareButton extends StatefulWidget {
  const ShareButton({
    super.key,
    required this.screenshotCtrl,
  });

  final ScreenshotController? screenshotCtrl;

  @override
  State<ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<ShareButton> {
  final AppController appCtrl = Get.find<AppController>();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: PopupMenuButton<Widget>(
          tooltip: 'Share',
          onOpened: () => DsAnalytics.log('tap',
              component: 'share_menu', label: 'share_menu_open'),
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          color: context.colors.bgPaper,
          icon: Icon(
            Icons.share,
            color: context.colors.onBrand,
          ),
          itemBuilder: (_) => <PopupMenuEntry<Widget>>[
            _copyUrlButton(),
            if (_allowScreenshot) _downloadScreenshotButton(),
            _shareAltButton(),
          ],
        ),
      );

  bool get _allowScreenshot {
    if (widget.screenshotCtrl == null) return false;
    return <TargetPlatform>[TargetPlatform.windows, TargetPlatform.macOS]
        .contains(defaultTargetPlatform);
  }

  PopupMenuItem<Widget> _copyUrlButton() => PopupMenuItem<Widget>(
        onTap: () {
          DsAnalytics.log('tap',
              component: 'share_menu', label: 'share_copy_link');
          appCtrl.copyUrl();
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.link,
                size: 20,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: 10),
              Text(
                'Copy link',
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );

  PopupMenuItem<Widget> _downloadScreenshotButton() => PopupMenuItem<Widget>(
        onTap: () {
          DsAnalytics.log('tap',
              component: 'share_menu', label: 'share_screenshot');
          appCtrl.shareScreenshot(widget.screenshotCtrl!);
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.photo_on_rectangle,
                size: 20,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: 10),
              Text(
                'Screenshot',
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );

  PopupMenuItem<Widget> _shareAltButton() => PopupMenuItem<Widget>(
        onTap: () {
          DsAnalytics.log('tap', component: 'share_menu', label: 'share_via');
          SharePlus.instance.share(ShareParams(uri: Uri.base));
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.share,
                size: 20,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: 10),
              Text(
                'Share via...',
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
}
