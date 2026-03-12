import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session_state.dart';

class SessionRepository {
  final Box<SessionStateModel> _box;

  SessionRepository(this._box);

  SessionStateModel? getActiveSession() {
    return _box.get('active_session');
  }

  Future<void> saveSession(SessionStateModel session) async {
    await _box.put('active_session', session);
  }

  Future<void> clearSession() async {
    await _box.delete('active_session');
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final box = Hive.box<SessionStateModel>('sessions');
  return SessionRepository(box);
});
