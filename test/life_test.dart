import 'package:chacha_health/life.dart';
import 'package:chacha_health/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  String d(int n)=>date(DateTime(2026,1,1+n));
  test('growth default, voluntary life mode and persistent unlock',(){
    final life=Life({},d(0))..choose('forever',d(0));
    expect(life.mode,'grow');
    life.choose('life',d(0));
    expect(life.mode,'life');
    expect(life.puppy,true);
    life.advance(d(12),{},[],{});
    expect(life.age,'1歳0か月');
    life.advance(d(24),{},[],{});
    expect(life.puppy,false);
    life.advance(d(359),{},[],{});
    expect(life.gone,false);
    life.advance(d(360),{},[],{});
    expect(life.gone,true);
    final next=Life({'life':life.v},d(361));
    expect(next.unlocked,true);
    next.choose('forever',d(361));
    next.advance(d(2020),{},[],{});
    expect(next.puppy,false);
    expect(next.gone,false);
    expect(next.days,0);
    next.choose('grow',d(2020));
    expect(next.puppy,true);
    next.advance(d(5000),{},[],{});
    expect(next.puppy,false);
    expect(next.gone,false);
    expect(next.sick,false);
  });
  test('illness, care and free recovery',(){
    final pet=Life({},d(0))..choose('life',d(0));
    for(int i=1;i<=3;i++){pet.advance(d(i),{},[],{'dirty':true});}
    expect(pet.sick,true);
    expect(pet.limit,357);
    final branch=Life({'life':pet.v},d(3));
    pet.treat();
    expect(pet.sick,false);
    for(int i=4;i<=8;i++){
      pet.mark('food');pet.mark('walk');
      pet.advance(d(i),{},[],{});
      branch.advance(d(i),{},[],{'dirty':true});
    }
    expect(pet.gone,false);
    expect(branch.gone,true);
    expect(branch.days,lessThan(30));
  });
  test('growth has no death and can resume after life',(){
    final dog=Life({},d(0));
    dog.advance(d(500),{},[],{});
    expect(dog.gone,false);
    dog.choose('life',d(500));
    dog.advance(d(501),{},[],{});
    dog.choose('grow',d(501));
    dog.advance(d(1500),{},[],{});
    expect(dog.gone,false);
    expect(dog.mode,'grow');
  });
  testWidgets('farewell explains both modes and keeps journal',(t)async{
    final today=date(DateTime.now());
    final data=<String,RowData>{
      'profile':{'life':{'start':d(0),'last':today,'mode':'life','gone':true,'farewells':1,'memory':'思い出'}},
      today:{'weight':62.0},
    };
    await t.pumpWidget(Health(data,(k,r)async{}));
    await t.pump();
    expect(find.textContaining('解放されました'),findsOneWidget);
    expect(find.text(explanations['forever']!),findsOneWidget);
    expect(find.text(explanations['grow']!),findsOneWidget);
    await t.ensureVisible(find.text('ずっと一緒'));
    await t.tap(find.text('ずっと一緒'));
    await t.pumpAndSettle();
    await t.tap(find.text('迎える'));
    await t.pump();
    await t.pump(const Duration(milliseconds:500));
    await t.pump();
    expect(data[today]!['weight'],62.0);
    expect(data['profile']!['life']['mode'],'forever');
    expect(find.textContaining('茶々とのお別れ'),findsNothing);
    expect(find.textContaining('年齢固定'),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
