import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/network_status.dart';

/// One page of a list on the server. Only a copy has a date.
typedef PageOf<T> = ({List<T> items, bool hasMore, DateTime? savedAt});

/// The part of a list on the server that was read so far.
class Paged<T> {
  const Paged({
    required this.items,
    required this.hasMore,
    this.nextPage = 2,
    this.moreFailure,
    this.savedAt,
  });

  const Paged.empty() : this(items: const [], hasMore: false);

  final List<T> items;
  final bool hasMore;
  final int nextPage;

  /// Why the next page is missing.
  final ApiFailure? moreFailure;

  /// When the server gave this list, if it cannot be reached now.
  final DateTime? savedAt;

  Paged<T> withItems(List<T> items) => Paged(
    items: items,
    hasMore: hasMore,
    nextPage: nextPage,
    moreFailure: moreFailure,
    savedAt: savedAt,
  );
}

/// Reads a list page by page.
abstract class PagedNotifier<T> extends AsyncNotifier<Paged<T>> {
  var _isReadingMore = false;

  /// The first [page] is 1. Throws an [ApiFailure].
  Future<PageOf<T>> readPage(int page);

  String idOf(T item);

  /// Reads the first page. Call it from [build]: when the network comes back,
  /// a list that is missing or old is read again.
  Future<Paged<T>> readFirst() async {
    ref.listen(networkStatusProvider, (_, hasNetwork) {
      final isOld = state.hasError || state.value?.savedAt != null;
      if (hasNetwork && isOld) ref.invalidateSelf();
    });
    final page = await readPage(1);
    return Paged(
      items: page.items,
      hasMore: page.hasMore,
      savedAt: page.savedAt,
    );
  }

  /// Adds the next page.
  Future<void> readMore() async {
    final list = state.value;
    if (list == null || !list.hasMore || _isReadingMore) return;
    _isReadingMore = true;
    Paged<T> longer;
    try {
      final page = await readPage(list.nextPage);
      // A new item moves the others one place down, so the last one of a page
      // can come again at the top of the next.
      final known = {for (final item in list.items) idOf(item)};
      longer = Paged(
        items: [
          ...list.items,
          for (final item in page.items)
            if (!known.contains(idOf(item))) item,
        ],
        hasMore: page.hasMore,
        nextPage: list.nextPage + 1,
      );
    } on NotFoundFailure {
      // The list has become shorter meanwhile.
      longer = Paged(items: list.items, hasMore: false);
    } on ApiFailure catch (failure) {
      longer = Paged(
        items: list.items,
        hasMore: true,
        nextPage: list.nextPage,
        moreFailure: failure,
      );
    } finally {
      _isReadingMore = false;
    }
    // The list may have been read again meanwhile.
    if (ref.mounted && identical(state.value, list)) state = AsyncData(longer);
  }
}
