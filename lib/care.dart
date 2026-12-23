import 'dart:math';

typedef Data = Map<String,dynamic>;
int recoveryGoal(int count) => count <= 3 ? max(count,1) : count <= 5 ? 3 : count <= 8 ? 4 : 6;
class Care {
  final Data v;
  static const hour=3600000;
  Care(Data profile, DateTime now): v=Map<String,dynamic>.from(profile['care']??{}) {
    final end=now.millisecondsSinceEpoch~/60000*60000;
    int cursor=min<int>(v['tick']??end,end);
    // Ignore long periods beyond the point of saturation.
    cursor=max(cursor,end-72*hour);
    while(cursor+60000<=end){
      final d=DateTime.fromMillisecondsSinceEpoch(cursor);
      cursor+=60000;
      if(cursor<=n('awake')) continue;
      if(night(d)){
        if(n('debt')>0) add('debt',-1);
        continue;
      }
      if(n('debt')>0 && d.minute<25) add('debt',-1);
      v['apart']=min(960,n('apart')+1);
      for(final key in ['food','walk','play','snack','potty']){
        add(key,1);
      }
      if(n('potty')>=480){
        v['dirty']=true;
        v['potty']=0;
        mood(-20);
      }
      if(n('walk')%60==0 && n('walk')>=480) mood(-3);
      if(n('food')%60==0 && n('food')>=360) mood(-5);
      if(n('play')%60==0 && n('play')>=360) mood(-3);
      if(n('snack')%240==0 && n('snack')>=720) mood(-1);
      if(d.minute==0 && dirty) mood(-5);
    }
    v['tick']=cursor;
  }
  int n(String k)=>v[k]??0;
  void add(String k,int amount)=>v[k]=n(k)+amount;
  int get loneliness=>(n('apart')*100~/720).clamp(0,100);
  int get hunger=>(n('food')*100~/480).clamp(0,100);
  bool get lonely=>loneliness>=50;
  List<int> recent(DateTime now)=>List<int>.from(v['treatTimes']??[])
    .where((ms)=>ms>now.millisecondsSinceEpoch-4*hour&&ms<=now.millisecondsSinceEpoch).toList();
  bool get dirty=>v['dirty']==true;
  bool get locked=>v['locked']==true;
  bool get bed=>v['bed']==true;
  static bool night(DateTime d)=>d.hour>=22||d.hour<6;
  bool asleep(DateTime d)=>v['forceSleep']==true||d.millisecondsSinceEpoch>=n('awake') &&
      (night(d)|| (n('debt')>0 && d.minute<25));
  void mood(int change){
    if(locked)return;
    v['mood']=((v['mood']??80)+change).clamp(0,100);
    if(n('mood')==0)v['locked']=true;
  }
  // Count only distinct checked habits since the start of this strike.
  int recovery(Map<String,Data> journal,String today,Iterable<String> ids){
    if(!locked)return 0;
    v['since']??=today;
    v['existing']??=ids.where((id)=>journal[today]?[id]==true).toList();
    int count=0;
    for(final e in journal.entries){
      if(e.key=='profile'||e.key.compareTo(v['since'])<0||e.key.compareTo(today)>0)continue;
      for(final id in ids){
        if(e.value[id]==true && !(e.key==v['since'] && v['existing'].contains(id)))count++;
      }
    }
    if(count>=recoveryGoal(ids.length)){
      v.remove('since');v.remove('existing');v['locked']=false;v['mood']=70;
      say('ありがとう。もう仲直りだよ！');
    }
    return count;
  }
  void say(String text){
    v['line']=text;v['until']=n('tick')+60000;
  }
  String line(DateTime d){
    if(asleep(d))return 'すぅ… すぅ…';
    if(n('until')>n('tick'))return v['line'];
    if(loneliness>=90)return 'さみしかったな… 少しそばにいてくれる？';
    if(hunger>=85)return 'おなかぺこぺこ。ごはんが食べたいよ。';
    if(lonely)return locked?'さみしいな… そばにいてほしい。':'さみしいな。もっと遊んでほしいな。';
    if(dirty)return 'おうちでしちゃった…お掃除してほしいな。';
    if(locked)return '今は遊びたくないよ…';
    if(n('potty')>=400)return 'もう我慢できないよ。お外に行こう！';
    final wants=[
      if(n('food')>=240)'おなかすいたなぁ。ごはん、まだ？',
      if(n('walk')>=180)'そろそろお散歩に行きたいな。',
      if(n('play')>=120)'ねえ、ちょっと遊んでほしいな。',
      if(n('snack')>=420)'おやつの時間かな？',
    ];
    if(wants.isNotEmpty)return wants[d.minute%wants.length];
    return n('debt')>0?'ふぁ〜、まだちょっと眠いな。':'今日は何して過ごそうか？';
  }
  void act(String key,DateTime now){
    if(key=='stay'){
      v['apart']=0;
      v['play']=0;
      say('隣にいてくれて、ほっとしたよ。');
      return;
    }
    if(key=='play'&&!locked||key=='walk')v['apart']=0;
    if(key=='food'||key=='clean'&&dirty)v['apart']=max(0,n('apart')-180);
    if(key=='wake'){
      v.remove('forceSleep');
      v['awake']=now.millisecondsSinceEpoch+5*60000;
      v['debt']=min(360,n('debt')+90);mood(-15);say('起きちゃったよ…眠いのに。');
    }else if(key=='clean'){
      if(!dirty)return;
      v['dirty']=false;mood(5);say('きれいになったね！');
    }else if(key=='walk'){
      v['walk']=v['potty']=0;mood(10);say('お外ですっきり！');
    }else if(key=='play'){
      if(locked){say('今は遊びたくないよ！');return;}
      v['play']=0;mood(8);say('もう一回遊ぼう！');
    }else if(key=='food'){
      v['food']=0;mood(8);say('ごちそうさま！');
    }else if(key=='jerky'||key=='bone'){
      if(n(key)<1)return;
      v['treatTimes']=[...recent(now),now.millisecondsSinceEpoch];
      add(key,-1);v['snack']=0;v['food']=max(0,n('food')-60);
      mood(5);say(recent(now).length>=2?'おやつはもう十分だよ。':'おいしかった！');
    }
  }
  void reward(String key){
    if(key=='bed'){v['bed']=true;return;}
    if(key=='bone'){
      if(n('half')==0){v['half']=1;return;}
      v['half']=0;
    }
    add(key,1);
  }
}
