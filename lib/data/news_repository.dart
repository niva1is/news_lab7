import '../models/news_page.dart';
import 'news_api_client.dart';

class NewsRepository {
  final NewsApiClient apiClient;

  NewsRepository(this.apiClient);

  Future<NewsPage> getNews({
    required int page,
    required int pageSize,
    required String contentType,
    String? newsSite,
    String? searchQuery,
  }) {
    if (searchQuery != null && searchQuery.isNotEmpty) {
      return apiClient.searchContent(
        page: page,
        pageSize: pageSize,
        query: searchQuery,
        contentType: contentType,
        newsSite: newsSite,
      );
    }

    return apiClient.fetchContent(
      page: page,
      pageSize: pageSize,
      contentType: contentType,
      newsSite: newsSite,
    );
  }

  Future<List<String>> getNewsSites() {
    return apiClient.fetchNewsSites();
  }
}
