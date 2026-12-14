import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../../main.dart' show appVersion;

class CardAppInfo extends StatelessWidget {
  const CardAppInfo({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.maxFinite,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.colors.bgPaper,
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
          border: Border.all(color: context.colors.separator),
        ),
        child: Column(
          children: <Widget>[
            SelectableText(
              'Forgotten Land App \u00a9 2021 - ${DT.tibia.now().year} '
              '(v$appVersion)\nThe game Tibia and some images contained '
              'on this website are property of CipSoft GmbH.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.body,
                height: 18 / 13,
                color: context.colors.textSecondary,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                _link(
                  context,
                  label: 'Tibia.com',
                  analyticsLabel: 'footer_tibia',
                  url: 'https://www.tibia.com/',
                ),
                _link(
                  context,
                  label: 'CipSoft',
                  analyticsLabel: 'footer_cipsoft',
                  url: 'https://www.cipsoft.com/',
                ),
              ],
            ),
          ],
        ),
      );

  Widget _link(
    BuildContext context, {
    required String label,
    required String analyticsLabel,
    required String url,
  }) =>
      Semantics(
        button: true,
        label: label,
        child: TextButton(
          onPressed: () {
            DsAnalytics.log('tap',
                component: 'footer_link', label: analyticsLabel);
            launchUrlString(url);
          },
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            foregroundColor: context.colors.link,
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: AppTypography.body,
              height: 18 / 13,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      );
}
