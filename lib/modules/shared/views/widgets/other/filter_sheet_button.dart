import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

/// Narrow-screen "more filters" button (Phase D): opens the secondary
/// filters (BattlEye/location/PvP/world type) in a solid bottom sheet
/// instead of relying only on the horizontally scrolling dropdown row,
/// where they are easy to miss. The dropdowns stay in the row too —
/// the sheet is a second, full-width presentation of the same controls
/// and state, so behavior and data are unchanged.
///
/// Callers render it only under [AppBreakpoints.compact]. A dot marks
/// active secondary filters, and the semantics label says so (color is
/// never the only signal).
class FilterSheetButton extends StatelessWidget {
  const FilterSheetButton({
    super.key,
    required this.title,
    required this.analyticsLabel,
    required this.sheetBuilder,
    this.hasActiveFilters = false,
  });

  /// Sheet title, e.g. "Highscores filters".
  final String title;

  /// Analytics label for the sheet open event (snake_case).
  final String analyticsLabel;

  /// Builds the sheet content (the filter dropdowns, full width).
  /// Wrap it in Obx so selections update inside the open sheet.
  final Widget Function(BuildContext context) sheetBuilder;

  final bool hasActiveFilters;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'More filters',
        child: Semantics(
          container: true,
          button: true,
          label: hasActiveFilters
              ? 'More filters, filters active'
              : 'More filters',
          onTap: () => _open(context),
          child: ExcludeSemantics(
            child: InkWell(
              onTap: () => _open(context),
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.tune,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    if (hasActiveFilters)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Future<void> _open(BuildContext context) => showAppSheet(
        context,
        title: title,
        analyticsLabel: analyticsLabel,
        child: sheetBuilder(context),
      );
}
