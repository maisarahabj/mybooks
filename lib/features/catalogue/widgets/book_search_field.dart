import 'package:flutter/material.dart';

import '../model/book_model.dart';
import 'catalogue_search_bar.dart';

/// Search field with an anchored result dropdown.
///
/// TapRegion makes the dropdown disappear when the user taps anywhere outside
/// the search field or its results.
class BookSearchField extends StatefulWidget {
  const BookSearchField({
    required this.controller,
    required this.focusNode,
    required this.results,
    required this.isSearching,
    required this.onChanged,
    required this.onBookSelected,
    required this.onDismissed,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<BookModel> results;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final ValueChanged<BookModel> onBookSelected;
  final VoidCallback onDismissed;

  @override
  State<BookSearchField> createState() => _BookSearchFieldState();
}

class _BookSearchFieldState extends State<BookSearchField> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  final Object _tapRegionGroup = Object();

  OverlayEntry? _overlayEntry;

  bool get _shouldShowDropdown {
    final bool hasQuery = widget.controller.text.trim().length >= 2;
    return widget.focusNode.hasFocus &&
        hasQuery &&
        (widget.isSearching || widget.results.isNotEmpty);
  }

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant BookSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChanged);
      widget.focusNode.addListener(_handleFocusChanged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncOverlay();
    });
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChanged);
    _removeOverlay();
    super.dispose();
  }

  void _handleFocusChanged() {
    _syncOverlay();
  }

  void _syncOverlay() {
    if (_shouldShowDropdown) {
      if (_overlayEntry == null) {
        _overlayEntry = OverlayEntry(builder: _buildOverlay);
        Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
      } else {
        _overlayEntry!.markNeedsBuild();
      }
      return;
    }

    _removeOverlay();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _dismiss() {
    widget.focusNode.unfocus();
    _removeOverlay();
    widget.onDismissed();
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final RenderBox? box =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final double width = box?.size.width ?? 300;

    return CompositedTransformFollower(
      link: _layerLink,
      showWhenUnlinked: false,
      offset: const Offset(0, 54),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: TapRegion(
            groupId: _tapRegionGroup,
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 280),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: widget.isSearching && widget.results.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        shrinkWrap: true,
                        itemCount: widget.results.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final BookModel book = widget.results[index];

                          return ListTile(
                            dense: true,
                            title: Text(
                              book.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Raleway',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF65583B),
                              ),
                            ),
                            subtitle: Text(
                              book.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Raleway',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF9A9A9A),
                              ),
                            ),
                            onTap: () {
                              _removeOverlay();
                              widget.onBookSelected(book);
                            },
                          );
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      groupId: _tapRegionGroup,
      onTapOutside: (_) => _dismiss(),
      child: CompositedTransformTarget(
        key: _fieldKey,
        link: _layerLink,
        child: CatalogueSearchBar(
          controller: widget.controller,
          focusNode: widget.focusNode,
          hintText: 'Search titles, authors, ISBN...',
          onChanged: (String value) {
            widget.onChanged(value);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _syncOverlay();
            });
          },
        ),
      ),
    );
  }
}
