import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/news_repository.dart';
import '../models/article.dart';
import 'news_state.dart';

class NewsController extends ChangeNotifier {
  final NewsRepository repository;
  NewsState currentState = NewsState();

  List<String> availableNewsSites = [];
  List<String> get newsSites => availableNewsSites;

  Timer? debounce;
  int latestRequestId = 0;

  NewsController(this.repository) {
    loadNewsSites();
    loadFirstPage();
  }

  NewsState get state => currentState;

  Future<void> loadNewsSites() async {
    try {
      availableNewsSites = await repository.getNewsSites();
      notifyListeners();
    } catch (e) {
      // если список издательств не загрузился, лента всё равно работает
      debugPrint('Не удалось загрузить список издательств: $e');
    }
  }

  Future<void> loadFirstPage() async {
    currentState = currentState.copyWith(
      status: NewsStatus.loading,
      articles: [],
      page: 1,
      hasMore: true,
      errorMessage: null,
    );
    notifyListeners();
    await fetchData(isRefresh: true);
  }

  Future<void> refresh() async {
    currentState = currentState.copyWith(
      page: 1,
      hasMore: true,
      errorMessage: null,
    );
    await fetchData(isRefresh: true);
  }

  Future<void> loadMore() async {
    // чтобы не спамить запросами, пока предыдущая страница ещё грузится
    if (currentState.loadingMore ||
        !currentState.hasMore ||
        currentState.status == NewsStatus.loading) {
      return;
    }

    currentState = currentState.copyWith(loadingMore: true);
    notifyListeners();
    await fetchData(isRefresh: false);
  }

  void setContentType(String type) {
    if (currentState.contentType == type) return;
    currentState = currentState.copyWith(contentType: type);
    loadFirstPage();
  }

  void setNewsSite(String? site) {
    if (currentState.newsSite == site) return;
    currentState = currentState.copyWith(newsSite: site);
    loadFirstPage();
  }

  void search(String query) {
    if (debounce?.isActive ?? false) debounce!.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () {
      if (currentState.query == query) return;
      currentState = currentState.copyWith(query: query);
      loadFirstPage();
    });
  }

  Future<void> fetchData({required bool isRefresh}) async {
    final requestId = ++latestRequestId;

    try {
      final pageData = await repository.getNews(
        page: currentState.page,
        pageSize: 30,
        contentType: currentState.contentType,
        newsSite: currentState.newsSite,
        searchQuery: currentState.query,
      );

      if (requestId != latestRequestId) {
        return; // Игнорируем устаревший ответ
      }

      List<Article> newArticles = pageData.articles;
      List<Article> finalArticles = isRefresh
          ? newArticles
          : mergeArticles(currentState.articles, newArticles);

      currentState = currentState.copyWith(
        status: finalArticles.isEmpty ? NewsStatus.empty : NewsStatus.ready,
        articles: finalArticles,
        hasMore: pageData.hasMore,
        page: isRefresh ? 2 : currentState.page + 1,
        loadingMore: false,
      );
    } catch (e) {
      if (requestId != latestRequestId) return;

      // при ошибке оставляем ленту, если статьи уже загружены
      currentState = currentState.copyWith(
        status: currentState.articles.isEmpty
            ? NewsStatus.error
            : NewsStatus.ready,
        errorMessage: e.toString(),
        loadingMore: false,
      );
    }
    notifyListeners();
  }

  List<Article> mergeArticles(List<Article> oldList, List<Article> newList) {
    // на новой странице могут повториться уже показанные статьи
    final seenIds = oldList.map((a) => a.id).toSet();
    final uniqueNew = newList.where((a) => seenIds.add(a.id)).toList();
    return [...oldList, ...uniqueNew];
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }
}
