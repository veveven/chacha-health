import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/life.dart';
import 'package:chacha_health/main.dart';
import 'package:chacha_health/reflection.dart';
import 'package:chacha_health/meal.dart';

void main(){
  test('age-specific bites and ordinary care',(){
    expect(muzzle(true,3),isNot(muzzle(false,3)));
    final l=Life({},'2026-01-01');
    for(int i=0;i<8;i++){l.disturb(i);}
    expect(l.n('stress'),0);
    l.choose('life','2026-01-01');
    l.disturb(1);
    l.disturb(50000);
    expect(l.n('stress'),1);
    for(int i=1;i<6;i++){l.disturb(50000+i);}
    expect(l.v['reflection'],true);
    expect(l.gone,false);
    l.v['reflection']=false;
    l.mark('walk');
    expect(l.v['unresolved'],false);
  });
  test('only unresolved distress affects farewell scene',(){
    for(final unresolved in [false,true]){
      final life=Life({},'2026-01-01')..choose('life','2026-01-01');
      life.v['unresolved']=unresolved;
      life.advance('2027-01-01',{},[],{});
      expect(life.gone,true);
      expect(life.v['reflection']==true,unresolved);
    }
  });
  testWidgets('lab previews and closes without persisting to normal records',(t)async{
    final sample=<String,RowData>{'profile':{'nightAudio':false,'bond':720}};
    await t.pumpWidget(Health(sample,(k,v)async{},exitLab:(){}));
    await t.pump();
    await t.tap(find.byTooltip('検証項目'));
    await t.pump();await t.pump(const Duration(milliseconds:500));
    await t.ensureVisible(find.text('生存時の演出'));await t.pump();
    await t.tap(find.text('生存時の演出'));
    await t.pump();
    await t.pump(const Duration(milliseconds:450));
    expect(find.byType(ReflectionScene),findsOneWidget);
    await t.pump(const Duration(milliseconds:5200));
    expect(t.takeException(),isNull);
    await t.tap(find.text('演出を閉じる'));
    await t.pump();
    expect(find.byType(ReflectionScene),findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
