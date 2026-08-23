import 'package:flutter/material.dart';

import 'features/search/presentation/search_page.dart';

class GoodMapsApp extends StatelessWidget {
  const GoodMapsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Good Maps',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const SearchPage(),
    );
  }
}
