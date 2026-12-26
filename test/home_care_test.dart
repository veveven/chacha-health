import 'package:chacha_health/main.dart';
import 'package:chacha_health/meal.dart';
import 'package:chacha_health/wellness.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  testWidgets('meal and snack visible on small home without scrolling',(t)async{
    t.view.physicalSize=const Size(320,640);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final data=<String,RowData>{'profile':{'care':{'awake':DateTime.now().millisecondsSinceEpoch+3600000,'jerky':1}}};
    await t.pumpWidget(Health(data,(k,v)async{}));await t.pump();
    Future<void> tap(String label)async{
      await t.tap(find.text(label));await t.pump();await t.pump(const Duration(milliseconds:500));await t.pump();
    }
    for(final s in ['ごはん','おやつ','茶々のようす','散歩']){
      expect(find.text(s).hitTestable(),findsOneWidget);
    }
    void meal(String kind){
      expect(t.widget<Meal>(find.byType(Meal)).kind,kind);
      expect(t.getTopLeft(find.byType(Meal)).dy,greaterThan(55));
      expect(t.getBottomRight(find.byType(Meal)).dy,lessThan(560));
    }
    await tap('ごはん');meal('food');
    await t.pump(const Duration(seconds:4));
    await tap('おやつ');await tap('あげる');
    await t.pump(const Duration(milliseconds:100));
    meal('jerky');
    expect(data['profile']!['care']['jerky'],0);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('recent measurement is shared without filling today',(t)async{
    final today=date(DateTime.now());
    final data=<String,RowData>{
      'profile':{'height':170,'initial':70,'goal':62,'years':39,'coachMode':'かんたん記録'},
      dayOffset(today,1):{'weight':68.5},
    };
    await t.pumpWidget(Health(data,(k,v)async{}));await t.pump();
    Future<void> hit(String s)async{
      final f=find.text(s);await t.ensureVisible(f);await t.pump();
      await t.tap(f);await t.pump();await t.pump(const Duration(milliseconds:500));await t.pump();
    }
    await hit('設定');
    expect(find.text('開始時の体重'),findsNothing);
    expect(find.text('身長'),findsNothing);
    await hit('記録スタイルとプロフィールを変更');
    expect(find.text('68.5 kg'),findsOneWidget);
    expect(find.text('170'),findsOneWidget);
    await hit('記録を始める');
    expect(data[today]?['weight'],isNull);
    expect(data['profile']!['height'],170);
    expect(data['profile']!['initial'],70);
    await t.pumpWidget(const SizedBox());
  });
}
