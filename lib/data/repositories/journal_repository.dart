import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/journal_entry.dart';

class JournalRepository {
  final Box<JournalEntry> _box;

  JournalRepository(this._box);

  List<JournalEntry> getAllEntries() {
    return _box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addEntry(JournalEntry entry) async {
    await _box.put(entry.id, entry);
  }

  Future<void> deleteEntry(String id) async {
    await _box.delete(id);
  }
}

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final box = Hive.box<JournalEntry>('journals');
  return JournalRepository(box);
});

final journalEntriesProvider = NotifierProvider<JournalNotifier, List<JournalEntry>>(() {
  return JournalNotifier();
});

class JournalNotifier extends Notifier<List<JournalEntry>> {
  @override
  List<JournalEntry> build() {
    return ref.read(journalRepositoryProvider).getAllEntries();
  }

  Future<void> addEntry(JournalEntry entry) async {
    final repo = ref.read(journalRepositoryProvider);
    await repo.addEntry(entry);
    state = repo.getAllEntries();
  }

  Future<void> deleteEntry(String id) async {
    final repo = ref.read(journalRepositoryProvider);
    await repo.deleteEntry(id);
    state = repo.getAllEntries();
  }
}
