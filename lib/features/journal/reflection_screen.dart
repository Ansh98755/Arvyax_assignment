import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/journal_entry.dart';
import '../../data/repositories/ambience_repository.dart';
import '../../data/repositories/journal_repository.dart';

class ReflectionScreen extends ConsumerStatefulWidget {
  final String ambienceId;

  const ReflectionScreen({super.key, required this.ambienceId});

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  final _textController = TextEditingController();
  String? _selectedMood;

  final List<Map<String, dynamic>> _moods = [
    {'label': 'Calm', 'icon': Icons.spa_outlined},
    {'label': 'Grounded', 'icon': Icons.nature_people_outlined},
    {'label': 'Energized', 'icon': Icons.bolt_outlined},
    {'label': 'Sleepy', 'icon': Icons.nights_stay_outlined},
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _saveReflection(String ambienceTitle) {
    if (_textController.text.trim().isEmpty || _selectedMood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter text and select a mood')),
      );
      return;
    }

    final entry = JournalEntry(
      id: const Uuid().v4(),
      date: DateTime.now(),
      ambienceId: widget.ambienceId,
      ambienceTitle: ambienceTitle,
      mood: _selectedMood!,
      text: _textController.text.trim(),
    );

    ref.read(journalEntriesProvider.notifier).addEntry(entry);
    
    // Once saved, go to home or history
    context.go('/history');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ambiencesAsync = ref.watch(ambiencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reflection'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'), // Close goes home
        ),
      ),
      body: SafeArea(
        child: ambiencesAsync.when(
          data: (ambiences) {
            final ambience = ambiences.firstWhere(
              (a) => a.id == widget.ambienceId,
              orElse: () => null as dynamic,
            );

            if (ambience == null) {
              return const Center(child: Text('Ambience not found.'));
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'What is gently present with you right now?',
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 28,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Mood Selector
                  Text(
                    'How are you feeling?',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _moods.map((mood) {
                      final isSelected = _selectedMood == mood['label'];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedMood = mood['label'];
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? theme.primaryColor : theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? theme.primaryColor : theme.primaryColor.withOpacity(0.1),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                mood['icon'],
                                size: 20,
                                color: isSelected ? theme.colorScheme.surface : theme.primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                mood['label'],
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isSelected ? theme.colorScheme.surface : theme.textTheme.bodyMedium?.color,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  // Text Input
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.primaryColor.withOpacity(0.1)),
                    ),
                    child: TextField(
                      controller: _textController,
                      maxLines: 8,
                      minLines: 5,
                      textInputAction: TextInputAction.done,
                      style: theme.textTheme.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'Type your thoughts here...',
                        hintStyle: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5)),
                        contentPadding: const EdgeInsets.all(16),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 48),

                  ElevatedButton(
                    onPressed: () => _saveReflection(ambience.title),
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
                      'Save Reflection',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}
