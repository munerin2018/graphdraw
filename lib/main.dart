// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、グラフ画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'app/graph_screen.dart';

void main() {
  runApp(const GraphApp());
}

class GraphApp extends StatelessWidget {
  const GraphApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'グラフ描画ソフト',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const GraphScreen(),
    );
  }
}
