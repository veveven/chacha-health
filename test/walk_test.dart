import 'package:chacha_health/walk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('outdoor route',(){
    expect(trail(-1),0);
    for(final id in [0,5,15,30]){expect(trail(id),id);}
  });
  testWidgets('walk and replay on a small phone',(t)async{
    t.view.physicalSize=const Size(360,720);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for(final id in [0,5,15,30]){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Walk(id,1,key:ValueKey(id)))));
      await t.pump();
      for(int i=1;i<=26;i++){
        await t.pump(const Duration(milliseconds:500));
        if(i==9&&id==5)expect(find.text('くんくん…'),findsOneWidget);
        if(i==11&&id==5)expect(find.textContaining('びっくり'),findsOneWidget);
        if(i==8&&id==30)expect(find.text('ぱくっ！'),findsOneWidget);
        if(i==15&&id==30)expect(find.textContaining('ふかふか'),findsOneWidget);
        if(i==22&&id==30)expect(find.textContaining('ぶるぶる'),findsOneWidget);
        if(i==8&&(id==0||id==15))expect(find.textContaining('葉っぱ'),findsOneWidget);
        expect(t.takeException(),isNull);
      }
      await t.tap(find.text('もう一度'));
      await t.pump();
      expect(find.text('おさんぽ、行こう！'),findsOneWidget);
    }
    await t.pumpWidget(const SizedBox());
  });
}
