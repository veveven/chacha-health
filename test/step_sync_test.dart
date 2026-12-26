import 'package:chacha_health/main.dart';
import 'package:chacha_health/steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  testWidgets('review only changes the goal with consent',(t)async{
    final now=DateTime.now();
    final rows=<String,RowData>{
      for(int i=1;i<=7;i++)date(DateTime(now.year,now.month,now.day-i)):{'steps':3000},
      'profile':{'age':'65〜74歳','mute':true},
    };
    await t.pumpWidget(Health(rows,(k,v)async{}));
    await t.pump();
    await t.tap(find.text('記録'));await t.pump();await t.pump(const Duration(milliseconds:400));
    final accept=find.text('3500歩にする');
    await t.ensureVisible(accept);
    await t.pump();
    expect(rows['profile']!['acceptedGoal'],isNull);
    await t.tap(accept);
    await t.pump();
    await t.pump();
    expect(rows['profile']!['acceptedGoal'],3500);
    expect(accept,findsNothing);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('permission, walk, repeated sync and manual fallback',(t)async{
    t.view.physicalSize=const Size(360,800);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final today=date(DateTime.now());
    final rows=<String,RowData>{today:{'steps':125}};
    var granted=false;
    int calls=0;
    final bridge=t.binding.defaultBinaryMessenger;
    bridge.setMockMethodCallHandler(stepChannel,(call)async{
      calls++;
      if(!granted)return 'denied';
      if(call.method=='enable')return 'ok';
      return {today:3200};
    });
    addTearDown(()=>bridge.setMockMethodCallHandler(stepChannel,null));
    await t.pumpWidget(Health(rows,(k,v)async{}));
    await t.pump();
    expect(calls,0);
    Future<void> hit(Finder f)async{
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds:500));
      await t.pump();
    }
    await hit(find.text('設定'));
    await hit(find.text('歩数を自動取得'));
    expect(find.textContaining('歩数の許可がありません'),findsOneWidget);
    granted=true;
    await hit(find.text('歩数を自動取得'));
    expect(rows['profile']!['bond'],3);
    expect(rows['profile']!['stepData'][today],3200);
    expect(rows['profile']!['life']['walk'],true);
    expect(rows['profile']!['care']['potty'],0);
    await hit(find.text('ホーム'));
    expect(find.text('3200 歩'),findsOneWidget);
    await hit(find.text('記録'));
    await hit(find.byTooltip('歩数を更新'));
    expect(rows['profile']!['bond'],3);
    granted=false;
    await hit(find.byTooltip('歩数を更新'));
    expect(rows['profile']!['stepAuto'],false);
    await hit(find.text('ホーム'));
    expect(find.text('125 歩'),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
