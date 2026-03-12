class Ambience {
  final String id;
  final String title;
  final String tag;
  final int durationSeconds;
  final String description;
  final List<String> chips;
  final String heroImage;
  final String audioFile;

  Ambience({
    required this.id,
    required this.title,
    required this.tag,
    required this.durationSeconds,
    required this.description,
    required this.chips,
    required this.heroImage,
    required this.audioFile,
  });

  factory Ambience.fromJson(Map<String, dynamic> json) {
    return Ambience(
      id: json['id'],
      title: json['title'],
      tag: json['tag'],
      durationSeconds: json['durationSeconds'],
      description: json['description'],
      chips: List<String>.from(json['chips']),
      heroImage: json['heroImage'],
      audioFile: json['audioFile'],
    );
  }
}
