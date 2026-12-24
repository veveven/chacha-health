import 'package:chacha_health/kitchen.dart';
import 'package:chacha_health/recipes.dart';
import 'package:chacha_health/program.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('320 named entries, no extra rice for noodles',(){
    final names=<String>{};
    for(int slot=0;slot<3;slot++){
      for(int i=0;i<rotation[slot].length;i++){
        final d=menuFor(i,slot,160,0);
        expect(names.add(d.title),isTrue,reason:d.title);
        expect(d.items.keys.where(noodles.contains).length+(d.items.containsKey('ご飯')?1:0),1);
        expect(d.items.values.every((n)=>n>0),isTrue);
      }
    }
    for(int i=0;i<30;i++)names.add(snackFor(i).title);
    for(final v in veg)for(final f in finishes)names.add('${v.$1}と${v.$2}の${f.$1}');
    expect(names.length,320);
  });
  test('disliked ingredients, pricing gates, seasons, no silent fallback',(){
    final rules=MenuRules({'avoid':['乳製品','卵類','キャベツ'],'fish':'魚介なし'},false);
    for(int i=0;i<100;i++){
      for(int slot=0;slot<4;slot++){
        final d=rules.choose(i,slot,160,0);
        expect(d.title,isNot(missing));
        expect(d.items.keys.any((key)=>RegExp('乳|チーズ|バター|卵|ヨーグルト|キャベツ').hasMatch(key)||fishPattern.hasMatch(key)),false);
      }
    }
    expect(MenuRules({'avoid':allFoods.toList()},false).choose(0,1,160,0).title,missing);
    final prefs={'fast':true,'reuse':true,'budget':true};
    final free=MenuRules(prefs,false),premium=MenuRules(prefs,true);
    final vegetables=<String>{};
    for(int i=0;i<7;i++){
      for(int slot=0;slot<3;slot++){
        expect(free.choose(i,slot,160,0).title,menuFor(i,slot,160,0).title);
        final d=premium.choose(i,slot,160,0);
        expect(premium.quick(rotation[slot].firstWhere((e)=>e.name==d.title)),true);
        vegetables.add(d.accompaniments.split(' ・ ').firstWhere((s)=>s.contains('と')).split('の').first);
      }
    }
    expect(vegetables.length,lessThanOrEqualTo(3));
    expect(MenuRules({'season':true},false).choose(0,3,160,0).title,contains('みかん'));
  });
  testWidgets('settings, favorite and one free reroll persist together',(t)async{
    final values=<String,dynamic>{};
    final p=DailyProgram({'autoFood':true,'initial':67,'goal':55,'height':165,'years':40},{},'2026-12-24');
    await t.pumpWidget(MaterialApp(home:Kitchen(p,(v)async{values.addAll(v);return true;})));
    Future<void> hit(Finder f)async{await t.ensureVisible(f);await t.tap(f);await t.pumpAndSettle();}
    await hit(find.byTooltip('献立の設定'));
    await hit(find.text('季節の食材を優先'));
    await hit(find.text('献立に反映する'));
    expect(values['menuPrefs']['season'],true);
    await hit(find.text('しらす丼'));
    await hit(find.text('お気に入り'));
    expect(values['cookbook'].length,1);
    await hit(find.text('再抽選（無料で1日1回）'));
    expect(values['lastDraw'],p.day);
    expect(values['draws']['${p.day}/0'],1);
    final next=DailyProgram({...p.p,...values},{},p.day);
    expect(next.dish(0).title,isNot('しらす丼'));
    await hit(find.text(next.dish(0).title));
    expect(find.text('本日の無料分は使用済み'),findsOneWidget);
  });
}
