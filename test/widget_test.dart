// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:graphdraw/main.dart';

void main() {
  testWidgets('入力欄と描画ボタンが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const GraphApp());
    await tester.pump();

    expect(find.text('グラフ描画ソフト'), findsOneWidget);
    expect(find.text('描画'), findsOneWidget);
    expect(find.text('sin(x)'), findsWidgets); // プリセット
  });
}
