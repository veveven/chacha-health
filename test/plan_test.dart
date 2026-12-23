import 'package:chacha_health/steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  const today='2026-12-08';
  Map rows(int hits)=>{for(int i=1;i<=8;i++)'2026-12-0$i':{'steps':i<=hits?4000:2000}};
  test('baseline excludes today and requires full data',(){
    final w=WalkWeek(Steps({}),today,rows(7));
    expect(w.average,4000);
    expect(w.proposal,4500);
    expect(w.steps.goal,8000);
    expect(Steps(w.decide(true)).goal,4500);
    expect(Steps(w.decide(false)).goal,8000);
    expect(WalkWeek(Steps({}),today,rows(7)..remove('2026-12-04')).due,false);
    expect(WalkWeek(Steps({'stepGoal':1234}),today,rows(7)).due,false);
    expect(Steps({'age':'65〜74歳'}).goal,6000);
    expect(Steps({'age':'75歳以上'}).goal,6000);
  });
  test('weekly review, no repeated prompts and age cap',(){
    final s=Steps({'acceptedGoal':4000,'reviewDay':'2026-12-01'});
    for(int n=0;n<=7;n++){
      final w=WalkWeek(s,today,rows(n));
      expect(w.proposal,n>=6?4500:n>=4?4000:w.average!+500);
      expect(WalkWeek(Steps(w.decide(true)),today,rows(n)).due,false);
    }
    final senior=Steps({'age':'75歳以上','stepAuto':true,'stepData':{for(final d in rows(7).keys)d:9500}});
    expect(WalkWeek(senior,today,rows(7)).proposal,6000);
  });
  test('distance and active calories',(){
    expect(walkingKm(5000,170),closeTo(3.4,.001));
    expect(activityKcal(3.4,60),102);
    expect(activityKcal(null,60),null);
    expect(walkingKm(1500,null),null);
  });
}
