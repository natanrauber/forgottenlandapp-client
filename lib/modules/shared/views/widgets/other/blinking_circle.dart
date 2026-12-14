import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:forgottenlandapp_designsystem/designsystem.dart';
import '../../../../main/app_controller.dart';

/// Client wrapper around the design system's [LiveDot]: keeps the
/// app-state rule (static while the app is loading, pulsing otherwise)
/// in the client; rendering/animation live in the DS. Visuals unchanged.
class BlinkingCircle extends StatelessWidget {
  const BlinkingCircle({
    super.key,
    this.size = 10,
    this.color,
  });

  final double size;
  /// Null = DS LiveDot themed success token.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppController appCtrl = Get.find<AppController>();
    return Obx(
      () => LiveDot(
        size: size,
        color: color,
        animated: !appCtrl.isLoading.value,
      ),
    );
  }
}
