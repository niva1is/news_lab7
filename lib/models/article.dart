class Article {
  final String id;
  final String title;
  final String? description;
  final String? imageUrl;
  final String url;
  final DateTime? publishedAt;
  final String sourceName;

  Article({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
    required this.url,
    this.publishedAt,
    required this.sourceName,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final String id =
        json['id']?.toString() ??
        json['url'] ??
        DateTime.now().microsecondsSinceEpoch.toString();

    return Article(
      id: id,
      title: json['title'] ?? 'Без заголовка',
      description: json['summary'],
      imageUrl: json['image_url'],
      url: json['url'] ?? '',
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'])
          : null,
      sourceName:
          json['news_site'] ??
          'Неизвестный источник',
    );
  }
}
