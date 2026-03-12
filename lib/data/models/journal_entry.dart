import 'package:hive/hive.dart';

part 'journal_entry.g.dart';

@HiveType(typeId: 0)
class JournalEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String ambienceId;

  @HiveField(3)
  final String ambienceTitle;

  @HiveField(4)
  final String mood;

  @HiveField(5)
  final String text;

  JournalEntry({
    required this.id,
    required this.date,
    required this.ambienceId,
    required this.ambienceTitle,
    required this.mood,
    required this.text,
  });
}
