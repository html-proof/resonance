import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../domain/entities/music.dart';
import '../../domain/usecases/catalog_usecases.dart';

/// One search call. Records compare by value, so identical requests share
/// a cached result.
@immutable
class SearchRequest {
  const SearchRequest(this.query, this.type, this.limit);

  final String query;
  final SearchType type;
  final int limit;

  @override
  bool operator ==(Object other) =>
      other is SearchRequest &&
      other.query == query &&
      other.type == type &&
      other.limit == limit;

  @override
  int get hashCode => Object.hash(query, type, limit);
}

/// Results for a request. Kept briefly after the screen stops listening so
/// switching tabs back and forth does not refetch.
final searchResultsProvider = FutureProvider.autoDispose
    .family<SearchResults, SearchRequest>((ref, request) async {
      final link = ref.keepAlive();
      Timer? expiry;
      ref
        ..onCancel(() => expiry = Timer(const Duration(minutes: 2), link.close))
        ..onResume(() => expiry?.cancel())
        ..onDispose(() => expiry?.cancel());
      return ref
          .watch(catalogRepositoryProvider)
          .search(request.query, type: request.type, limit: request.limit);
    });

/// Recent searches, newest first, stored on this device only.
class SearchHistoryController extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(preferencesProvider).searchHistory;

  Future<void> add(String query) async {
    final normalized = normalizeSearchQuery(query);
    if (normalized == null) return;
    state = pushSearchHistory(
      state,
      normalized,
      max: AppConstants.maxSearchHistory,
    );
    await ref.read(preferencesProvider).setSearchHistory(state);
  }

  Future<void> remove(String query) async {
    state = state.where((q) => q != query).toList(growable: false);
    await ref.read(preferencesProvider).setSearchHistory(state);
  }

  Future<void> clear() async {
    state = const [];
    await ref.read(preferencesProvider).setSearchHistory(const []);
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryController, List<String>>(
      SearchHistoryController.new,
    );
