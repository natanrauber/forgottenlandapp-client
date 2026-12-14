import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

import '../../../../../../core/theme_preference.dart';

/// Theme toggle on the solid yellow brand bar: cycles
/// system -> light -> dark, persisted via [ThemePreference].
/// 44pt target, single semantics/tooltip label naming the current
/// mode and what a tap switches to, onBrand foreground both modes.
class ThemeButton extends StatelessWidget {
  const ThemeButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemePreference.mode,
        builder: (BuildContext context, ThemeMode mode, Widget? child) {
          final String label = 'Theme: ${ThemePreference.currentLabel}. '
              'Tap to switch to ${ThemePreference.nextLabel}';
          return Semantics(
            container: true,
            button: true,
            label: label,
            onTap: _cycle,
            child: ExcludeSemantics(
              child: IconButton(
                tooltip: label,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                focusColor: context.colors.onBrand.withValues(alpha: 0.18),
                hoverColor: context.colors.onBrand.withValues(alpha: 0.08),
                onPressed: _cycle,
                icon: Icon(
                  _iconFor(mode),
                  color: context.colors.onBrand,
                ),
              ),
            ),
          );
        },
      );

  Future<void> _cycle() async {
    final ThemeMode value = await ThemePreference.cycle();
    DsAnalytics.log(
      'tap',
      component: 'header_button',
      label: ThemePreference.analyticsLabelFor(value),
    );
  }

  IconData _iconFor(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto,
        ThemeMode.light => Icons.light_mode,
        ThemeMode.dark => Icons.dark_mode,
      };
}
