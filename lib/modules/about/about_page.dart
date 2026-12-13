import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

import '../shared/views/widgets/other/app_page.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'about_fl',
        body: Column(
          children: <Widget>[
            Container(
              constraints: const BoxConstraints(maxWidth: 600),
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.bgPaper,
                borderRadius: BorderRadius.circular(AppRadius.iosCard),
                border: Border.all(color: context.colors.separator),
              ),
              child: Column(
                children: <Widget>[
                  Container(
                    height: 200,
                    width: 200,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(AppRadius.iosCard),
                    ),
                    child: Semantics(
                      label: 'Forgotten Land logo',
                      image: true,
                      child: ExcludeSemantics(
                        child: Image.asset(
                          'assets/logo.jpg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: SelectableText(
                      'About Forgotten Land',
                      style: TextStyle(
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _text(
                    context,
                    'We live and fight for a forgotten land, where the first mysteries intrigued the first warriors. In time, many have left us, entering the depths of oblivion forever. Through this union, we forge eternal alliances, where we insert our name in history.',
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _text(BuildContext context, String text) => SelectableText(
        text,
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          color: context.colors.textSecondary,
        ),
        textAlign: TextAlign.justify,
      );
}
