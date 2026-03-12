import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'home_controller.dart';
import '../../shared/widgets/ambience_card.dart';
import '../../shared/widgets/filter_chip_list.dart';
import '../../shared/widgets/mini_player.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ambiencesAsync = ref.watch(filteredAmbiencesProvider);
    final filters = ref.watch(homeStateProvider);
    final filtersNotifier = ref.read(homeStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ArvyaX'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/history'),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: filtersNotifier.updateSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search ambiences...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            
            // Filter Chips
            FilterChipList(
              tags: const ['Focus', 'Calm', 'Sleep', 'Reset'],
              selectedTag: filters.selectedTag,
              onTagSelected: filtersNotifier.toggleTag,
            ),
            
            const SizedBox(height: 16),

            // Ambiences List / Empty State
            Expanded(
              child: ambiencesAsync.when(
                data: (ambiences) {
                  if (ambiences.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: theme.textTheme.bodyMedium?.color),
                          const SizedBox(height: 16),
                          Text(
                            'No ambiences found',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: filtersNotifier.clearFilters,
                            child: const Text('Clear Filters'),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: ambiences.length,
                    itemBuilder: (context, index) {
                      final ambience = ambiences[index];
                      return AmbienceCard(
                        ambience: ambience,
                        onTap: () => context.push('/details/${ambience.id}'),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Error: $error')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
