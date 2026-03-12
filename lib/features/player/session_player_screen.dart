import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'player_controller.dart';
import 'breathing_gradient.dart';
import '../../data/models/ambience.dart';
import '../../data/repositories/ambience_repository.dart';

class SessionPlayerScreen extends ConsumerStatefulWidget {
  final String id;

  const SessionPlayerScreen({super.key, required this.id});

  @override
  ConsumerState<SessionPlayerScreen> createState() => _SessionPlayerScreenState();
}

class _SessionPlayerScreenState extends ConsumerState<SessionPlayerScreen> {
  @override
  void initState() {
    super.initState();
    // Start session when screen opens, ensuring we have the ambience data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSession();
    });
  }

  Future<void> _initSession() async {
    final ambiences = await ref.read(ambiencesProvider.future);
    final ambience = ambiences.firstWhere((a) => a.id == widget.id);
    
    final playerState = ref.read(playerProvider);
    // Only start if it's a new session or not currently active
    if (playerState.activeAmbienceId != widget.id || playerState.isCompleted) {
      ref.read(playerProvider.notifier).startSession(
            ambience.id,
            ambience.durationSeconds,
            ambience.audioFile,
          );
    }
  }

  void _showEndSessionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('End Session?'),
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(playerProvider.notifier).stopSession();
                context.go('/reflection/${widget.id}');
              },
              child: Text(
                'End',
                style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ambiencesAsync = ref.watch(ambiencesProvider);
    final playerState = ref.watch(playerProvider);

    // Auto-navigate if session completes
    ref.listen<PlayerState>(playerProvider, (previous, next) {
      if ((previous?.isCompleted == false) && next.isCompleted) {
        context.go('/reflection/${widget.id}');
      }
    });

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            // "If the user exits the player while a session is active: Show a mini-player"
            // So we just pop back.
            context.pop();
          },
        ),
      ),
      body: ambiencesAsync.when(
        data: (ambiences) {
          final ambience = ambiences.firstWhere(
            (a) => a.id == widget.id,
            orElse: () => Ambience(
                id: '',
                title: 'Loading',
                tag: '',
                durationSeconds: 1,
                description: '',
                chips: [],
                heroImage: '',
                audioFile: ''),
          );

          if (ambience.id.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final elapsedSeconds = playerState.totalSeconds > 0 
              ? playerState.totalSeconds - playerState.remainingSeconds 
              : 0;

          final progress = playerState.totalSeconds > 0
              ? elapsedSeconds / playerState.totalSeconds
              : 0.0;

          return Stack(
            children: [
              // Background Animation
              Positioned.fill(
                child: BreathingGradient(
                  isPlaying: playerState.isPlaying,
                  baseColor: theme.primaryColor,
                ),
              ),

              SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),
                    
                    // Title
                    Text(
                      ambience.title,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.primaryColor.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ambience.tag,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.primaryColor.withOpacity(0.8),
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Timer and Seek Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(elapsedSeconds),
                                style: theme.textTheme.bodyMedium,
                              ),
                              Text(
                                _formatDuration(playerState.totalSeconds > 0 
                                    ? playerState.totalSeconds 
                                    : ambience.durationSeconds),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: theme.primaryColor,
                              inactiveTrackColor: theme.primaryColor.withOpacity(0.2),
                              thumbColor: theme.primaryColor,
                              trackHeight: 2.0,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
                            ),
                            child: Slider(
                              value: progress.clamp(0.0, 1.0),
                              onChanged: (value) {
                                ref.read(playerProvider.notifier).seekTo(value);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.surface,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: IconButton(
                            iconSize: 32,
                            color: theme.primaryColor,
                            icon: Icon(
                              playerState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            ),
                            onPressed: () {
                              ref.read(playerProvider.notifier).togglePlayPause();
                            },
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // End Session Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 32.0),
                      child: TextButton(
                        onPressed: () => _showEndSessionDialog(context),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.textTheme.bodyMedium?.color,
                        ),
                        child: const Text('End Session', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
