class Bookmark {
  String title;
  String url;
  String description;
  String category;

  Bookmark({
    required this.title,
    required this.url,
    this.description = '',
    this.category = 'General',
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'url': url,
    'description': description,
    'category': category,
  };

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
    title: json['title'],
    url: json['url'],
    description: json['description'] ?? '',
    category: json['category'] ?? 'General',
  );
}
