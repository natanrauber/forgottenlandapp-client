/// Wraps every case-insensitive occurrence of [filter] in [text] with
/// `<primary>` markers so `BetterText` renders them highlighted.
///
/// The highlighting is applied in a single pass over the original [text].
/// The previous implementation ran one `replaceAll` per case variant, and
/// each pass re-scanned the `<primary>` tags inserted by the previous one:
/// a filter that is a substring of `primary` (for example `rim`) matched
/// inside its own inserted tags, corrupting them, and stray markup leaked
/// into the rendered text.
String highlightSearchMatches(String text, String filter) {
  if (filter.isEmpty) return text;
  final RegExp pattern = RegExp(RegExp.escape(filter), caseSensitive: false);
  return text.replaceAllMapped(
    pattern,
    (Match match) => '<primary>${match[0]}<primary>',
  );
}
