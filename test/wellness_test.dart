import 'package:chacha_health/main.dart';
import 'package:chacha_health/wellness.dart';
import 'package:chacha_health/steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('calendar windows omit missing days but keep zero and automatic steps',(){
    const end='2026-01-01';
    final rows={'2025-12-31':{'weight':64,'steps':600},end:{'steps':0},'2025-12-25':{'weight':75}};
    final steps=Steps({'stepAuto':true,'stepData':{'2025-12-31':1200}});
    expect(Series(rows,steps,end,7,'weight').mean,64);
    expect(Series(rows,steps,end,7,'steps').mean,600);
    expect(Series(rows,steps,end,90,'sleep').mean,isNull);
    expect(previousDate(rows,end),'2025-12-31');
    expect(parseEntry('weight','６１．５'),61.5);
    expect(parseEntry('sleep','７：３０'),7.5);
    expect(parseEntry('sleep','7:60'),isNull);
    expect(showValue('sleep',7.999),'8時間0分');
  });
  testWidgets('adjust from previous measurement and review on narrow screen',(t)async{
    t.view.physicalSize=const Size(360,800);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final day=date(DateTime.now());
    final data=<String,RowData>{dayOffset(day,2):{'weight':64},'profile':{'paidSlots':true}};
    await t.pumpWidget(Health(data,(k,v)async{}));
    Future<void> hit(String label)async{
      await t.tap(find.text(label).first);
      await t.pump();
      await t.pump(const Duration(milliseconds:400));
    }
    await hit('＋ 記録する');
    await hit('−0.1');
    await hit('保存');
    expect(data[day]?['weight'],63.9);
    await hit('推移を見る');
    expect(find.text('直近7日とその前の7日'),findsOneWidget);
    await hit('睡眠');
    expect(find.text('睡眠の推移'),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
