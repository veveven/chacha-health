import 'package:flutter/material.dart';
import 'package:chacha_health/main.dart';
import 'package:chacha_health/journey.dart';
import 'package:chacha_health/care.dart';
import 'package:chacha_health/life.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  testWidgets('first postcard can be claimed once and visited from home',(t)async{
    t.view.physicalSize=const Size(360,800);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final today=date(DateTime.now());
    final data=<String,RowData>{today:{'sleep':7,'steps':8500}};
    await t.pumpWidget(Health(data,(k,v)async{}));
    await t.pump();
    await t.ensureVisible(find.text('絵はがきを受け取る'));await t.pump();
    await t.tap(find.text('絵はがきを受け取る'));
    await t.pump();await t.pump(const Duration(milliseconds:500));
    expect(find.text('川辺のお弁当'),findsOneWidget);
    expect(data['profile']!['journey'],[today]);
    await t.tap(find.text('閉じる'));
    await t.pump();await t.pump(const Duration(milliseconds:500));
    expect(find.text('絵はがきを受け取る'),findsNothing);
    await t.ensureVisible(find.textContaining('茶々とふたり旅'));await t.pump();
    await t.tap(find.textContaining('茶々とふたり旅'));
    await t.pump();await t.pump(const Duration(milliseconds:500));
    expect(find.textContaining('旅の絵はがき　1 / 9'),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  final start=DateTime(2026,1,1,6);
  test('absence produces hunger and loneliness without fear',(){
    final dog=Care({'care':Care({},start).v},start.add(const Duration(hours:12)));
    expect(dog.loneliness,100);
    expect(dog.hunger,100);
    expect(dog.line(start),contains('さみし'));
    dog.act('stay',start);
    expect(dog.lonely,false);
    expect(dog.hunger,100);
    dog.act('food',start);
    expect(dog.hunger,0);
  });
  test('mixed snacks have a rolling four hour window and free recovery',(){
    final dog=Care({},start)..reward('jerky')..reward('jerky')..reward('bone')..reward('bone');
    final l=Life({},'2026-01-01');
    for(final item in ['bone','jerky','jerky']){
      dog.act(item,start);
      l.snack(dog.recent(start).length);
    }
    expect(l.sick,true);
    expect(l.gone,false);
    expect(dog.recent(start.add(const Duration(hours:4))),isEmpty);
    l.treat();
    expect(l.sick,false);
  });
  test('two activities, one stamp per day, no streak loss',(){
    final trip=Journey('2026-02-01',{}, {'weight':70,'sleep':8},1,0,8000);
    expect(trip.ready,true);
    final p={'journey':trip.collect};
    expect(Journey(trip.today,p,{'sleep':7},1,8000,8000).ready,false);
    final later=Journey('2026-03-02',p,{},1,8000,8000);
    expect(later.unlocked,1);
    expect(later.collect.length,2);
    expect(Journey(trip.today,{}, {'weight':70,'sleep':8},0,0,8000).ready,false);
  });
}
