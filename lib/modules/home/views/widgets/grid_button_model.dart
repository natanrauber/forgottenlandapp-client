import 'package:flutter/widgets.dart';

class GridButtonModel {
  GridButtonModel({
    required this.enabled,
    required this.name,
    required this.icon,
    required this.iconColor,
    this.shortName,
    this.onTap,
  });

  final bool enabled;
  final String name;
  final String? shortName;
  final IconData icon;

  /// iOS Settings-style tile fill for [icon] (FeatureIconColors).
  /// Same color in the home grid and the sidebar menu, both themes.
  final Color iconColor;
  dynamic Function()? onTap;
}
