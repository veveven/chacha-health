import 'package:chacha_health/nutrition.dart';
import 'package:chacha_health/recipes.dart';
import 'package:chacha_health/records.dart';
import 'package:chacha_health/guide.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('all planned foods map to nutrient rows and no partial totals',(){
    for(int i=0;i<300;i++){
      final dishes=[for(int s=0;s<4;s++)menuFor(i,s,160,0)];
      for(final d in dishes){expect(d.items.keys.where((k)=>!nutrients.containsKey(k)),isEmpty);}
      expect(estimate(dishes)!.first,greaterThan(0));
    }
    expect(estimate([menuFor(1,1,160,3)]),isNull);
    expect(estimate([Dish('rice',{'ご飯':100},[],'')])!.first,156);
  });
  final data=<String,Map<String,dynamic>>{
    'profile':{'nickname':'サンプル','stepAuto':true,'stepData':{'2026-12-24':500},'monthly':true,'paidSlots':true,'club':{'invite':'test'},'nightVisual':true,'life':{'start':'2026-12-01','last':'2026-12-24','reflection':true}},
    '2026-12-24':{'weight':66.5,'sleep':7,'steps':512,'walk':true},
    '2026-12-23':{'weight':67},
  };
  test('encrypted portable journal excludes permissions, purchases and club',()async{
    final (file,key)=await archive(data);
    expect(file, isNot(contains('サンプル')));
    final restored=await unarchive(file,key);
    expect(restored,portable(data));
    expect(restored['profile']!.keys,unorderedEquals(['nickname','life']));
    expect(restored['profile']!['life']['reflection'],false);
    expect(data['profile']!['life']['reflection'],true);
    final other=await archive(data);
    await expectLater(unarchive(file,other.$2),throwsA(anything));
    await expectLater(unarchive(file.substring(0,file.length-6),key),throwsA(anything));
  });
  test('CSV is ordered and includes only weight',(){
    expect(csvOf(data),'\ufeff日付,体重(kg)\r\n2026-12-23,67\r\n2026-12-24,66.5\r\n');
    expect(validDay('2026-02-30'),false);
    expect(unsafeGoal(165,40,40),true);
    expect(unsafeGoal(165,40,55),false);
  });
}
