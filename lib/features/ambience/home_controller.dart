import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/ambience.dart';
import '../../data/repositories/ambience_repository.dart';

// State model for the Home Screen filters
class HomeState {
  final String searchQuery;
  final String? selectedTag;

  HomeState({this.searchQuery = '', this.selectedTag});

  HomeState copyWith({String? searchQuery, String? selectedTag, bool clearTag = false}) {
    return HomeState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTag: clearTag ? null : (selectedTag ?? this.selectedTag),
    );
  }
}

// Notifier for the Home Screen filters
class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    return HomeState();
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleTag(String tag) {
    if (state.selectedTag == tag) {
      state = state.copyWith(clearTag: true);
    } else {
      state = state.copyWith(selectedTag: tag);
    }
  }

  void clearFilters() {
    state = HomeState();
  }
}

final homeStateProvider = NotifierProvider<HomeNotifier, HomeState>(() {
  return HomeNotifier();
});

// Derived provider for filtered ambiences
final filteredAmbiencesProvider = FutureProvider<List<Ambience>>((ref) async {
  final allAmbiences = await ref.watch(ambiencesProvider.future);
  final filters = ref.watch(homeStateProvider);

  return allAmbiences.where((ambience) {
    final matchesSearch = filters.searchQuery.isEmpty ||
        ambience.title.toLowerCase().contains(filters.searchQuery.toLowerCase());
    final matchesTag = filters.selectedTag == null ||
        ambience.tag.toLowerCase() == filters.selectedTag?.toLowerCase();
    return matchesSearch && matchesTag;
  }).toList();
});
