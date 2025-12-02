class Word {
  final int id;
  final String english;
  final String japanese;

  Word({required this.id, required this.english, required this.japanese});

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'],
      english: json['english'],
      japanese: json['japanese'],
    );
  }
}