import 'package:flutter/material.dart';
import '../../../highscores/controllers/highscores_controller.dart';
import '../../controllers/home_controller.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

class SponsorCard extends StatefulWidget {
  @override
  State<SponsorCard> createState() => _SponsorCardState();
}

class _SponsorCardState extends State<SponsorCard> {
  final HighscoresController highscoresCtrl = Get.find<HighscoresController>();
  final HomeController homeCtrl = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _title(),
          const SizedBox(height: 3),
          _body(),
        ],
      );

  Widget _title() => const SectionHeader(
        title: 'Sponsor',
        selectable: true,
      );

  Widget _body() => ClickableContainer(
        semanticLabel: 'Sponsor on Instagram',
        analyticsLabel: 'home_sponsor_instagram',
        onTap: () => launchUrlString(
          'https://www.instagram.com/merighitintas',
          mode: LaunchMode.externalApplication,
        ),
        height: 143,
        padding: const EdgeInsets.all(1),
        color: context.colors.bgHover,
        hoverColor: context.colors.bgHover,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
          border: Border.all(color: context.colors.surfaceBorder),
          boxShadow: context.colors.cardShadow,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            image: const DecorationImage(
              image: AssetImage(
                'assets/images/sponsor/sponsor.png',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
}
