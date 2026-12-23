import 'package:chacha_health/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('目安と任意項目', () {
    expect(fiber('男性', '30〜64歳'), contains('22 g'));
    expect(fiber('女性', '75歳以上'), contains('17 g'));
    expect(fiber('未設定', '未設定'), isNot(contains(' g')));
    expect(choices({'items': {}}), isEmpty);
  });
  testWidgets('習慣の変更とミュート', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final data = <String, RowData>{
      'profile': {'height': 170, 'initial': 65},
    };
    await t.pumpWidget(Health(data, (k, r) async {}));
    Future<void> hit(Finder f) async {
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await t.pump();
    }

    expect(find.textContaining('22.5'), findsOneWidget);
    await hit(find.text('習慣'));
    await hit(find.byTooltip('習慣を編集').first);
    await t.enterText(find.byType(TextFormField), '夜に散歩');
    await hit(find.text('保存'));
    expect(find.text('夜に散歩'), findsOneWidget);
    await hit(find.text('設定'));
    expect(find.text('目標体重'), findsNothing);
    await hit(find.text('アドバイスをミュート'));
    expect(data['profile']!['mute'], true);
    await hit(find.text('ホーム'));
    expect(find.text('茶々からひとこと'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}

