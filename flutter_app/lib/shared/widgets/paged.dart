import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'states.dart';

/// Items loaded so far from a paginated endpoint.
@immutable
class PagedItems<T> {
  const PagedItems(
    this.items, {
    required this.hasMore,
    this.loadingMore = false,
    this.error,
    this.total,
  });

  final List<T> items;
  final bool hasMore;
  final bool loadingMore;

  /// Error from the last "load more", shown in the footer.
  final Object? error;
  final int? total;

  PagedItems<T> copyWith({
    List<T>? items,
    bool? hasMore,
    bool? loadingMore,
    Object? error,
    bool clearError = false,
    int? total,
  }) => PagedItems(
    items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    error: clearError ? null : (error ?? this.error),
    total: total ?? this.total,
  );
}

/// One page of results.
typedef PageResult<T> = ({List<T> items, bool hasMore, int? total});

/// Loads page 1 on build and appends pages on [loadMore]. Concurrent calls
/// are ignored so scrolling cannot request the same page twice.
abstract class PagedController<T> extends AsyncNotifier<PagedItems<T>> {
  int _page = 1;

  Future<PageResult<T>> fetchPage(int page);

  @override
  Future<PagedItems<T>> build() async {
    _page = 1;
    final first = await fetchPage(1);
    return PagedItems(first.items, hasMore: first.hasMore, total: first.total);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, clearError: true));
    try {
      final next = await fetchPage(_page + 1);
      if (!ref.mounted) return;
      _page++;
      final latest = state.value ?? current;
      state = AsyncData(
        PagedItems(
          [...latest.items, ...next.items],
          hasMore: next.hasMore && next.items.isNotEmpty,
          total: next.total ?? latest.total,
        ),
      );
    } on Object catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(loadingMore: false, error: error));
    }
  }

  /// Replaces the loaded items (for local edits such as clearing).
  void replaceItems(List<T> items, {bool? hasMore}) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: items, hasMore: hasMore));
  }
}

/// Footer for a paginated list. Building it (it is near the viewport)
/// requests the next page.
class PagedFooter extends StatefulWidget {
  const PagedFooter({super.key, required this.state, required this.onLoadMore});

  final PagedItems<Object?> state;
  final VoidCallback onLoadMore;

  @override
  State<PagedFooter> createState() => _PagedFooterState();
}

class _PagedFooterState extends State<PagedFooter> {
  @override
  void initState() {
    super.initState();
    _maybeLoad();
  }

  @override
  void didUpdateWidget(PagedFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.items.length != widget.state.items.length) {
      _maybeLoad();
    }
  }

  void _maybeLoad() {
    final s = widget.state;
    if (s.hasMore && !s.loadingMore && s.error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onLoadMore();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    if (s.error != null) {
      return ErrorState(
        error: s.error!,
        compact: true,
        onRetry: widget.onLoadMore,
      );
    }
    if (!s.hasMore) return const SizedBox(height: 24);
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Center(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}
