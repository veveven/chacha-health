import 'package:chacha_health/kitchen.dart';
import 'package:chacha_health/recipes.dart';
import 'package:chacha_health/program.dart';
import 'package:chacha_health/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final plan=DailyProgram({'autoFood':true,'initial':67,'goal':55,'height':165,'years':40},{},'2026-12-24');
  test('complete meals, serving scales and separate rotations',(){
    final egg=menuFor(4,0,160,0);
    expect(egg.title,'甘い卵焼き');
    expect(egg.accompaniments,'ご飯 ・ ほうれん草とにんじんの温野菜 ・ 牛乳');
    expect(egg.summary,contains('牛乳 200ml'));
    expect(menuFor(3,0,160,0).accompaniments,isNot(contains('ご飯')));
    expect(menuFor(0,0,160,2).accompaniments,'おにぎり ・ 野菜サラダ ・ 牛乳');
    expect(quantity('牛乳',400),'400ml');
    expect(quantity('ごま油',2.5),'小さじ1/2');
    expect(quantity('ごま油',15),'大さじ1');
    expect(quantity('みそ',9),'小さじ1と1/2');
    expect(quantity('しょうゆ',17.5),'大さじ1＋小さじ1/2');
    expect(rotation.map((r)=>r.length),[50,80,100]);
    for(int i=-15;i<370;i++){
      final date=DateTime.utc(2026,12,21+i).toIso8601String().substring(0,10);
      final program=DailyProgram(plan.p,{},date);
      for(int j=0;j<4;j++){
        final d=program.dish(j);
        expect(d.title,menuFor(i,j,160,0).title);
        expect(d.title,isNot(menuFor(i+7,j,160,0).title));
        for(final e in d.items.entries.where((e)=>spices.contains(e.key))){
          expect(quantity(e.key,e.value),contains('さじ'));
        }
      }
    }
  });
  test('week totals count servings, pantry and substitutions',(){
    final week=[for(int d=0;d<7;d++)for(int i=0;i<4;i++)menuFor(d,i,160,0)];
    final cart=groceries(week,3);
    final rice=week.fold<num>(0,(sum,d)=>sum+(d.items['ご飯']??0));
    expect(cart['米'],(rice*3/2.2).ceil());
    expect(cart['卵'],greaterThanOrEqualTo(6));
    expect(cart['長ねぎ'],greaterThanOrEqualTo((40+56+10)*3));
    expect(cart['無糖ヨーグルト'],2100);
    expect(cart['水'],isNull);
    expect(groceries([menuFor(1,1,160,3)],2),isEmpty);
    expect(groceries([menuFor(1,1,160,2)],2)['おにぎり'],360);
  });
  testWidgets('kitchen and exercise controls',(t)async{
    t.view.physicalSize=const Size(360,760);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final state=<String,dynamic>{};
    await t.pumpWidget(MaterialApp(home:Kitchen(plan,(p)async{state.addAll(p);return true;})));
    await t.tap(find.byTooltip('人数を増やす'));await t.pumpAndSettle();
    expect(state['diners'],2);
    expect(find.text('白菜と長ねぎの温野菜 ・ 牛乳'),findsOneWidget);
    await t.tap(find.text('しらす丼'));await t.pumpAndSettle();
    expect(find.text('320g'),findsOneWidget);
    expect(find.text('400ml'),findsOneWidget);
    expect(find.text('小さじ1'),findsOneWidget);
    Navigator.of(t.element(find.text('320g'))).pop();await t.pumpAndSettle();
    await t.tap(find.text('買い物リスト'));await t.pumpAndSettle();
    await t.tap(find.text('米'));await t.pumpAndSettle();
    expect(state['shopChecks'][plan.day],isNotEmpty);
    await t.pumpWidget(MaterialApp(home:ExercisePlayer(plan)));
    await t.pump();
    await t.tap(find.byTooltip('一時停止'));await t.pumpAndSettle();
    expect(find.byTooltip('再生'),findsOneWidget);
  });
}
