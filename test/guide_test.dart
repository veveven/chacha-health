import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/main.dart';
import 'package:chacha_health/guide.dart';
import 'package:chacha_health/program.dart';
import 'package:chacha_health/weekly.dart';
import 'package:chacha_health/steps.dart';
import 'package:chacha_health/wellness.dart';
import 'package:chacha_health/benefits.dart';

void main(){
  const end='2026-12-27';
  final profile=<String,dynamic>{'years':42,'height':165,'initial':67,'goal':55,
    'level':'標準','autoFood':true,'autoMove':true,'monthly':true};
  test('calendar weeks ignore missing days and compare matching weekdays',(){
    final rows=<String,RowData>{end:{'weight':62,'targets':['x','y'],'x':true},'2026-12-22':{'weight':64},
      '2026-12-15':{'weight':66},'2026-12-20':{'weight':60}};
    final w=WeekLog(end,rows,Steps({}));
    expect(w.start,'2026-12-21');
    expect(w.percent,'50%');
    expect(w.tracked,1);
    expect(w.delta,0);
    expect(WeekLog('2026-12-22',rows,Steps({})).delta,-2);
    expect(WeekLog('2027-01-01',{},Steps({})).percent,'—');
    expect(w.trend,contains('そろうと'));
    final many={for(int i=0;i<28;i++)dayOffset(end,i):{'weight':64}};
    expect(WeekLog(end,many,Steps({})).trend,contains('変化が小さい'));
  });
  test('plans respond to experience, restrictions, weekly completion and purchase type',(){
    const start='2026-12-21';
    final data={for(int i=1;i<=7;i++)dayOffset(start,i):{'_move':false},start:{'swap1':2}};
    final plan=DailyProgram(profile,data,start);
    expect(plan.ease,true);
    expect(plan.exercise,contains('壁腕立て'));
    expect(plan.details['_meal1'],contains('コンビニ'));
    expect(DailyProgram({...profile,'lowImpact':true},{},start).exercise,contains('椅子に座って'));
    expect(DailyProgram({...profile,'restricted':true},{},start).active,false);
    final legacy={...profile,'paidSlots':true,'monthly':false};
    expect(DailyProgram(legacy,data,start).details['_meal1'],isNot(contains('コンビニ')));
    expect(premiumAccess(legacy),true);
    expect(premiumAccess(profile),true);
    expect(premiumAccess({'monthly':false}),false);
  });
  testWidgets('choose simple, switch to guided and keep weights',(t)async{
    t.view.physicalSize=const Size(360,800);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final data=<String,RowData>{};
    await t.pumpWidget(Health(data,(k,v)async{}));
    Future<void> wait()async{await t.pump();await t.pump(const Duration(milliseconds:450));await t.pump();}
    Future<void> hit(Finder f)async{
      await wait();await t.ensureVisible(f);await wait();await t.tap(f);await wait();
    }
    await wait();
    await hit(find.text(simpleMode));
    for(final e in {'weight':'67','goal':'55'}.entries){
      await hit(find.byKey(ValueKey(e.key)));
      await t.enterText(find.descendant(of:find.byType(AlertDialog),matching:find.byType(TextFormField)),e.value);
      await hit(find.text('保存'));
    }
    await t.ensureVisible(find.byKey(const ValueKey('height')));
    await t.enterText(find.byKey(const ValueKey('height')),'165');
    FocusManager.instance.primaryFocus?.unfocus();await wait();
    await hit(find.text('記録を始める'));
    expect(data['profile']!['coachMode'],simpleMode);
    await hit(find.text('設定'));
    await hit(find.text('記録スタイルとプロフィールを変更'));
    await hit(find.text(coachMode));
    expect(find.text('165'),findsOneWidget);
    expect(find.text('67 kg'),findsOneWidget);
    for(final e in {'years':'42'}.entries){
      final f=find.byKey(ValueKey(e.key));
      await t.ensureVisible(f);await t.pump();
      await t.enterText(f,e.value);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await wait();
    await hit(find.byType(Checkbox));
    expect(t.widget<Checkbox>(find.byType(Checkbox)).value,isTrue);
    await hit(find.text('今日のプランを作る'));
    expect(data['profile']!['coachMode'],coachMode);
    expect(data[date(DateTime.now())]!['weight'],67);
    expect(find.text(autoLabels['_meal0']!),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
