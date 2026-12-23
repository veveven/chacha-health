import 'package:chacha_health/main.dart';
import 'package:chacha_health/habit_options.dart';
import 'package:flutter_test/flutter_test.dart';
void main(){
  test('default time and history',(){expect(periodOf({},'a'),'いつでも'); expect(recordedRate({'1':{'a':true},'2':{'targets':['a']}},['1','2','3'],'a'),(1,2));});
  test('5 standard slots plus one advertising and twelve total with premium',(){
    expect(choices({}).length,5);
    expect(habitLimit({}),5);
    expect(habitLimit({'adSlot':true}),6);
    expect(habitLimit({'paidSlots':true}),12);
    expect(habitLimit({'paidSlots':true,'adSlot':true}),12);
  });
  test('same name at different times with separate checks',(){
    final items={'a':'散歩','b':'散歩'};
    final p={'periods':{'a':'朝','b':'晩'}};
    expect(sameHabit(items,p,null,'散歩','朝'),true);
    expect(sameHabit(items,p,null,'散歩','昼'),false);
    expect(sameHabit(items,p,'b','散歩','晩'),false);
    expect(points({'2026-12-23':{'a':true,'b':true}}),2);
    expect(worldTips.toSet().length,15);
  });
}
