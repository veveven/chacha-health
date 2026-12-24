import 'package:chacha_health/kitchen.dart';
import 'package:chacha_health/recipes.dart';
import 'package:chacha_health/program.dart';
import 'package:chacha_health/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final plan=DailyProgram({'autoFood':true,'initial':67,'goal':55,'height':165,'years':40},{},'2026-12-24');
  test('week totals count servings, pantry and substitutions',(){
    final week=[for(int d=0;d<7;d++)for(int i=0;i<4;i++)menuFor(d,i,160,0)];
    final cart=groceries(week,3);
    expect(cart['米'],(3500*3/2.2).ceil());
    expect(cart['卵'],6);
    expect(cart['長ねぎ'],(40+56+56+10)*3);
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
    await t.tap(find.text('しらす丼'));await t.pumpAndSettle();
    expect(find.text('320g'),findsOneWidget);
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
