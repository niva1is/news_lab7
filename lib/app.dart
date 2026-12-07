import 'package:flutter/material.dart';

import 'state/theme_controller.dart';
import 'screens/news_screen.dart';

class NewsApp extends StatelessWidget {
  final ThemeController themeController;

  const NewsApp({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, child) {
        return MaterialApp(
          title: 'Новости',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: themeController.isDark ? ThemeMode.dark : ThemeMode.light,
          home: NewsScreen(themeController: themeController),
        );
      },
    );
  }
}
