import 'package:chacha_health/steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('daily aggregate never adds manual data and remains reversible',(){
    final p=<String,dynamic>{'stepAuto':true,'stepData':{'2026-12-21':3600}};
    final steps=Steps(p);
    expect(steps.goal,8000);
    expect(steps.display('2026-12-21',2500),3600);
    expect(steps.display('2026-12-22',200),200);
    p['stepAuto']=false;
    expect(steps.display('2026-12-21',2500),2500);
    expect(steps.display('2026-12-21',null),3600);
  });
  test('credits only new walking thresholds, even on corrections',(){
    final p=<String,dynamic>{};
    final s=Steps(p);
    expect(s.credit('a',999),0);
    expect(s.credit('a',2300),2);
    expect(Steps(p).credit('a',2300),0);
    expect(s.credit('a',800),0);
    expect(s.credit('a',3000),1);
    expect(s.bonus,1);
    expect(s.credit('b',1000),1);
    expect(s.bond,4);
  });
  test('today plus seven days since opt-in',(){
    final s=Steps({'stepStart':'2026-12-30'});
    expect(s.dates('2027-01-01',true),['2027-01-01','2026-12-31','2026-12-30']);
    expect(s.dates('2027-01-12',true).length,8);
    expect(s.dates('2027-01-12',false),['2027-01-12']);
  });
}
