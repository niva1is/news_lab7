import 'package:flutter/material.dart';

import '../data/news_api_client.dart';
import '../data/news_repository.dart';
import '../models/article.dart';
import '../state/news_controller.dart';
import '../state/news_state.dart';
import '../state/theme_controller.dart';
import '../widgets/news_cards.dart';

class NewsScreen extends StatefulWidget {
  final ThemeController themeController;
  const NewsScreen({super.key, required this.themeController});

  @override
  State<NewsScreen> createState() => NewsScreenState();
}

class NewsScreenState extends State<NewsScreen> {
  late final NewsController controller;
  final ScrollController scrollController = ScrollController();
  bool isSearching = false;
  final TextEditingController searchTextController = TextEditingController();

  final List<String> contentTypes = ['articles', 'blogs', 'reports'];
  final Map<String, String> typeNames = {
    'articles': 'Статьи',
    'blogs': 'Блоги',
    'reports': 'Отчёты',
  };

  @override
  void initState() {
    super.initState();
    controller = NewsController(NewsRepository(NewsApiClient()));
    scrollController.addListener(onScroll);
  }

  void onScroll() {
    // подгружаем заранее, а не когда уже упёрлись в самый низ
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      controller.loadMore();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: isSearching
            ? TextField(
                controller: searchTextController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Поиск новостей...',
                  border: InputBorder.none,
                ),
                onChanged: controller.search,
              )
            : const Text('Новости'),
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                if (!isSearching) {
                  searchTextController.clear();
                  controller.search('');
                }
              });
            },
          ),
          IconButton(
            icon: Icon(
              widget.themeController.isDark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: widget.themeController.toggleTheme,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          final state = controller.state;
          return Column(
            children: [
              if (!isSearching) buildFilters(state),
              Expanded(child: buildBody(state)),
            ],
          );
        },
      ),
    );
  }

  Widget buildFilters(NewsState state) {
    return Column(
      children: [
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: contentTypes.length,
            itemBuilder: (context, index) {
              final type = contentTypes[index];
              final isSelected = state.contentType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(typeNames[type]!),
                  selected: isSelected,
                  onSelected: (selected) => controller.setContentType(type),
                ),
              );
            },
          ),
        ),

        if (controller.newsSites.isNotEmpty)
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount:
                  controller.newsSites.length +
                  1, // первая идет кнопка все издательства
              itemBuilder: (context, index) {
                final isAll = index == 0;
                final site = isAll ? 'Все' : controller.newsSites[index - 1];
                final isSelected =
                    (state.newsSite == null && isAll) ||
                    (state.newsSite == site);

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(site),
                    selected: isSelected,
                    onSelected: (selected) =>
                        controller.setNewsSite(isAll ? null : site),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget buildBody(NewsState state) {
    if (state.status == NewsStatus.loading && state.articles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == NewsStatus.error && state.articles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                state.errorMessage ?? 'Ошибка загрузки',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: controller.loadFirstPage,
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.status == NewsStatus.empty) {
      return Center(
        child: Text(
          state.query.isNotEmpty
              ? 'По запросу "${state.query}" ничего не найдено'
              : 'Новостей пока нет',
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView.builder(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.articles.length + (state.loadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.articles.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final Article article = state.articles[index];
          if (index == 0 && !isSearching) {
            return FeaturedCard(article: article);
          }
          return NewsCard(article: article);
        },
      ),
    );
  }
}
