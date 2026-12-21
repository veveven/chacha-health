import 'package:chacha_health/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('記録・習慣・スタンプ', (tester) async {
    final data = <String, RowData>{};
    await tester.pumpWidget(
      TickerMode(enabled: false, child: Health(data, (key, row) async {})),
    );
    await tester.tap(find.text('＋ 記録する'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '61.5');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('61.5 kg'), findsOneWidget);
    await tester.tap(find.text('習慣'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(habits.first));
    await tester.pumpAndSettle();
    expect(points(data), 1);
    await tester.tap(find.text(habits.first));
    await tester.pumpAndSettle();
    expect(points(data), 0);
    await tester.pumpWidget(const SizedBox());
  });
}
