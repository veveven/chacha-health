import 'package:flutter/material.dart';
import 'wellness.dart';
import 'steps.dart';

class WeekLog{
  final String today;
  final Map data;
  final Steps steps;
  final int back;
  WeekLog(this.today,this.data,this.steps,[this.back=0]);
  late final int weekday=DateTime.parse(today).weekday;
  late final String start=dayOffset(today,weekday-1+7*back);
  late final int length=back==0?weekday:7;
  late final String end=dayOffset(start,1-length);
  Series series(String field,[int before=0])=>Series(data,steps,dayOffset(end,7*before),length,field);
  late final Series weights=series('weight'),previous=series('weight',1);
  double? get delta=>weights.count==0||previous.count==0?null:weights.mean!-previous.mean!;
  late final dates=weights.days;
  (int,int) tally(String date){
    final r=data[date];
    final targets=(r?['targets'] as List?)?.toSet()??<dynamic>{};
    return (targets.where((id)=>r[id]==true).length,targets.length);
  }
  int get achieved=>dates.fold<int>(0,(v,d)=>v+tally(d).$1);
  int get total=>dates.fold<int>(0,(v,d)=>v+tally(d).$2);
  int get tracked=>dates.where((d)=>tally(d).$2>0).length;
  String get percent=>total==0?'—':'${(achieved*100/total).round()}%';
  String get letter{
    if(total==0&&weights.count==0&&series('steps').count==0&&series('sleep').count==0)return 'まずは今日の記録をひとつ。ここから一緒に始めよう。';
    final parts=<String>[
      if(weights.count>0)'${weights.count}日、体重を記録できたね。',
      if(achieved>0)'習慣にも${achieved}個チェックがついたよ。',
      if(series('steps').count>0)'歩数の記録は${series("steps").count}日分だよ。',
      if(series('sleep').count>0)'眠った時間も${series("sleep").count}日分、振り返れるね。',
      total==0||achieved*2<total?'次はできそうな習慣をひとつ選んでみよう。':'続けられたことを大切に、休む日も一緒に過ごそうね。'
    ];
    return parts.join();
  }
  String get trend{
    final rows=[for(int i=0;i<4;i++)Series(data,steps,dayOffset(end,7*i),7,'weight')];
    if(rows.any((s)=>s.count<4))return '直近4週間の各週に4日以上の体重記録がそろうと、週平均の変化を表示します。';
    final means=rows.map((s)=>s.mean!).toList()..sort();
    final spread=means.last-means.first;
    final change=rows.first.mean!-rows.last.mean!;
    return '直近4週間の週平均の幅 ${showValue("weight",spread)}。最初の週から${showValue("weight",change,signed:true)}。'
      '${spread<.3?"変化が小さい期間です。食事を急に減らさず、睡眠や日々の習慣を振り返りましょう。":"週ごとの変化を長い目で見ていきましょう。"}\nアプリ上の目安で、原因の判定ではありません。';
  }
}

class WeekCard extends StatefulWidget{
  final String day;
  final Map data;
  final Steps steps;
  final bool detailed,letter,home;
  const WeekCard(this.day,this.data,this.steps,this.detailed,this.letter,{this.home=false,super.key});
  @override
  State<WeekCard> createState()=>_WeekCardState();
}
class _WeekCardState extends State<WeekCard>{
  int back=0;
  @override
  Widget build(BuildContext context){
    final w=WeekLog(widget.day,widget.data,widget.steps,back);
    return ExpansionTile(initiallyExpanded:widget.home,
      leading:const Icon(Icons.mark_email_unread_outlined,color:pine),
      title:Text(widget.home?'日曜日の振り返り':'週ごとの振り返り',style:const TextStyle(fontWeight:FontWeight.bold)),
      subtitle:Text('${shortDate(w.start)} 〜 ${shortDate(w.end)}　習慣 ${w.percent}'),
      children:[Padding(padding:const EdgeInsets.fromLTRB(16,0,16,18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        if(!widget.home)Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
          IconButton(tooltip:'前の週',onPressed:back>=51?null:()=>setState(()=>back++),icon:const Icon(Icons.chevron_left)),
          TextButton(onPressed:()=>setState(()=>back=0),child:Text(back==0?'今週':'今週に戻る')),
          IconButton(tooltip:'次の週',onPressed:back==0?null:()=>setState(()=>back--),icon:const Icon(Icons.chevron_right)),
        ]),
        Text('平均体重　${showValue("weight",w.weights.mean)}（${w.weights.count}日）',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:pine)),
        Text('前週の同じ曜日までの平均との差　${showValue("weight",w.delta,signed:true)}'),
        const SizedBox(height:14),
        Row(children:[for(int i=0;i<7;i++)Expanded(child:Builder(builder:(_){
          final (n,d)=i<w.length?w.tally(w.dates[i]):(0,0);
          return Column(children:[
            Text(d==0?'—':'$n/$d',style:const TextStyle(fontSize:11)),
            Container(width:16,height:44,alignment:Alignment.bottomCenter,decoration:BoxDecoration(
              borderRadius:BorderRadius.circular(6),color:i<w.length?const Color(0xffedf3ed):Colors.transparent),
              child:FractionallySizedBox(heightFactor:d==0?0:n/d,widthFactor:1,child:DecoratedBox(
                decoration:BoxDecoration(color:pine,borderRadius:BorderRadius.circular(6))))),
            Text('月火水木金土日'[i]),
          ]);
        }))]),
        Text('習慣の達成率　${w.percent}（${w.achieved}/${w.total}）'),
        Text('チェック操作があった${w.tracked}日分を集計。未記録の日は含みません。',style:const TextStyle(fontSize:12,color:Colors.black54)),
        if(widget.letter)Container(margin:const EdgeInsets.only(top:12),padding:const EdgeInsets.all(14),
          decoration:BoxDecoration(color:const Color(0xfffff5e1),borderRadius:BorderRadius.circular(14)),
          child:Text('茶々からのお手紙\n${w.letter}',style:const TextStyle(color:Color(0xff76451f),height:1.6))),
        const Divider(height:26),
        if(widget.detailed)...[
          for(final f in ['steps','sleep'])Text('${fields[f]}の平均　${showValue(f,w.series(f).mean)}（${w.series(f).count}日）'),
          const SizedBox(height:10),
          const Text('体重の停滞傾向',style:TextStyle(fontWeight:FontWeight.bold,color:pine)),
          Text(w.trend),
        ]else const Text('月額プランでは歩数・睡眠の週平均と、4週間の体重の停滞傾向も確認できます。'),
      ]))]);
  }
}
