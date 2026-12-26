import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/atelier.dart';
import 'package:chacha_health/outfit.dart';
import 'package:chacha_health/threshold.dart';

void main(){
  test('reward and premium ownership are independent',(){
    for(int i=0;i<1;i++){
      final p=<String,dynamic>{keys[i]:1};
      expect(Outfit.read(p).at(i),0);
      p['gift${keys[i]}']=true;
      expect(Outfit.read(p).at(i),1);
      p[keys[i]]=2;
      expect(Outfit.read(p).at(i),0);
      p['paidSlots']=true;
      expect(Outfit.read(p).at(i),2);
    }
    expect(Outfit.read({'care':{'bed':true}}).bedding,1);
    expect(Outfit.read({'luxury':true,'paidSlots':true}).bedding,2);
  });
  test('hinges stay on the frame throughout travel',(){
    for(final w in [36.0,44.0,53.0,66.0]){
      final transform=doorProjection(w);
      for(final p in [const Offset(198,130),const Offset(202,380)]){
        expect((MatrixUtils.transformPoint(transform,p)-p).distance,lessThan(.01));
      }
      expect(MatrixUtils.transformPoint(transform,const Offset(234,130)).dx,closeTo(198+w,.01));
    }
  });
  testWidgets('fitting preview is reversible and keeps inventory intact',(t)async{
    t.view.physicalSize=const Size(360,800);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final profile=<String,dynamic>{};
    await t.pumpWidget(MaterialApp(home:Scaffold(body:FittingRoom(profile,1,true,false,null))));
    for(int index=0;index<1;index++){
      expect(find.text('茶々のベッド'),findsOneWidget);
      await t.pump();
      await t.pump(const Duration(milliseconds:300));
      for(int tier=1;tier<=2;tier++){
        final tile=find.text(looks[index][tier]);
        await t.ensureVisible(tile);
        await t.pump();
        await t.tap(tile);
        await t.pump();
        expect(find.text(tier==1?'テスト広告を1回見て入手':'茶々プラスの詳細'),findsOneWidget);
        expect(profile,isEmpty);
      }
    }
    await t.pumpWidget(const SizedBox());
  });
}
