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
        padding: const EdgeInsets.only(right: AppSpacing.md),
        child: PopupMenuButton<Widget>(
          tooltip: 'Share',
          color: context.colors.bgPaper,
          icon: const Icon(
            CupertinoIcons.share_solid,
            size: AppIconSize.xxl,
            color: AppColors.bgDefault,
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
    return <TargetPlatform>[TargetPlatform.windows, TargetPlatform.macOS].contains(defaultTargetPlatform);
  }

  PopupMenuItem<Widget> _copyUrlButton() => PopupMenuItem<Widget>(
        onTap: appCtrl.copyUrl,
        child: SelectionContainer.disabled(child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.link,
                size: AppIconSize.xl,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: AppSpacing.md),
              Text(
                'Copy link',
                style: TextStyle(
                  fontSize: AppTypography.subtitle,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        )),
      );

  PopupMenuItem<Widget> _downloadScreenshotButton() => PopupMenuItem<Widget>(
        onTap: () => appCtrl.shareScreenshot(widget.screenshotCtrl!),
        child: SelectionContainer.disabled(child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.photo_on_rectangle,
                size: AppIconSize.xl,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: AppSpacing.md),
              Text(
                'Screenshot',
                style: TextStyle(
                  fontSize: AppTypography.subtitle,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        )),
      );

  PopupMenuItem<Widget> _shareAltButton() => PopupMenuItem<Widget>(
        onTap: () => SharePlus.instance.share(ShareParams(uri: Uri.base)),
        child: SelectionContainer.disabled(child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.share,
                size: AppIconSize.xl,
                color: context.colors.textPrimary,
              ),
              SizedBox(width: AppSpacing.md),
              Text(
                'Share via...',
                style: TextStyle(
                  fontSize: AppTypography.subtitle,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        )),
      );
}
