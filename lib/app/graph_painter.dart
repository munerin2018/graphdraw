// =============================================================
// graph_painter.dart
// グラフの描画担当（CustomPainter）。
//   ・方眼・座標軸（x軸/y軸）
//   ・関数の曲線（数学座標 → 画面座標 に変換して折れ線で描く）
// 数学座標は x:[xMin,xMax], y:[yMin,yMax] を画面いっぱいにマッピング。
// =============================================================

import 'package:flutter/material.dart';

import 'logic.dart';

class GraphPainter extends CustomPainter {
  final List<Point> points;
  final double xMin, xMax, yMin, yMax;

  GraphPainter({
    required this.points,
    this.xMin = -10,
    this.xMax = 10,
    this.yMin = -10,
    this.yMax = 10,
  });

  // 数学座標 → 画面座標
  Offset _toScreen(double x, double y, Size size) {
    final sx = (x - xMin) / (xMax - xMin) * size.width;
    final sy = size.height - (y - yMin) / (yMax - yMin) * size.height;
    return Offset(sx, sy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    _drawGrid(canvas, size);
    _drawAxes(canvas, size);
    _drawCurve(canvas, size);
  }

  // 1目盛りごとの方眼
  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;
    for (int gx = xMin.ceil(); gx <= xMax.floor(); gx++) {
      final p = _toScreen(gx.toDouble(), yMin, size);
      canvas.drawLine(Offset(p.dx, 0), Offset(p.dx, size.height), paint);
    }
    for (int gy = yMin.ceil(); gy <= yMax.floor(); gy++) {
      final p = _toScreen(xMin, gy.toDouble(), size);
      canvas.drawLine(Offset(0, p.dy), Offset(size.width, p.dy), paint);
    }
  }

  // x軸・y軸（太め）
  void _drawAxes(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2;
    final origin = _toScreen(0, 0, size);
    // x軸
    canvas.drawLine(Offset(0, origin.dy), Offset(size.width, origin.dy), paint);
    // y軸
    canvas.drawLine(Offset(origin.dx, 0), Offset(origin.dx, size.height), paint);
  }

  // 関数の曲線。NaN や急な飛び（漸近線など）では線を分割して描く。
  void _drawCurve(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final paint = Paint()
      ..color = Colors.indigo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    Path? path;
    Offset? prev;
    for (final p in points) {
      if (!isFiniteY(p.y)) {
        path = null;
        prev = null;
        continue;
      }
      final s = _toScreen(p.x, p.y, size);
      if (path == null) {
        path = Path()..moveTo(s.dx, s.dy);
      } else if (prev != null && (s.dy - prev.dy).abs() > size.height) {
        canvas.drawPath(path, paint);
        path = Path()..moveTo(s.dx, s.dy);
      } else {
        path.lineTo(s.dx, s.dy);
      }
      prev = s;
    }
    if (path != null) canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) => true;
}
