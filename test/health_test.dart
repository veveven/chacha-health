import 'package:chacha_health/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('スマホで体重・習慣・遊び・飾りを操作', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final data = <String, RowData>{};
    Future<void> tap(String s) async {
      await tester.tap(find.text(s));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    await tester.pumpWidget(Health(data, (key, row) async {}));
    await tap('＋ 記録する');
    await tester.enterText(find.byType(TextFormField), '61.5');
    await tap('保存');
    expect(find.text('61.5 kg'), findsOneWidget);
    await tap('習慣');
    await tap(habits.first);
    expect(points(data), 1);
    await tap(habits.first);
    expect(points(data), 0);
    await tap('冒険');
    await tap('星');
    expect(data['profile']?['tag'], 2);
    expect(points(data), 0);
    await tester.tap(find.byTooltip('ボールで遊ぶ'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 600));
    await tap('ホーム');
    for (int i = 0; i < 38; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpWidget(const SizedBox());
  });
}
