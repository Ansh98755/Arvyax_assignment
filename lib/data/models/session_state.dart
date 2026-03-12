import 'package:hive/hive.dart';

part 'session_state.g.dart';

@HiveType(typeId: 1)
class SessionStateModel extends HiveObject {
  @HiveField(0)
  final String activeAmbienceId;

  @HiveField(1)
  final int remainingSeconds;

  @HiveField(2)
  final bool isPlaying;

  SessionStateModel({
    required this.activeAmbienceId,
    required this.remainingSeconds,
    required this.isPlaying,
  });
}
