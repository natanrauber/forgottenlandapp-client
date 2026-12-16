import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';

/// Shared list-page pieces (events / highscores / online) so the three
/// pages cannot drift apart: loading, reload footer, filter buttons.
class PageLoading extends StatelessWidget {
  const PageLoading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
        child: SizedBox(
            height: 100, width: 100, child: Center(child: LoadingIndicator())),
      );
}

class PageReloadButton extends StatelessWidget {
  const PageReloadButton({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Reload',
        constraints: const BoxConstraints(minWidth: 100, minHeight: 100),
        onPressed: onPressed,
        icon:
            Icon(Icons.refresh, size: 40, color: context.colors.textSecondary),
      );
}

class FilterActionButton extends StatelessWidget {
  const FilterActionButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.width,
    required this.isLoading,
    this.analyticsLabel,
  });
  final String label;
  final VoidCallback? onTap;
  final double width;
  final bool isLoading;
  final String? analyticsLabel;
  @override
  Widget build(BuildContext context) => ClickableContainer(
        onTap: onTap,
        semanticLabel: label,
        analyticsLabel: analyticsLabel,
        height: 48,
        constraints: BoxConstraints(minWidth: width),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.iosCard),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isLoading
                ? context.colors.textSecondary
                : context.colors.primary,
          ),
        ),
      );
}
