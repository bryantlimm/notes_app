class Note {
  final int id;
  final String title;
  final String body;
  final String createdAt;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      body: json['body'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}
