// =============================================================
// logic.dart
// グラフ描画の計算部分（純粋なロジック）。
//   ・数式（関数）を一定間隔の x で評価して点列を作る
// 数式の解釈は parser.dart に任せています。
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'parser.dart';

// 1点（数学座標）。
class Point {
  final double x;
  final double y;
  const Point(this.x, this.y);
}

// 数式 source を xMin〜xMax の範囲で count 個サンプリングして点列を返す。
// 数式が不正なら null（呼び出し側でエラー表示）。
// y が NaN/無限大の点も含めて返す（描画側でつながない判断をする）。
List<Point>? samplePoints(String source, double xMin, double xMax, int count) {
  final fn = compile(source);
  if (fn == null) return null;
  if (count < 2 || xMax <= xMin) return [];

  final points = <Point>[];
  final step = (xMax - xMin) / (count - 1);
  for (int i = 0; i < count; i++) {
    final x = xMin + step * i;
    points.add(Point(x, fn(x)));
  }
  return points;
}

// y が描画できる有限の値か（NaN や 無限大 でないか）。
bool isFiniteY(double y) => y.isFinite;
