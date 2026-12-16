import 'dart:async';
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

/// Search-only top filter bar (books / npcs / creatures) in the DS
/// [FilterBar] shell, same as highscores/online. Debounces typing like
/// the library pages did inline; [header] sits above the search field
/// (creatures category selector).
class SearchFilterBar extends StatefulWidget {
  const SearchFilterBar({
    super.key,
    required this.controller,
    required this.loading,
    required this.onSearch,
    this.header,
  });
  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSearch;
  final Widget? header;
  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  Timer? _timer;
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FilterBar(
        useThemedBackground: true,
        header: widget.header,
        below: <Widget>[
          Container(
            height: 53,
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 0),
            child: CustomTextField(
              loading: widget.loading,
              label: 'Search',
              controller: widget.controller,
              onChanged: (_) {
                _timer?.cancel();
                _timer =
                    Timer(const Duration(milliseconds: 250), widget.onSearch);
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      );
}
