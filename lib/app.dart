import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/main_navigation/presentation/main_screen.dart';

class GoodMapsApp extends StatelessWidget {
  const GoodMapsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Good Maps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
    );
  }
}
