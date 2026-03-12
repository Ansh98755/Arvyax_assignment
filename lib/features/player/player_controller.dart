import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../data/models/session_state.dart';
import '../../data/repositories/session_repository.dart';

class PlayerState {
  final String? activeAmbienceId;
  final int remainingSeconds;
  final int totalSeconds;
  final bool isPlaying;
  final bool isCompleted;

  PlayerState({
    this.activeAmbienceId,
    this.remainingSeconds = 0,
    this.totalSeconds = 0,
    this.isPlaying = false,
    this.isCompleted = false,
  });

  PlayerState copyWith({
    String? activeAmbienceId,
    int? remainingSeconds,
    int? totalSeconds,
    bool? isPlaying,
    bool? isCompleted,
  }) {
    return PlayerState(
      activeAmbienceId: activeAmbienceId ?? this.activeAmbienceId,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      isPlaying: isPlaying ?? this.isPlaying,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerState> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _timer;

  @override
  PlayerState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _audioPlayer.dispose();
    });

    final repository = ref.read(sessionRepositoryProvider);
    final session = repository.getActiveSession();
    if (session != null && session.remainingSeconds > 0 && !session.isPlaying) {
      // Restore state but paused
      return PlayerState(
        activeAmbienceId: session.activeAmbienceId,
        remainingSeconds: session.remainingSeconds,
        isPlaying: false,
      );
    }
    return PlayerState();
  }

  Future<void> startSession(String ambienceId, int durationSeconds, String audioPath) async {
    // Stop existing session if any
    await stopSession();

    state = state.copyWith(
      activeAmbienceId: ambienceId,
      remainingSeconds: durationSeconds,
      totalSeconds: durationSeconds,
      isPlaying: true,
      isCompleted: false,
    );

    try {
      await _audioPlayer.setAsset(audioPath);
      await _audioPlayer.setLoopMode(LoopMode.one); // Loop continuously
      await _audioPlayer.play();
    } catch (e) {
      print('Error playing audio: $e');
    }

    _startTimer();
    _saveSessionState();
  }

  void resumeSession() {
    if (state.activeAmbienceId == null || state.isCompleted) return;
    
    _audioPlayer.play();
    state = state.copyWith(isPlaying: true);
    _startTimer();
    _saveSessionState();
  }

  void pauseSession() {
    _audioPlayer.pause();
    _timer?.cancel();
    state = state.copyWith(isPlaying: false);
    _saveSessionState();
  }

  void togglePlayPause() {
    if (state.isPlaying) {
      pauseSession();
    } else {
      resumeSession();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
        _saveSessionState();
      } else {
        _completeSession();
      }
    });
  }

  void seekTo(double ratio) {
    if (state.totalSeconds == 0) return;
    final newSeconds = (ratio * state.totalSeconds).round();
    state = state.copyWith(remainingSeconds: state.totalSeconds - newSeconds);
    _saveSessionState();
  }

  Future<void> stopSession() async {
    _timer?.cancel();
    await _audioPlayer.stop();
    await ref.read(sessionRepositoryProvider).clearSession();
    state = PlayerState();
  }

  void _completeSession() async {
    _timer?.cancel();
    await _audioPlayer.stop();
    await ref.read(sessionRepositoryProvider).clearSession();
    state = state.copyWith(isPlaying: false, remainingSeconds: 0, isCompleted: true);
  }

  void _saveSessionState() {
    if (state.activeAmbienceId != null) {
      ref.read(sessionRepositoryProvider).saveSession(
        SessionStateModel(
          activeAmbienceId: state.activeAmbienceId!,
          remainingSeconds: state.remainingSeconds,
          isPlaying: state.isPlaying,
        ),
      );
    }
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(() {
  return PlayerNotifier();
});
