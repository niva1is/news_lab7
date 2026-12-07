import 'article.dart';

class NewsPage {
  final List<Article> articles;
  final int totalResults;
  final bool hasMore;

  NewsPage({
    required this.articles,
    required this.totalResults,
    required this.hasMore,
  });
}
