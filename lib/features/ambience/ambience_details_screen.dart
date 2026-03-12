import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/ambience.dart';
import '../../data/repositories/ambience_repository.dart';
import '../../shared/widgets/mini_player.dart';

class AmbienceDetailsScreen extends ConsumerWidget {
  final String id;

  const AmbienceDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ambiencesAsync = ref.watch(ambiencesProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: ambiencesAsync.when(
        data: (ambiences) {
          final ambience = ambiences.firstWhere((a) => a.id == id,
              orElse: () => Ambience(
                  id: '',
                  title: 'Not Found',
                  tag: '',
                  durationSeconds: 0,
                  description: '',
                  chips: [],
                  heroImage: '',
                  audioFile: ''));

          if (ambience.id.isEmpty) {
            return const Center(child: Text('Ambience not found'));
          }

          final minutes = ambience.durationSeconds ~/ 60;
          final seconds = ambience.durationSeconds % 60;
          final durationText =
              seconds > 0 ? '$minutes min $seconds sec' : '$minutes min';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Image
              Hero(
                tag: 'hero_${ambience.id}',
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.4,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withOpacity(0.2), // Placeholder background
                    image: DecorationImage(
                      image: AssetImage(ambience.heroImage),
                      fit: BoxFit.cover,
                      onError: (exception, stackTrace) {
                        // Handle missing asset
                      },
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.transparent,
                          theme.scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ambience.title,
                        style: theme.textTheme.displayLarge,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              ambience.tag,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(Icons.timer_outlined,
                              size: 18, color: theme.textTheme.bodyMedium?.color),
                          const SizedBox(width: 6),
                          Text(
                            durationText,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        ambience.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      Text(
                        'Sensory Recipe',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: ambience.chips.map((chip) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.primaryColor.withOpacity(0.1),
                              ),
                            ),
                            child: Text(
                              chip,
                              style: theme.textTheme.bodyMedium,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
              
              // Start Session Button
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to player screen
                    context.push('/player/${ambience.id}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: theme.colorScheme.surface,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start Session',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16), // Bottom padding
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
