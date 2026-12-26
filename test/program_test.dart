import 'package:flutter/services.dart' show MethodChannel;
import 'package:chacha_health/program.dart';
import 'package:chacha_health/main.dart';
import 'package:chacha_health/habit_options.dart';
import 'package:chacha_health/wellness.dart';
import 'package:chacha_health/club.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('club data is not stored as plain profile fields',()async{
    const channel=MethodChannel('chacha/club');
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? encoded;
    messenger.setMockMethodCallHandler(channel,(call)async{
      if(call.method=='save'){encoded=call.arguments;return 'sealed';}
      return encoded;
    });
    addTearDown(()=>messenger.setMockMethodCallHandler(channel,null));
    final profile=<String,dynamic>{'club':{'secret':'test'},'years':40};
    final stored=await storeClub(profile);
    expect(stored,{'clubBox':'sealed','years':40});
    expect(await readClub(stored['clubBox']),profile['club']);
  });
  const d='2026-12-24';
  final p=<String,dynamic>{'height':165,'years':44,'initial':67,'goal':55,'autoFood':true,'autoMove':true};
  test('menus are optional, separate from personal slots and rotate',(){
    expect(DailyProgram({}, {},d).tasks,isEmpty);
    final plan=DailyProgram(p,{},d);
    expect(plan.tasks.length,4);
    expect(choices(p).length,5);
    expect(periodOf(p,'_meal2'),'晩');
    expect(plan.details['_meal0'],contains('ご飯'));
    expect(plan.details['_move'],contains('スクワット'));
    expect(DailyProgram(p,{},dayOffset(d,1)).details['_meal0'],isNot(plan.details['_meal0']));
    expect(DailyProgram({...p,'goal':40},{},d).food,false);
    expect(DailyProgram(p,{d:{'weight':55}},d).maintain,true);
    expect(DailyProgram({...p,'level':'標準','rope':true},{},dayOffset(d,1)).exercise,contains('縄跳び'));
    expect(DailyProgram(p,{},dayOffset(d,4)).rest,true);
  });
  test('only selected fields shared, separate member keys and replies',()async{
    final key=await invite();
    final data={'profile':p,d:{'weight':67,'sleep':8,'a':true},dayOffset(d,7):{'weight':88}};
    final snapshot=report(data,d,{'a':'朝 ・ 散歩'},true,false);
    expect(snapshot['checks'],isEmpty);
    expect(snapshot['weights'],{d:67});
    expect(report(data,d,{'a':'散歩'},false,true)['weights'],isEmpty);
    final token=await seal(key,'report',snapshot);
    final r=await unseal(key,'report',token,0);
    expect(r['weights'],{d:67});
    expect(r.containsKey('profile'),isFalse);
    await expectLater(unseal(await invite(),'report',token,0),throwsA(anything));
    await expectLater(unseal(key,'report',token,r['time']),throwsFormatException);
    await expectLater(unseal(key,'note',token,0),throwsFormatException);
    final note=await seal(key,'note',{'message':'今週もお疲れさま！'});
    expect((await unseal(key,'note',note,0))['message'],'今週もお疲れさま！');
  });
  testWidgets('daily meal checks and club roster on small phone',(t)async{
    t.view.physicalSize=const Size(360,800);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final data=<String,RowData>{'profile':{...p,'club':{'people':{'会員A':{'report':{'date':d,'weights':{d:67},'checks':{'朝 ・ 散歩':true}}}}}}};
    await t.pumpWidget(Health(data,(k,v)async{}));
    await t.pump();
    Future<void> hit(String label)async{
      final f=find.text(label).first;
      await t.ensureVisible(f);await t.pump();
      await t.tap(f);await t.pump();await t.pump(const Duration(milliseconds:420));
    }
    await hit('習慣');
    await hit(autoLabels['_meal0']!);
    expect(data[date(DateTime.now())]?['_meal0'],true);
    await hit('設定');
    await hit('ジム連携 ・ 試用版');
    expect(find.textContaining('担当者がいる方向け'),findsOneWidget);
    expect(find.text('記録を渡す'),findsOneWidget);
    await hit('トレーナー');
    expect(find.textContaining('会員ごとに最後に'),findsOneWidget);
    await hit('使い方 ・ 3つの手順');
    expect(find.text('返信を渡す'),findsOneWidget);
    expect(find.text('会員A'),findsOneWidget);
    expect(find.textContaining('習慣 1/1'),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
