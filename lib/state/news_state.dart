import '../models/article.dart';

enum NewsStatus { initial, loading, ready, error, empty }

const unset = Object();

class NewsState {
  final NewsStatus status;
  final List<Article> articles;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final String? errorMessage;
  final String query;

  final String contentType; // articles, blogs, reports
  final String? newsSite; // по умолчанию null это все

  NewsState({
    this.status = NewsStatus.initial,
    this.articles = const [],
    this.page = 1,
    this.hasMore = true,
    this.loadingMore = false,
    this.errorMessage,
    this.query = '',
    this.contentType = 'articles',
    this.newsSite,
  });

  NewsState copyWith({
    NewsStatus? status,
    List<Article>? articles,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    String? query,
    String? contentType,
    Object? newsSite = unset,
    Object? errorMessage = unset,
  }) {
    return NewsState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      query: query ?? this.query,
      contentType: contentType ?? this.contentType,
      newsSite: identical(newsSite, unset)
          ? this.newsSite
          : newsSite as String?,
      errorMessage: identical(errorMessage, unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
