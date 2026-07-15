// =============================================================
// parser.dart
// 数式を読み取って「x を入れると y を返す関数」に変換する評価器。
//   ・対応：数値、変数 x、定数 pi/e
//   ・演算：+ - * / ^（^は累乗）、単項マイナス、括弧
//   ・関数：sin, cos, tan, sqrt, abs, log（自然対数）
// 外部ライブラリを使わず、再帰下降パーサで自作しています。
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math' as math;

// 数式を関数に変換する。失敗したら null を返す（入力ミスなど）。
double Function(double x)? compile(String source) {
  try {
    final parser = _Parser(source);
    final node = parser.parseExpression();
    parser.expectEnd();
    return (x) => node(x);
  } catch (_) {
    return null; // 文法エラーなどは null
  }
}

// 内部用：再帰下降パーサ。
// 各 parseXxx は「double を受け取り double を返す関数」を組み立てて返す。
typedef _Fn = double Function(double x);

class _Parser {
  final String src;
  int pos = 0;
  _Parser(this.src);

  // 空白を飛ばして次の文字を見る
  int _peek() {
    while (pos < src.length && src[pos] == ' ') {
      pos++;
    }
    return pos < src.length ? src.codeUnitAt(pos) : -1;
  }

  // 入力の終わりに達しているか確認（余分な文字があればエラー）
  void expectEnd() {
    if (_peek() != -1) throw const FormatException('余分な文字');
  }

  // 式：項を + - でつなぐ
  _Fn parseExpression() {
    var left = parseTerm();
    while (true) {
      final c = _peek();
      if (c == '+'.codeUnitAt(0)) {
        pos++;
        final right = parseTerm();
        final l = left, r = right;
        left = (x) => l(x) + r(x);
      } else if (c == '-'.codeUnitAt(0)) {
        pos++;
        final right = parseTerm();
        final l = left, r = right;
        left = (x) => l(x) - r(x);
      } else {
        return left;
      }
    }
  }

  // 項：因子を * / でつなぐ
  _Fn parseTerm() {
    var left = parseFactor();
    while (true) {
      final c = _peek();
      if (c == '*'.codeUnitAt(0)) {
        pos++;
        final right = parseFactor();
        final l = left, r = right;
        left = (x) => l(x) * r(x);
      } else if (c == '/'.codeUnitAt(0)) {
        pos++;
        final right = parseFactor();
        final l = left, r = right;
        left = (x) => l(x) / r(x);
      } else {
        return left;
      }
    }
  }

  // 因子：単項マイナスと累乗（^は右結合）
  _Fn parseFactor() {
    final c = _peek();
    if (c == '-'.codeUnitAt(0)) {
      pos++;
      final f = parseFactor();
      return (x) => -f(x);
    }
    if (c == '+'.codeUnitAt(0)) {
      pos++;
      return parseFactor();
    }
    final base = parsePrimary();
    if (_peek() == '^'.codeUnitAt(0)) {
      pos++;
      final exp = parseFactor(); // 右結合
      return (x) => math.pow(base(x), exp(x)).toDouble();
    }
    return base;
  }

  // 基本要素：数値・変数・定数・関数呼び出し・括弧
  _Fn parsePrimary() {
    final c = _peek();
    // 括弧
    if (c == '('.codeUnitAt(0)) {
      pos++;
      final inner = parseExpression();
      if (_peek() != ')'.codeUnitAt(0)) throw const FormatException('閉じ括弧なし');
      pos++;
      return inner;
    }
    // 数値
    if (_isDigit(c) || c == '.'.codeUnitAt(0)) {
      return _parseNumber();
    }
    // 識別子（変数・定数・関数名）
    if (_isAlpha(c)) {
      return _parseIdentifier();
    }
    throw const FormatException('解釈できない文字');
  }

  _Fn _parseNumber() {
    final start = pos;
    while (pos < src.length && (_isDigit(src.codeUnitAt(pos)) || src[pos] == '.')) {
      pos++;
    }
    final value = double.parse(src.substring(start, pos));
    return (x) => value;
  }

  _Fn _parseIdentifier() {
    final start = pos;
    while (pos < src.length && _isAlpha(src.codeUnitAt(pos))) {
      pos++;
    }
    final name = src.substring(start, pos).toLowerCase();

    // 関数なら、続く括弧の中身を引数にする
    if (_peek() == '('.codeUnitAt(0)) {
      pos++;
      final arg = parseExpression();
      if (_peek() != ')'.codeUnitAt(0)) throw const FormatException('閉じ括弧なし');
      pos++;
      switch (name) {
        case 'sin':
          return (x) => math.sin(arg(x));
        case 'cos':
          return (x) => math.cos(arg(x));
        case 'tan':
          return (x) => math.tan(arg(x));
        case 'sqrt':
          return (x) => math.sqrt(arg(x));
        case 'abs':
          return (x) => arg(x).abs();
        case 'log':
          return (x) => math.log(arg(x));
        default:
          throw FormatException('未知の関数: $name');
      }
    }

    // 変数・定数
    switch (name) {
      case 'x':
        return (x) => x;
      case 'pi':
        return (x) => math.pi;
      case 'e':
        return (x) => math.e;
      default:
        throw FormatException('未知の名前: $name');
    }
  }

  bool _isDigit(int c) => c >= '0'.codeUnitAt(0) && c <= '9'.codeUnitAt(0);
  bool _isAlpha(int c) =>
      (c >= 'a'.codeUnitAt(0) && c <= 'z'.codeUnitAt(0)) ||
      (c >= 'A'.codeUnitAt(0) && c <= 'Z'.codeUnitAt(0));
}
