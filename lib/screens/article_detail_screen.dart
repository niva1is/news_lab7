import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Статья')),
      body: ListView(
        children: [
          if (article.imageUrl != null)
            Image.network(
              article.imageUrl!,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (imageContext, error, stackTrace) =>
                  const SizedBox(),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${article.sourceName} • ${article.publishedAt != null ? DateFormat('d MMM yyyy, HH:mm', 'ru').format(article.publishedAt!.toLocal()) : ""}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const Divider(height: 32),
                Text(
                  article.description ?? 'Описание отсутствует.',
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse(article.url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Не удалось открыть ссылку'),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('Открыть источник'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
