import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'state/theme_controller.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('ru', null);

  final themeController = ThemeController();
  await themeController.loadTheme();

  runApp(NewsApp(themeController: themeController));
}
