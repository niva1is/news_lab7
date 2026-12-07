import 'dart:convert';
import 'dart:io' show SocketException, HandshakeException;
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/article.dart';
import '../models/news_page.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class NewsApiClient {
  static const String baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  Future<List<String>> fetchNewsSites() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/info/'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> sites = data['news_sites'] ?? [];
        return sites.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Ошибка при загрузке издательств: $e');
      return [];
    }
  }

  Future<NewsPage> fetchContent({
    required int page,
    required int pageSize,
    required String contentType,
    String? newsSite,
  }) async {
    final offset = (page - 1) * pageSize;
    String urlStr = '$baseUrl/$contentType/?limit=$pageSize&offset=$offset';

    if (newsSite != null && newsSite.isNotEmpty) {
      urlStr += '&news_site=$newsSite';
    }

    return fetch(Uri.parse(urlStr));
  }

  Future<NewsPage> searchContent({
    required int page,
    required int pageSize,
    required String query,
    required String contentType,
    String? newsSite,
  }) async {
    final offset = (page - 1) * pageSize;
    String urlStr =
        '$baseUrl/$contentType/?limit=$pageSize&offset=$offset&search=$query';

    if (newsSite != null && newsSite.isNotEmpty) {
      urlStr += '&news_site=$newsSite';
    }

    return fetch(Uri.parse(urlStr));
  }

  Future<NewsPage> fetch(Uri url) async {
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 30));
      final data = jsonDecode(response.body);

      debugPrint('HTTP: ${response.statusCode} | URL: $url');

      if (response.statusCode != 200) {
        throw ApiException('Ошибка сервера (HTTP ${response.statusCode})');
      }

      final List<dynamic> rawArticles = data['results'] ?? [];
      final articles = rawArticles.map((e) => Article.fromJson(e)).toList();
      final totalResults = data['count'] ?? 0;
      final hasMore = data['next'] != null;

      return NewsPage(
        articles: articles,
        totalResults: totalResults,
        hasMore: hasMore,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException('Нет подключения к интернету. Проверьте сеть.');
    } on HandshakeException {
      throw ApiException(
        'Ошибка безопасного соединения (SSL). Проверьте интернет.',
      );
    } on http.ClientException {
      throw ApiException('Нет подключения к интернету. Проверьте сеть.');
    } on TimeoutException {
      throw ApiException('Сервер не отвечает. Попробуйте снова.');
    } on FormatException {
      throw ApiException('Ошибка при чтении ответа сервера.');
    } catch (e) {
      throw ApiException('Неизвестная ошибка: $e');
    }
  }
}
