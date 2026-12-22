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
  int get goal => p['stepGoal']??8000;
  int? read(String day) => p['stepData']?[day];
  int? display(String day, int? manual) =>
      enabled ? read(day)??manual : manual??read(day);
  int get bond => p['bond']??0;
  int get bonus => bond~/3;
  List<String> dates(String day, bool recent){
    final today=DateTime.parse(day);
    final String start=p['stepStart']??day;
    return [
      for(int i=0;i<(recent?7:1);i++)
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
