import 'package:flutter/material.dart';
import 'wellness.dart' show previousDate;

const autoLabels={
  '_meal0':'朝食を献立の目安に沿って食べた',
  '_meal1':'昼食を献立の目安に沿って食べた',
  '_meal2':'夕食を献立の目安に沿って食べた',
  '_move':'今日の運動を行った',
};
const mealPeriods={'_meal0':'朝','_meal1':'昼','_meal2':'晩'};
const workouts=['軽め','標準'];

class DailyProgram{
  final Map p;
  final String day;
  final num? current;
  DailyProgram(this.p,Map data,this.day):current=data[day]?['weight']??data[previousDate(data,day)]?['weight']??p['initial'];
  String? get reason{
    final int? age=p['years'];
    final num? h=p['height'],goal=p['goal'];
    if(age==null||h==null||current==null||goal==null)return '設定で年齢・身長、ホームで体重と目標を入力してください。';
    if(age<18||age>=65)return 'この献立例は18〜64歳向けです。';
    final min=(age<50?18.5:20.0)*h*h/10000;
    if(current!<min||goal<min)return '現在または目標の体重が年齢別のBMI目安の下限を下回るため、減量用の献立は休止します。';
    if(goal>current!+1)return '増量には対応していません。目標を確認してください。';
    return null;
  }
  bool get food=>p['autoFood']==true&&reason==null;
  bool get move=>p['autoMove']==true;
  bool get active=>food||move;
  bool get maintain=>food&&current!<=p['goal'];
  Map<String,String> get tasks=>{
    if(food)for(final id in mealPeriods.keys)id:autoLabels[id]!,
    if(move)'_move':rest?'体を休めた':autoLabels['_move']!,
  };
  int get weekday=>DateTime.parse(day).weekday-1;
  bool get rest=>weekday==6;
  String get exercise{
    final full=p['level']=='標準';
    final n=full?8:4;
    switch(weekday){
      case 0:case 3:
        return '壁腕立て伏せ $n回、椅子スクワット $n回、椅子に座って腹筋を意識し片膝上げ 左右各$n回。各1セット。息を止めず、種目の間は十分に休憩。';
      case 2:case 5:
        return full&&p['rope']==true?'縄跳びを10秒、歩いて50秒を3回。ひざや腰に不安がある日は足踏みに変更。':'その場で足踏み30秒、休憩30秒を${full?5:3}回。';
      case 6:return '今日は休養日。運動を休み、疲れが残っていないか確認しましょう。';
      default:return '会話できる速さで${full?15:5}分歩きましょう。短い時間に分けても大丈夫です。';
    }
  }
  // Portion examples, independent of deadlines and the size of the weight gap.
  Map<String,String> get details{
    final result=<String,String>{};
    if(food){
      final rice=(p['moreRice']==true?200:160)+(maintain?20:0);
      final i=weekday;
      final breakfast=['納豆 45g','ゆで卵 50g','豆腐 100g','しらす 25g','卵焼き 60g','納豆 45g','豆腐 100g'][i];
      final lunch=['鶏もも肉のソテー 90g','豚しゃぶ 90g','鶏むね肉の照り焼き 90g','豚肉の生姜焼き 90g','鶏もも肉の蒸し焼き 90g','牛赤身の炒め物 90g','鶏むね肉のソテー 90g'][i];
      final dinner=['鮭の塩焼き 80g','さばの味噌煮 80g','たらのホイル焼き 90g','ぶりの照り焼き 80g','あじのグリル 80g','鮭の蒸し焼き 80g','さばの塩焼き 80g'][i];
      const vegetables=['キャベツとにんじん','ブロッコリーとトマト','小松菜と玉ねぎ','白菜とねぎ','ほうれん草とにんじん','かぼちゃといんげん','なすとピーマン'];
      result['_meal0']='ご飯 $rice g ・ $breakfast\n${vegetables[i]}の温野菜 100g、牛乳 200g';
      result['_meal1']='ご飯 ${rice+20} g ・ $lunch\n${vegetables[(i+2)%7]}のソテー 140g';
      result['_meal2']='ご飯 $rice g ・ $dinner\n${vegetables[(i+4)%7]}の蒸し野菜 140g';
    }
    if(move)result['_move']=exercise;
    return result;
  }
  String get snack=>['バナナ 100g','りんご 150g','みかん 150g','キウイ 100g','バナナ 100g','りんご 150g','オレンジ 150g'][weekday]+' と無糖ヨーグルト 100g';
}

class PlanOptions extends StatelessWidget{
  final DailyProgram plan;
  final void Function(String,dynamic)? update;
  const PlanOptions(this.plan,this.update,{super.key});
  @override
  Widget build(BuildContext context){
    final p=plan.p;
    Widget toggle(String key,String label,String note,{String? warning}){
      final enabled=p[key]==true;
      return SwitchListTile(title:Text(label),subtitle:Text(note),value:enabled,
        onChanged:update==null?null:(v)async{
          if(v&&warning!=null){
            final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
              scrollable:true,title:Text(label),content:Text(warning),actions:[
                TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('戻る')),
                FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('確認してオンにする'))]));
            if(ok!=true||!context.mounted)return;
          }
          update?.call(key,v);
        });
    }
    return ExpansionTile(leading:const Icon(Icons.calendar_month_outlined),title:const Text('食事・運動の自動作成'),
      subtitle:Text(plan.active?'今日の習慣に追加中 ・ 登録枠の消費なし':'任意・無料。毎日の献立や運動を習慣に追加'),
      children:[
        toggle('autoFood','献立を自動作成','朝・昼・晩と間食の例。朝昼晩の3項目を追加します。',
          warning:'18〜64歳の健康な成人向けの分量例です。妊娠・授乳中、食事制限や治療中、摂食障害のある方は利用を控え、専門家に相談してください。アレルギーには対応していません。個別の必要量を計算した献立ではありません。'),
        if(plan.reason!=null)Padding(padding:const EdgeInsets.all(12),child:Text(plan.reason!)),
        if(p['autoFood']==true)toggle('moreRice','主食を多めにする','よく動く日など、食事ごとにご飯を40g追加します。'),
        toggle('autoMove','運動を自動作成','曜日に合わせて筋トレ、歩行、休養を組み合わせます。',
          warning:'健康な成人向けの例です。運動制限、持病、痛み、妊娠・出産後など不安がある場合は医師に相談してください。準備運動を行い、胸痛、息苦しさ、めまい、痛みが出たら中止してください。'),
        if(plan.move)...[
          SegmentedButton<String>(segments:[for(final v in workouts)ButtonSegment(value:v,label:Text(v))],
            selected:{p['level']=='標準'?'標準':'軽め'},onSelectionChanged:update==null?null:(v)=>update!('level',v.first)),
          if(p['level']=='標準')toggle('rope','縄跳びを取り入れる','慣れている方向け。水・土の足踏みを置き換えます。'),
        ],
        const Padding(padding:EdgeInsets.all(16),child:Text('参考　農林水産省「食事バランスガイド」、厚生労働省「日本人の食事摂取基準（2025年版）」「健康づくりのための身体活動・運動ガイド2023」。分量や回数はアプリ独自の例です。',style:TextStyle(fontSize:12))),
      ]);
  }
}
