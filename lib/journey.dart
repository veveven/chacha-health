import 'package:flutter/material.dart';

const stops=[1,3,5,7,10,14,18,23,30];
const scenes=['川辺のお弁当','花の坂道','湖のほとり','夕暮れのテント','落ち葉の宝物','初雪の村','星降る山小屋','桜の橋','雲の上の朝'];
const notes=[
  '最初の一歩、ちゃんと覚えてるよ。お弁当を持って出発だね。',
  '坂の途中で休んだら、足もとに小さな花を見つけたよ。',
  '水に映った耳がぴくっと動いたよ。もう一匹いるのかと思った！',
  'テントの灯りがついたね。今日はここでゆっくりしよう。',
  'いちばん赤い葉っぱを拾ったよ。きみにおみやげ。',
  '足あとが二人分。振り返ると、ずいぶん歩いたね。',
  '星を数えていたら眠くなっちゃった。明日も会おうね。',
  '鼻に花びらがついちゃった。笑ってるきみの顔も覚えておこう。',
  '休んだ日も含めて、ここまでの全部がふたりの旅だよ。次はどこへ行こうか。',
];
class Journey{
  final List<String> days;
  final String today;
  final List<bool> tasks;
  Journey(this.today,Map profile,Map row,int done,int steps,int goal):
    days=List<String>.from(profile['journey']??[]),
    tasks=[row['weight']!=null||row['sleep']!=null,done>0,steps>=goal];
  int get completed=>tasks.where((v)=>v).length;
  bool get stamped=>days.contains(today);
  bool get ready=>!stamped&&completed>=2;
  int get unlocked=>stops.where((s)=>days.length>=s).length;
  List<String> get collect=>ready?[...days,today]:days;
}

class PostcardArt extends StatelessWidget{
  final int index;
  const PostcardArt(this.index,{super.key});
  @override
  Widget build(BuildContext context)=>AspectRatio(aspectRatio:1.5,child:ClipRect(
    child:FractionallySizedBox(widthFactor:3,heightFactor:3,
      alignment:Alignment((index%3)-1.0,(index~/3)-1.0),
      child:Image.asset('assets/letters.webp',fit:BoxFit.fill,excludeFromSemantics:true))));
}

class DailyRoute extends StatelessWidget{
  final Journey trip;
  final VoidCallback? claim;
  final VoidCallback album;
  final int? favorite;
  final List<VoidCallback?> actions;
  const DailyRoute(this.trip,this.claim,this.album,this.actions,this.favorite,{super.key});
  @override
  Widget build(BuildContext context){
    final n=trip.days.length;
    final next=trip.unlocked;
    const ink=Color(0xff164e41);
    return Container(margin:const EdgeInsets.only(bottom:12),
      padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xfffefbf1),
      borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xffe6decb))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        InkWell(onTap:album,child:Row(children:[
          SizedBox(width:78,child:Transform.rotate(angle:-.052,child:Container(
            padding:const EdgeInsets.all(3),decoration:const BoxDecoration(color:Colors.white,boxShadow:[BoxShadow(color:Colors.black12,blurRadius:6,offset:Offset(1,3))]),
            child:PostcardArt(favorite??(next==0?0:next-1))))),
          const SizedBox(width:13),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('茶々とふたり旅  ・  $n 日',style:const TextStyle(fontWeight:FontWeight.bold,color:ink,fontSize:16)),
            Text(next==9?'絵はがき 9枚すべて発見！':'あと ${stops[next]-n} 日で「${scenes[next]}」',style:const TextStyle(fontSize:12)),
          ])),
          const Icon(Icons.chevron_right,color:ink),
        ])),
        const SizedBox(height:12),
        Row(children:[for(int i=0;i<9;i++)Expanded(child:Container(height:5,margin:const EdgeInsets.symmetric(horizontal:2),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(6),color:i<next?ink:const Color(0xffe3e0d5))))]),
        const SizedBox(height:8),
        if(trip.stamped)const Text('🐾 今日の足あとを残したよ',textAlign:TextAlign.center,style:TextStyle(color:ink,fontWeight:FontWeight.bold))
        else if(trip.ready)FilledButton.icon(onPressed:claim,icon:const Icon(Icons.pets),
          label:Text(stops.contains(n+1)?'絵はがきを受け取る':'今日の足あとを残す'))
        else ...[
          Text('今日のうちに2つで足あと  ${trip.completed}/2',style:const TextStyle(fontSize:13)),
          Wrap(spacing:6,children:[
            for(int i=0;i<3;i++)ActionChip(
              visualDensity:VisualDensity.compact,
              avatar:Icon(trip.tasks[i]?Icons.check_circle:[Icons.edit_note,Icons.task_alt,Icons.directions_walk][i],color:ink,size:16),
              label:Text(['体重か睡眠','習慣1つ','歩数目標'][i],style:const TextStyle(fontSize:12)),
              onPressed:actions[i]),
          ]),
        ]
      ]));
  }
}
