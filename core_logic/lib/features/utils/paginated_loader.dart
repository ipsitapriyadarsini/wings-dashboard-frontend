import 'package:flutter/widgets.dart';

class PageResult<T> {
  final List<T> items;

  final int total;

  const PageResult({required this.items, required this.total});
}

/// Infinite scrolling for any list or table: loads the next page when the
/// attached [ScrollController] gets within [threshold] of the end.

class PaginatedLoader<T> extends ChangeNotifier {
  /// Fetches the 0-based [page]; returns null when the request failed.
  final Future<PageResult<T>?> Function(int page) fetch;

  /// Start loading the next page when this close to the end of the scroll.
  final double threshold;

  PaginatedLoader({required this.fetch, this.threshold = 300});

  final List<T> _items = [];
  ScrollController? _controller;
  int _nextPage = 0;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _failed = false;
  bool _disposed = false;

  /// Bumped on [reset], so a response for the old query that arrives late is
  /// dropped instead of mixed into the new list.
  int _generation = 0;

  List<T> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;

  /// Whether the last request failed.
  bool get failed => _failed;

  void attach(ScrollController controller) {
    _controller?.removeListener(_onScroll);
    _controller = controller..addListener(_onScroll);
  }

  void _onScroll() {
    if (_isNearEnd) loadNext();
  }

  bool get _isNearEnd =>
      _controller != null &&
      _controller!.hasClients &&
      _controller!.position.extentAfter < threshold;

  /// Clears the list and loads the first page again.
  void reset() {
    _generation++;
    _items.clear();
    _nextPage = 0;
    _hasMore = true;
    _isLoading = false;
    _failed = false;
    notifyListeners();
    loadNext();
  }

  /// Asks again for the page whose request failed; the loaded items stay.
  void retry() {
    if (!_failed) return;
    _failed = false;
    _hasMore = true;
    loadNext();
  }

  Future<void> loadNext() async {
    if (_isLoading || !_hasMore) return;

    final generation = _generation;
    _isLoading = true;
    notifyListeners();

    final page = await fetch(_nextPage);
    if (_disposed || generation != _generation) return;

    _isLoading = false;
    if (page == null) {
      _failed = true;
      _hasMore = false;
    } else {
      _items.addAll(page.items);
      _nextPage++;
      _hasMore = _items.length < page.total && page.items.isNotEmpty;
    }
    notifyListeners();

    // A short list may not fill the screen, so no scroll would ever ask for
    // more; check again once the new items are laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && _isNearEnd) loadNext();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.removeListener(_onScroll);
    super.dispose();
  }
}
