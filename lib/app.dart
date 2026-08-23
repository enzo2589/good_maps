import 'package:flutter/material.dart';

import 'features/map/presentation/map_page.dart';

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
      home: const MapPage(),
    );
  }
}
