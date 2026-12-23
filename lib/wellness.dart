import 'package:flutter/material.dart';
import 'steps.dart';
import 'lake.dart' show Trend;

const pine=Color(0xff155b49);
const fields={'weight':'体重','sleep':'睡眠','steps':'歩数'};
String dayOffset(String day,int back){
  final d=DateTime.parse(day);
  return DateTime.utc(d.year,d.month,d.day-back).toIso8601String().substring(0,10);
}
String shortDate(String day)=>day.substring(5).replaceAll('-','/');
String? previousDate(Map data,String day){
  String? last;
  for(final key in data.keys.cast<String>()){
    if(key.compareTo(day)<0&&data[key]?['weight']!=null&&(last==null||key.compareTo(last)>0))last=key;
  }
  return last;
}
String showValue(String field,num? v,{bool signed=false}){
  if(v==null)return '—';
  final n=(v.abs()*(field=='sleep'?60:field=='weight'?10:1)).round();
  final sign=!signed||n==0?'':v<0?'−':'+';
  if(field=='sleep')return '$sign${n~/60}時間${n%60}分';
  if(field=='steps')return '$sign$n歩';
  return '$sign${(n/10).toStringAsFixed(1)}kg';
}
class Series{
  final String field;
  final List<String> days;
  final List<double?> values;
  Series._(this.field,this.days,this.values);
  factory Series(Map data,Steps steps,String end,int length,String field){
    final dates=List.generate(length,(i)=>dayOffset(end,length-1-i));
    num? read(String d)=>field=='steps'?steps.display(d,data[d]?[field]):data[d]?[field];
    return Series._(field,dates,[for(final day in dates)read(day)?.toDouble()]);
  }
  int get count=>values.whereType<double>().length;
  double? get mean=>count==0?null:values.whereType<double>().reduce((a,b)=>a+b)/count;
}

class WeightCard extends StatelessWidget{
  final Map data;
  final String day;
  final Series week;
  final VoidCallback? edit,goal;
  final VoidCallback review;
  const WeightCard(this.data,this.day,this.week,this.edit,this.goal,this.review,{super.key});
  @override
  Widget build(BuildContext context){
    final prev=previousDate(data,day);
    final num? w=data[day]?['weight'],target=data['profile']?['goal'],last=data[prev]?['weight'];
    final current=w??last;
    return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.fromLTRB(16,10,16,8),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
        gradient:const LinearGradient(colors:[Color(0xff144c41),Color(0xff22725a)],end:Alignment.bottomRight)),
      child:DefaultTextStyle(style:const TextStyle(color:Colors.white,fontSize:14),child:Column(
        crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const Expanded(child:Text('今日の体重',style:TextStyle(fontWeight:FontWeight.bold))),
            TextButton.icon(style:TextButton.styleFrom(foregroundColor:Colors.white),onPressed:review,
              icon:const Icon(Icons.show_chart,size:19),label:const Text('推移を見る'))]),
          Row(children:[Expanded(child:Align(alignment:Alignment.centerLeft,child:FittedBox(fit:BoxFit.scaleDown,
            child:Text(w==null?'― kg':'$w kg',style:const TextStyle(fontSize:35,fontWeight:FontWeight.w800))))),
            FilledButton(style:FilledButton.styleFrom(backgroundColor:const Color(0xffffe1a4),foregroundColor:const Color(0xff44341d),
              padding:const EdgeInsets.symmetric(horizontal:14)),onPressed:edit,child:Text(w==null?'＋ 記録する':'記録を編集'))]),
          const SizedBox(height:6),
          Wrap(spacing:12,runSpacing:4,children:[
            if(last!=null)Text(w==null?'前回 ${shortDate(prev!)}  ${showValue("weight",last)}':'前回比 ${showValue("weight",w-last,signed:true)}'),
            Text(week.count==0?'記録すると週平均がわかります':'7日平均 ${showValue("weight",week.mean)}（${week.count}日）'),
          ]),
          const Divider(color:Colors.white24),
          InkWell(onTap:goal,child:ConstrainedBox(constraints:const BoxConstraints(minHeight:44),child:Row(children:[
            Expanded(child:Text(target==null?'＋ 目標を設定':'目標 $target kg')),
            if(target!=null&&current!=null)Flexible(child:Text('差 ${showValue("weight",(target-current).abs())}')),
            const Icon(Icons.chevron_right,color:Colors.white70),
          ]))),
        ])));
  }
}

class Review extends StatefulWidget{
  final Map data;
  final Steps steps;
  final String day;
  final bool premium;
  final void Function(String,String) edit;
  const Review(this.data,this.steps,this.day,this.premium,this.edit,{super.key});
  @override
  State<Review> createState()=>_ReviewState();
}
class _ReviewState extends State<Review>{
  int range=7;
  int? selected;
  String field='weight';
  @override
  Widget build(BuildContext context){
    Series series(String key,[int back=0])=>Series(widget.data,widget.steps,dayOffset(widget.day,back),range,key);
    final s=series(field);
    final last=s.values.lastIndexWhere((v)=>v!=null);
    final i=selected??(last<0?range-1:last);
    final d=s.days[i];
    final auto=field=='steps'&&widget.steps.enabled&&widget.steps.read(d)!=null;
    return Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Expanded(child:Text('${fields[field]}の推移',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:pine))),
        DropdownButton<int>(value:range,underline:const SizedBox(),items:[
          for(final n in [7,30,90])DropdownMenuItem(value:n,child:Text('過去$n日間'))],
          onChanged:(v)=>setState((){range=v!;selected=null;})),
      ]),
      SegmentedButton<String>(showSelectedIcon:false,segments:[
        for(final e in fields.entries)ButtonSegment(value:e.key,label:Text(e.value))],
        selected:{field},onSelectionChanged:(v)=>setState((){field=v.first;selected=null;})),
      const SizedBox(height:16),
      Text('平均 ${showValue(field,s.mean)}　・　${s.count}日分の記録',style:const TextStyle(fontWeight:FontWeight.bold)),
      const SizedBox(height:16),
      if(last<0)Center(child:Text('${fields[field]}を記録するとここに表示されます')) else ...[
        LayoutBuilder(builder:(_,box){
          void point(double x)=>setState(()=>selected=((x-42)*(range-1)/(box.maxWidth-46)).round().clamp(0,range-1));
          return GestureDetector(behavior:HitTestBehavior.opaque,onTapDown:(v)=>point(v.localPosition.dx),
            onHorizontalDragUpdate:(v)=>point(v.localPosition.dx),
            child:SizedBox(height:112,child:CustomPaint(painter:Trend(s.values,selected:i,field:field))));
        }),
        const SizedBox(height:10),
        Padding(padding:const EdgeInsets.only(left:32),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,
          children:[for(final j in [0,range~/2,range-1])Text(shortDate(s.days[j]))])),
      ],
      Row(children:[
        IconButton(tooltip:'前の日',onPressed:i==0?null:()=>setState(()=>selected=i-1),icon:const Icon(Icons.chevron_left)),
        Expanded(child:TextButton(onPressed:auto?null:()=>widget.edit(d,field),
          child:Text('${shortDate(d)}  ${s.values[i]==null?"＋ 入力":showValue(field,s.values[i])}${auto?"（自動）":s.values[i]==null?"":"  編集"}'))),
        IconButton(tooltip:'次の日',onPressed:i==range-1?null:()=>setState(()=>selected=i+1),icon:const Icon(Icons.chevron_right)),
      ]),
      if(widget.premium)...[
        const Divider(),
        Text('直近$range日とその前の$range日',style:const TextStyle(fontWeight:FontWeight.bold,color:pine)),
        const Text('前の平均 → 今の平均（記録日数）'),
        for(final e in fields.entries)Builder(builder:(_){
          final a=series(e.key,range),b=series(e.key);
          return Padding(padding:const EdgeInsets.only(top:10),child:Text(
            '${e.value}　${showValue(e.key,a.mean)}（${a.count}日） → ${showValue(e.key,b.mean)}（${b.count}日）'
            '${a.count*b.count==0?"":"\n平均の差　${showValue(e.key,b.mean!-a.mean!,signed:true)}"}'));
        }),
      ],
      const Text('平均は記録した日だけで計算します。今日の歩数は途中経過です。',style:TextStyle(fontSize:12,color:Colors.black54)),
    ]));
  }
}

String normalizeEntry(String input){
  return String.fromCharCodes(input.trim().runes.map((c)=>c>=0xff10&&c<=0xff19?c-0xfee0:c)).replaceAll('．','.').replaceAll('：',':');
}
num? parseEntry(String field,String value){
  final s=normalizeEntry(value);
  if(field=='sleep'&&RegExp(r'^\d{1,2}:[0-5]\d$').hasMatch(s)){
    final pair=s.split(':').map(int.parse).toList();
    return pair.first+pair.last/60;
  }
  if(!RegExp(r'^(?:\d+\.?\d*|\.\d+)$').hasMatch(s))return null;
  return num.tryParse(s);
}
