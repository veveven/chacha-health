import 'dart:math' as math;
import 'care.dart';

const modes = {
  'life': 'いのちモード',
  'forever': 'ずっと一緒',
  'grow': '成長モード',
};
const explanations = {
  'life': '子犬から成長し、年を重ねます。体調を崩すことがあり、いつかお別れが訪れます。',
  'forever': 'いつもの成犬の姿で暮らします。年齢は進まず、病気や寿命はありません。',
  'grow': '子犬から成犬へ育つ姿を楽しめます。お世話は続きますが、病気や寿命によるお別れはありません。',
};

class Life {
  final Data v;
  Life(Data profile,String today): v=Map<String,dynamic>.from(profile['life']??{}){
    v['start']??=today;
    v['last']??=today;
    if(!modes.containsKey(v['mode'])||(!unlocked&&v['mode']=='forever'))v['mode']='grow';
  }
  int n(String k)=>v[k]??0;
  String get mode=>v['mode'];
  bool get gone=>v['gone']==true;
  bool get unlocked=>n('farewells')>0;
  bool get upset=>!gone&&v['upset']==true;
  bool get sick=>upset||mode=='life'&&!gone&&v['sick']==true;
  int get fear=>v['unresolved']==true?100:(n('stress')*100~/6).clamp(0,100);
  void settle(int now){
    if(now-n('lastRough')>45000&&!gone&&v['reflection']!=true)v['stress']=0;
  }
  void snack(int count){
    if(!gone&&count>=3)v['upset']=true;
  }
  int get days=>n('days');
  bool get senior=>mode=='life'&&days>=132;
  bool get afraid=>!gone&&(n('stress')>=4||v['unresolved']==true);
  bool get darkEnding=>gone&&v['unresolved']==true;
  bool get puppy=>mode!='forever' && days<24;
  String get age=>mode=='forever'?'成犬': '${days~/12}歳${days%12}か月';
  String get stage=>puppy?'子犬':mode=='life'&&days>=132?'シニア':'成犬';
  String get label=>mode=='forever'?'茶々 ・ 成犬（年齢固定）':'茶々　$age ・ $stage';
  int get limit=>math.max(1,360-n('lost'));
  void disturb(int now){
    if(gone||v['reflection']==true)return;
    final last=n('lastRough');
    if(now-last>45000||now<last)v['stress']=0;
    v['lastRough']=now;
    v['stress']=math.min(mode=='life'?6:5,n('stress')+1);
    if(n('stress')>=6){
      v['reflection']=true;
      v['unresolved']=true;
    }
  }
  void mark(String action){
    if(gone)return;
    if(action=='walk'||action=='food'){
      v[action]=true;
      v['stress']=0;
      v['unresolved']=false;
    }
  }

  void advance(String today,Map<String,Data> journal,Iterable<String> habits,Data previousCare){
    if(gone)return;
    final String last=v['last'];
    final span=DateTime.parse('${today}T00:00:00Z').difference(DateTime.parse('${last}T00:00:00Z')).inDays;
    if(span<=0)return;
    v['last']=today;
    if(mode=='life'){
      // Evaluate only the last observed day; never multiply neglect by time away.
      final row=journal[last]??{};
      final ids=(row['targets'] as List?)??habits.toList();
      final rate=ids.isEmpty?0.0:ids.where((k)=>row[k]==true).length/ids.length;
      final dirty=previousCare['dirty']==true;
      final fed=v['food']==true, walked=v['walk']==true;
      final delta=(fed?5:-9)+(walked?6:-9)+(dirty?-10:3)+(rate*6).round();
      final int health=v['health']??90;
      final next=(health+delta).clamp(0,100);
      v['health']=next;
      if(v['sick']==true){
        if(next>=65){
          v['sick']=false;
          v['critical']=false;
        }else if(next==0 && !walked && !fed){
          if(v['critical']==true){
            v['days']=math.min(days+1,limit);
            _farewell(today);
            return;
          }
          v['critical']=true;
        }else{
          v['critical']=false;
        }
      }else if(next<42){
        v['sick']=true;
        v['lost']=math.min(n('lost')+3,math.max(0,360-days-1));
      }
      v['days']=math.min(days+span,limit);
      if(days>=limit)_farewell(today);
    }else if(mode=='grow'){
      v['days']=math.min(days+span,math.max(36,days));
    }
    v.remove('food');
    v.remove('walk');
  }
  void treat(){
    if(!sick)return;
    v.remove('upset');
    if(mode!='life'||v['sick']!=true)return;
    v['health']=85;
    v['critical']=false;
    v['sick']=false;
  }
  void _farewell(String today){
    v['gone']=true;
    if(v['unresolved']==true)v['reflection']=true;
    v['farewells']=n('farewells')+1;
    v['memory']="${v['start']} 〜 $today　$age";
  }
  void choose(String next,String today){
    if(!modes.containsKey(next)||(!unlocked&&next=='forever'))return;
    if(gone){
      final count=n('farewells');
      final memory=v['memory'];
      v.clear();
      v.addAll({'start':today,'memory':memory,'farewells':count});
    }
    v['last']=today;
    if(v['mode']!=next){v.remove('unresolved');v.remove('stress');}
    v['mode']=next;
  }
}
