import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../../../core/routes.dart';

/// Account action on the solid yellow brand bar: 44pt target,
/// tooltip/semantics label, onBrand foreground in both modes.
class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Account',
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        focusColor: context.colors.onBrand.withValues(alpha: 0.18),
        hoverColor: context.colors.onBrand.withValues(alpha: 0.08),
        onPressed: () {
          DsAnalytics.log('tap',
              component: 'header_button', label: 'header_account');
          if (ModalRoute.of(context)?.settings.name != Routes.login.name) {
            Get.toNamed<dynamic>(Routes.login.name);
          }
        },
        icon: Icon(
          Icons.person,
          color: context.colors.onBrand,
        ),
      );
}
