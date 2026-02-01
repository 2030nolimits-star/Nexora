class Note {
  String title;
  String content;
  String createdAt; // ISO string

  Note({
    required this.title,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'content': content,
    'createdAt': createdAt,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    title: json['title'],
    content: json['content'],
    createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
  );
}
