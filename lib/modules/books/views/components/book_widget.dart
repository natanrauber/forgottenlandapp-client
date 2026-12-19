import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../controllers/books_controller.dart';

class BookWidget extends StatefulWidget {
  const BookWidget(this.book);

  final Book book;

  @override
  State<BookWidget> createState() => _BookWidgetState();
}

class _BookWidgetState extends State<BookWidget> {
  bool expandedView = false;

  BooksController booksCtrl = Get.find<BooksController>();

  @override
  Widget build(BuildContext context) => Container(
        decoration: _decoration(context),
        child: expandedView ? _expandedBody() : _collapsedBody(),
      );

  Widget _collapsedBody() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          if (_descriptionText != null) ...<Widget>[
            _divider(margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md)),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: _description(),
            ),
          ],
        ],
      );

  Widget _expandedBody() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(),
          _divider(margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md)),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_authorText != null) _author(),
                if (_authorText != null) _divider(margin: const EdgeInsets.symmetric(vertical: AppSpacing.md)),
                _text(),
                _divider(margin: const EdgeInsets.symmetric(vertical: AppSpacing.md)),
                _locations(),
              ],
            ),
          ),
        ],
      );

  BoxDecoration _decoration(BuildContext context) => BoxDecoration(
        color: context.colors.bgPaper,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: context.colors.bgPaper),
      );

  Widget _header() => ClickableContainer(
        onTap: _toggleView,
        padding: EdgeInsets.all(AppSpacing.md),
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        child: Row(
          children: <Widget>[
            _sprites(),
            const SizedBox(width: AppSpacing.compact),
            Expanded(child: _name()),
            const SizedBox(width: AppSpacing.compact),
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
        style: const TextStyle(
          color: AppColors.primary,
        ),
        textAlign: TextAlign.left,
      );
    }

    return Text(
      widget.book.name ?? '',
      style: const TextStyle(
        color: AppColors.primary,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _author() => BetterText(
        _authorText ?? '',
        style: TextStyle(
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
    result = result.replaceAll(filter, '<primary>$filter<primary>');
    result = result.replaceAll(filter.toLowerCase(), '<primary>${filter.toLowerCase()}<primary>');
    result = result.replaceAll(filter.toUpperCase(), '<primary>${filter.toUpperCase()}<primary>');
    result = result.replaceAll(
      filter.substring(0, 1).toUpperCase() + filter.substring(1).toLowerCase(),
      '<primary>${filter.substring(0, 1).toUpperCase() + filter.substring(1).toLowerCase()}<primary>',
    );
    result = result.replaceAll('<primary><primary>', '<primary>');
    return result;
  }

  Widget _divider({EdgeInsetsGeometry? margin}) => Container(
        margin: margin,
        child: Divider(height: 1, color: context.colors.bgDefault),
      );

  Widget _text() => BetterText(
        _resultText,
        style: TextStyle(
          color: context.colors.textSecondary,
        ),
        textAlign: TextAlign.left,
      );

  String get _resultText {
    final String filter = booksCtrl.searchController.text;
    String result = widget.book.text ?? '';
    if (filter.isEmpty) return result;
    if (widget.book.text == null) return result;
    result = result.replaceAll(filter, '<primary>$filter<primary>');
    result = result.replaceAll(filter.toLowerCase(), '<primary>${filter.toLowerCase()}<primary>');
    result = result.replaceAll(filter.toUpperCase(), '<primary>${filter.toUpperCase()}<primary>');
    result = result.replaceAll(
      filter.substring(0, 1).toUpperCase() + filter.substring(1).toLowerCase(),
      '<primary>${filter.substring(0, 1).toUpperCase() + filter.substring(1).toLowerCase()}<primary>',
    );
    result = result.replaceAll('<primary><primary>', '<primary>');
    return result;
  }

  Widget _locations() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SelectableText(
            'Locations:',
            style: TextStyle(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.compact),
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
                    color: context.colors.textSecondary,
                  ),
                ),
                Expanded(
                  child: SelectableText(
                    '${widget.book.locations[i].area ?? ''}: ${widget.book.locations[i].subArea ?? ''}',
                    style: TextStyle(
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
        height: 32,
        width: 32,
        alignment: Alignment.center,
        color: context.colors.bgPaper,
        hoverColor: context.colors.bgHover,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        child: Icon(
          expandedView ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
          size: AppIconSize.lg,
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
              margin: const EdgeInsets.only(right: AppSpacing.compact),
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
