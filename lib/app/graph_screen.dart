// =============================================================
// graph_screen.dart
// グラフ描画ソフト本体（画面・入力・描画）。
//   ・数式を入力するとグラフを描画（x:-10〜10, y:-10〜10）
//   ・プリセット式のボタン
//   ・式が不正なときはエラー表示
// 評価・サンプリングは logic.dart / parser.dart、描画は graph_painter.dart。
// =============================================================

import 'package:flutter/material.dart';

import 'graph_painter.dart';
import 'logic.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final TextEditingController _input = TextEditingController(text: 'x^2');
  List<Point> _points = [];
  String? _error;

  static const double _xMin = -10, _xMax = 10, _yMin = -10, _yMax = 10;

  @override
  void initState() {
    super.initState();
    _plot();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  // 入力式をグラフ化
  void _plot() {
    final pts = samplePoints(_input.text, _xMin, _xMax, 400);
    setState(() {
      if (pts == null) {
        _error = '式を解釈できませんでした。例：x^2, sin(x), 2*x+1';
        _points = [];
      } else {
        _error = null;
        _points = pts;
      }
    });
  }

  void _usePreset(String expr) {
    _input.text = expr;
    _plot();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('グラフ描画ソフト')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // 入力欄
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    decoration: const InputDecoration(
                      labelText: 'y = （式に x を使う）',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _plot(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _plot,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  ),
                  child: const Text('描画'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // プリセット
            Wrap(
              spacing: 8,
              children: [
                for (final e in ['x^2', 'x^3', 'sin(x)', 'cos(x)', '2*x+1', 'abs(x)', 'sqrt(abs(x))'])
                  ActionChip(label: Text(e), onPressed: () => _usePreset(e)),
              ],
            ),
            const SizedBox(height: 8),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            // グラフ
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                  child: CustomPaint(
                    painter: GraphPainter(
                      points: _points,
                      xMin: _xMin,
                      xMax: _xMax,
                      yMin: _yMin,
                      yMax: _yMax,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Text('範囲：x, y とも -10〜10',
                style: TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
