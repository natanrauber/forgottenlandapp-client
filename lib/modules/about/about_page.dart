import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

import '../shared/views/widgets/other/app_page.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'about_fl',
        body: Column(
          children: <Widget>[
            //
            Container(
              constraints: const BoxConstraints(maxWidth: AppBreakpoints.narrow),
              child: Column(
                children: <Widget>[
                  //
                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    height: 200,
                    width: 200,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(AppRadius.panel),
                    ),
                    child: Image.asset(
                      'assets/logo.jpg',
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 30),

                  _text(context,
                    'We live and fight for a forgotten land, where the first mysteries intrigued the first warriors. In time, many have left us, entering the depths of oblivion forever. Through this union, we forge eternal alliances, where we insert our name in history.',
                  ),

                  // const SizedBox(height: 20),

                  // _text(context,
                  //   'The guild was founded on Calmera on Apr 14 2020. It is currently active and always open for applications.',
                  // ),

                  // const SizedBox(height: 50),

                  // _viewOnTibiaWebsiteButton(),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _text(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: SelectableText(
          text,
          style: TextStyle(
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.justify,
        ),
      );

  // Widget _itemBuilder(BuildContext context, int index) => ClickableContainer(
  //       onTap: () {
  //         if (MAP.instagram[LIST.member[index]] != null) {
  //           launchUrlString(
  //             MAP.instagram[LIST.member[index]]!,
  //           );
  //         }
  //       },
  //       width: 120,
  //       child: Image.asset('assets/outfit/${LIST.member[index]}.png'),
  //     );

  // Widget _viewOnTibiaWebsiteButton() => ClickableContainer(
  //       onTap: () => launchUrlString(
  //         'https://www.tibia.com/community/?subtopic=guilds&page=view&GuildName=Forgotten+Land',
  //       ),
  //       padding: const EdgeInsets.all(12),
  //       color: context.colors.bgPaper,
  //       hoverColor: context.colors.bgHover,
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(AppRadius.panel),
  //       ),
  //       child: const Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: <Widget>[
  //           Text(
  //             'View on Tibia.com',
  //             style: TextStyle(
  //               fontSize: 13,
  //               color: AppColors.primary,
  //             ),
  //           ),
  //           Icon(
  //             CupertinoIcons.arrow_up_right_square,
  //             size: AppIconSize.lg,
  //             color: AppColors.primary,
  //           ),
  //         ],
  //       ),
  //     );
}
