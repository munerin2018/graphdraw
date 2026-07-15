// パーサ（parser.dart）とサンプリング（logic.dart）の自動テストです。

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:graphdraw/app/logic.dart';
import 'package:graphdraw/app/parser.dart';

void main() {
  group('数式の評価', () {
    test('多項式 x^2', () {
      final f = compile('x^2')!;
      expect(f(3), closeTo(9, 1e-9));
      expect(f(-2), closeTo(4, 1e-9));
    });
    test('四則と括弧 2*(x+1)', () {
      final f = compile('2*(x+1)')!;
      expect(f(4), closeTo(10, 1e-9));
    });
    test('優先順位 1+2*3', () {
      final f = compile('1+2*3')!;
      expect(f(0), closeTo(7, 1e-9));
    });
    test('関数 sin(0)=0, cos(0)=1', () {
      expect(compile('sin(x)')!(0), closeTo(0, 1e-9));
      expect(compile('cos(x)')!(0), closeTo(1, 1e-9));
    });
    test('定数 pi', () {
      expect(compile('pi')!(0), closeTo(math.pi, 1e-9));
    });
    test('単項マイナス -x^2', () {
      // -(x^2): x=3 → -9
      expect(compile('-x^2')!(3), closeTo(-9, 1e-9));
    });
    test('不正な式は null', () {
      expect(compile('x +'), isNull);
      expect(compile('2 @ 3'), isNull);
      expect(compile('foo(x)'), isNull);
    });
  });

  group('サンプリング', () {
    test('点の数と両端', () {
      final pts = samplePoints('x', -10, 10, 401)!;
      expect(pts.length, 401);
      expect(pts.first.x, closeTo(-10, 1e-9));
      expect(pts.last.x, closeTo(10, 1e-9));
      // y=x なので両端のyも一致
      expect(pts.last.y, closeTo(10, 1e-9));
    });
    test('不正式はnull', () {
      expect(samplePoints('@@@', -10, 10, 10), isNull);
    });
  });
}
