import 'package:flutter/services.dart';

const stepChannel = MethodChannel('chacha/steps');
typedef StepMap = Map<String,dynamic>;

String walkPhrase(int steps) {
  if (steps >= 10000) return '今日はぐっすり眠れそうだね！';
  if (steps >= 8000) return 'すごい！今日は大冒険だね！';
  if (steps >= 5000) return 'いっぱい歩いたね！';
  if (steps >= 3000) return '一緒に歩くの、楽しいね！';
  return '今日はどこに行くの？';
}

class Steps {
  final StepMap p;
  Steps(this.p);
  bool get enabled => p['stepAuto']==true;
  int get reference => ['65〜74歳','75歳以上'].contains(p['age'])?6000:8000;
  bool get manualGoal => p['stepGoal']!=null;
  int get goal => p['stepGoal']??p['acceptedGoal']??reference;
  int? read(String day) => p['stepData']?[day];
  int? display(String day, int? manual) =>
      enabled ? read(day)??manual : manual??read(day);
  int get bond => p['bond']??0;
  int get bonus => bond~/3;
  List<String> dates(String day, bool recent){
    final today=DateTime.parse(day);
    final String start=p['stepStart']??day;
    return [
      for(int i=0;i<(recent?8:1);i++)
        DateTime.utc(today.year,today.month,today.day-i).toIso8601String().substring(0,10)
    ].where((key)=>key.compareTo(start)>=0).toList();
  }

  // Daily high-water marks prevent a repeat reward after corrections or reconnects.
  int credit(String day,int value){
    final int last=p['creditedDay']==day?p['credited']??0:0;
    final units=value~/1000;
    if(units<=last)return 0;
    p['creditedDay']=day;
    p['credited']=units;
    p['bond']=bond+units-last;
    return units-last;
  }
}

class WalkWeek {
  final Steps steps;
  final String day;
  final List<int> counts=[];
  WalkWeek(this.steps,this.day,Map journal){
    final now=DateTime.parse(day);
    for(int i=1;i<=7;i++){
      final d=DateTime.utc(now.year,now.month,now.day-i).toIso8601String().substring(0,10);
      final value=steps.display(d,journal[d]?['steps']);
      if(value!=null)counts.add(value);
    }
  }
  int? get average=>counts.isEmpty?null:(counts.reduce((a,b)=>a+b)/counts.length).round();
  int get hits=>counts.where((v)=>v>=steps.goal).length;
  bool get initial=>steps.p['reviewDay']==null;
  bool get due=>!steps.manualGoal && counts.length==7 && (initial ||
    DateTime.parse('${day}T00:00Z').difference(DateTime.parse("${steps.p['reviewDay']}T00:00Z")).inDays>=7);
  int get proposal {
    if(!due)return steps.goal;
    final cap=steps.reference;
    if(initial)return (average!+500).clamp(1,cap);
    if(hits>=6 && steps.goal<cap)return (steps.goal+500).clamp(1,cap);
    if(hits<=3)return (average!+500).clamp(1,steps.goal);
    return steps.goal;
  }
  StepMap decide(bool accept)=>{...steps.p,'reviewDay':day,'acceptedGoal':accept?proposal:steps.goal};
}

double? walkingKm(int? count,num? height)=>count==null||height==null?null:count*height*0.4/100000;
int? activityKcal(double? km,num? kg)=>km==null||kg==null?null:((3-1)*kg*km/4).round();
