import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../../../utils/utils.dart';
import '../../controllers/books_controller.dart';

class BookWidget extends StatefulWidget {
  const BookWidget(this.book, {this.index = 0, this.itemCount = 1});

  final Book book;

  /// Position in the grouped list, for first/last corner radius.
  final int index;
  final int itemCount;

  @override
  State<BookWidget> createState() => _BookWidgetState();
}

class _BookWidgetState extends State<BookWidget> {
  bool expandedView = false;

  BooksController booksCtrl = Get.find<BooksController>();

  @override
  bool get _isFirst => widget.index == 0;
  bool get _isLast => widget.index == widget.itemCount - 1;

  // Grouped row shell owns bgPaper/radius/separator; the header keeps
  // its own tap target so expanded text stays selectable.
  Widget build(BuildContext context) => GroupedListRow(
        isFirst: _isFirst,
        isLast: _isLast,
        padding: EdgeInsets.zero,
        child: expandedView ? _expandedBody() : _collapsedBody(),
      );

  Widget _collapsedBody() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          if (_descriptionText != null) ...<Widget>[
            _divider(margin: const EdgeInsets.symmetric(horizontal: 12)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: _description(),
            ),
          ],
        ],
      );

  Widget _expandedBody() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          _divider(margin: const EdgeInsets.symmetric(horizontal: 12)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_authorText != null) _author(),
                if (_authorText != null) _divider(margin: const EdgeInsets.symmetric(vertical: 12)),
                _text(),
                _divider(margin: const EdgeInsets.symmetric(vertical: 12)),
                _locations(),
              ],
            ),
          ),
        ],
      );

  Widget _header() => ClickableContainer(
        onTap: _toggleView,
        analyticsLabel: 'book_card_toggle',
        semanticLabel: expandedView ? 'Collapse book' : 'Expand book',
        semanticExpanded: expandedView,
        padding: const EdgeInsets.all(12),
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
            top: _isFirst ? const Radius.circular(AppRadius.iosCard) : Radius.zero,
            bottom: !expandedView && _descriptionText == null && _isLast
                ? const Radius.circular(AppRadius.iosCard)
                : Radius.zero,
          ),
        ),
        child: Row(
          children: <Widget>[
            _sprites(),
            const SizedBox(width: 5),
            Expanded(child: _name()),
            const SizedBox(width: 5),
            _toggleViewButton(),
          ],
        ),
      );

  Widget _sprites() => Container(
        height: 32,
        alignment: Alignment.center,
        child: ListView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.book.sprites.length,
          itemBuilder: (_, int i) => _spriteItemBuilder(
            '${env[EnvVar.pathTibiaArchive]}/images/books/${widget.book.sprites[i]}.png',
          ),
        ),
      );

  Widget _spriteItemBuilder(String src) => _SpriteImage(src);

  Widget _name() {
    if (expandedView) {
      return Text(
        widget.book.name ?? '',
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 16 / 13,
          color: context.colors.textPrimary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.book.name ?? '',
      style: TextStyle(
        fontSize: AppTypography.body,
        height: 32 / 13,
        color: context.colors.textPrimary,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _author() => BetterText(
        _authorText ?? '',
        style: TextStyle(
          fontSize: AppTypography.bodySmall,
          height: 18 / 12,
          color: context.colors.textSecondary,
        ),
        textAlign: TextAlign.left,
      );

  String? get _authorText {
    if (widget.book.author == null) return null;
    if (widget.book.author == '?') return null;
    return 'Author: ${widget.book.author}';
  }

  Widget _description() => BetterText(
        _descriptionText ?? '',
        selectable: false,
        style: TextStyle(
          fontSize: AppTypography.bodySmall,
          height: 18 / 12,
          color: context.colors.textSecondary,
          overflow: TextOverflow.ellipsis,
        ),
        textAlign: TextAlign.left,
        maxLines: 3,
      );

  String? get _descriptionText {
    if (widget.book.description == '?') return null;
    return _resultDescriptionText;
  }

  String get _resultDescriptionText {
    final String filter = booksCtrl.searchController.text;
    String result = widget.book.description ?? '';
    if (filter.isEmpty) return result;
    if (widget.book.text == null) return result;
    return highlightSearchMatches(result, filter);
  }

  Widget _divider({EdgeInsetsGeometry? margin}) => Container(
        margin: margin,
        child: Divider(height: 1, color: context.colors.separator),
      );

  Widget _text() => BetterText(
        _resultText,
        style: TextStyle(
          fontSize: AppTypography.bodySmall,
          height: 18 / 12,
          color: context.colors.textSecondary,
        ),
        textAlign: TextAlign.left,
      );

  String get _resultText {
    final String filter = booksCtrl.searchController.text;
    String result = widget.book.text ?? '';
    if (filter.isEmpty) return result;
    if (widget.book.text == null) return result;
    return highlightSearchMatches(result, filter);
  }

  Widget _locations() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SelectableText(
            'Locations:',
            style: TextStyle(
              fontSize: AppTypography.bodySmall,
              height: 18 / 12,
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 5),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.book.locations.length,
            itemBuilder: (_, int i) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  ' - ',
                  style: TextStyle(
                    fontSize: AppTypography.bodySmall,
                    height: 18 / 12,
                    color: context.colors.textSecondary,
                  ),
                ),
                Expanded(
                  child: SelectableText(
                    '${widget.book.locations[i].area ?? ''}: ${widget.book.locations[i].subArea ?? ''}',
                    style: TextStyle(
                      fontSize: AppTypography.bodySmall,
                      height: 18 / 12,
                      color: context.colors.textSecondary,
                    ),
                    textAlign: TextAlign.left,
                    scrollPhysics: const NeverScrollableScrollPhysics(),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _toggleViewButton() => ClickableContainer(
        onTap: _toggleView,
        analyticsLabel: 'book_card_toggle',
        semanticLabel: expandedView ? 'Collapse book' : 'Expand book',
        semanticExpanded: expandedView,
        height: 44,
        width: 44,
        alignment: Alignment.center,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(
          expandedView ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
          size: 17,
          color: context.colors.textSecondary,
        ),
      );

  void _toggleView() => setState(() => expandedView = !expandedView);
}

/// Loads a book sprite once to measure its natural width, then renders it
/// with [WebImage].
///
/// The sprite used to be resolved inline in [_BookWidgetState._spriteItemBuilder],
/// which attached a new [ImageStreamListener] on every build without ever
/// removing it, leaking one listener per rebuild, and a failed download left
/// the [Completer] pending forever because no error handler was registered.
class _SpriteImage extends StatefulWidget {
  const _SpriteImage(this.src);

  final String src;

  @override
  State<_SpriteImage> createState() => _SpriteImageState();
}

class _SpriteImageState extends State<_SpriteImage> {
  late ImageStream _stream;
  late ImageStreamListener _listener;
  late Future<ui.Image?> _imageFuture;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  void _resolve() {
    final Completer<ui.Image?> completer = Completer<ui.Image?>();
    _listener = ImageStreamListener(
      (ImageInfo info, _) {
        if (!completer.isCompleted) completer.complete(info.image);
      },
      onError: (_, __) {
        if (!completer.isCompleted) completer.complete(null);
      },
    );
    _stream = Image.network(widget.src).image.resolve(ImageConfiguration.empty);
    _stream.addListener(_listener);
    _imageFuture = completer.future;
  }

  @override
  void didUpdateWidget(_SpriteImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.src == widget.src) return;
    _stream.removeListener(_listener);
    setState(_resolve);
  }

  @override
  void dispose() {
    _stream.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ui.Image?>(
        future: _imageFuture,
        builder: (BuildContext context, AsyncSnapshot<ui.Image?> snapshot) {
          if (snapshot.data != null) {
            return Container(
              margin: const EdgeInsets.only(right: 5),
              child: WebImage(
                widget.src,
                fit: BoxFit.none,
                width: snapshot.data?.width.toDouble(),
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
              ),
            );
          }
          return Container(width: 32);
        },
      );
}
