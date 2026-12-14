import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';

import '../../../../../../core/routes.dart';
import '../../../../../character/controllers/character_controller.dart';

class CardDonate extends StatefulWidget {
  const CardDonate({super.key});

  @override
  State<CardDonate> createState() => _CardDonateState();
}

class _CardDonateState extends State<CardDonate> {
  final CharacterController characterCtrl = Get.find<CharacterController>();

  bool expanded = false;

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
              expanded
                  ? 'Please consider supporting us. You can do this by '
                      'donating Tibia Coins to the character Awaken. Any '
                      'donation is appreciated and will be put toward the '
                      'costs of maintaining our website. Your character '
                      'will also display a supporter badge on our website. '
                      'Thank you!'
                  : 'Please consider supporting us.',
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
                if (expanded)
                  _link(
                    label: 'Awaken',
                    analyticsLabel: 'footer_donate_awaken',
                    onPressed: _pushCharacterPage,
                  ),
                _link(
                  label: expanded ? 'See less' : 'See more',
                  analyticsLabel: expanded
                      ? 'footer_donate_see_less'
                      : 'footer_donate_see_more',
                  onPressed: () => setState(() => expanded = !expanded),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _link({
    required String label,
    required String analyticsLabel,
    required VoidCallback onPressed,
  }) =>
      Semantics(
        button: true,
        label: label,
        child: TextButton(
          onPressed: () {
            DsAnalytics.log('tap',
                component: 'footer_link', label: analyticsLabel);
            onPressed();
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

  Future<void> _pushCharacterPage() async {
    characterCtrl.searchCtrl.text = 'Awaken';
    Get.toNamed<dynamic>(Routes.character.name);
    characterCtrl.searchCharacter();
  }
}
