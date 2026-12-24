import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'program.dart';
import 'recipes.dart';
import 'wellness.dart' show dayOffset;

class Kitchen extends StatefulWidget{
  final DailyProgram plan;
  final Future<bool> Function(Map<String,dynamic>) persist;
  final int? slot;
  const Kitchen(this.plan,this.persist,{super.key,this.slot});
  @override
  State<Kitchen> createState()=>_KitchenState();
}
class _KitchenState extends State<Kitchen>{
  late int people=widget.plan.p['diners']??1;
  late final String today=widget.plan.day;
  late String start;
  late final Map<String,dynamic> checks;
  bool shopping=false,saving=false;
  @override
  void initState(){
    super.initState();
    final old=widget.plan.p['shopStart'] as String?;
    start=old!=null&&old.compareTo(dayOffset(today,6))>=0?old:today;
    checks=Map<String,dynamic>.from(widget.plan.p['shopChecks']??{});
    checks.removeWhere((key,_)=>key.compareTo(dayOffset(today,6))<0);
    if(widget.slot!=null)WidgetsBinding.instance.addPostFrameCallback((_){
      if(mounted)recipe(widget.plan,widget.slot!);
    });
  }
  String date(String iso){
    final d=DateTime.parse(iso);
    return '${d.month}/${d.day}（${"月火水木金土日"[d.weekday-1]}）';
  }
  Future<void> change({int? count,String? from,List<String>? marks})async{
    if(saving)return;
    setState(()=>saving=true);
    final next={...checks,if(marks!=null)start:marks};
    final ok=await widget.persist({'diners':count??people,'shopStart':from??start,'shopChecks':next});
    if(!mounted)return;
    setState((){
      saving=false;
      if(ok){
        people=count??people;
        start=from??start;
        checks.addAll(next);
      }
    });
    if(!ok)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('変更を保存できませんでした。もう一度お試しください。')));
  }
  Widget counter([StateSetter? refresh])=>Row(mainAxisAlignment:MainAxisAlignment.center,children:[
    for(final n in [-1,1])...[
      if(n==1)Text('${people}人分',style:Theme.of(context).textTheme.titleLarge),
      IconButton.filledTonal(tooltip:n<0?'人数を減らす':'人数を増やす',icon:Icon(n<0?Icons.remove:Icons.add),
        onPressed:saving||people+n<1||people+n>12?null:()async{
          final task=change(count:people+n);
          refresh?.call((){});
          await task;
          refresh?.call((){});
        }),
    ],
  ]);
  void recipe(DailyProgram day,int slot){
    final dish=day.dish(slot);
    showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,
      builder:(ctx)=>StatefulBuilder(builder:(c,update)=>SingleChildScrollView(
        padding:const EdgeInsets.fromLTRB(20,0,20,32),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('${date(day.day)} ・ ${slots[slot]}'),
          Text(dish.title,style:Theme.of(c).textTheme.headlineSmall),
          Text('1人分の目安　${dish.summary}'),
          if(dish.items.isNotEmpty)...[
            counter((fn){if(c.mounted)update(fn);}),
            for(final e in dish.items.entries)Padding(padding:const EdgeInsets.symmetric(vertical:5),
              child:Row(children:[Expanded(child:Text(e.key=='ご飯'?'ご飯（炊飯後）':e.key)),Text(quantity(e.key,e.value*people))])),
            if(dish.items.keys.any(spices.contains))const Text('計量スプーンのすり切りで計ります。粉末・みそなどの換算は目安です。'),
            const Divider(),
            const Text('手順',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
          ],
          for(final (i,text) in dish.steps.indexed)Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('${i+1}.  $text')),
          if(slot<3&&dish.items.containsKey('ご飯'))const Text('時間は1人分の目安。人数が多いときは鍋に詰め込まず、数回に分けて調理してください。生肉・魚用と野菜用で包丁とまな板を分けましょう。'),
          Center(child:TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('閉じる'))),
        ]))));
  }
  Widget mealRow(DailyProgram day,int slot){
    final dish=day.dish(slot);
    return ListTile(
      contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:3),
      minLeadingWidth:28,horizontalTitleGap:8,
      leading:Text(slots[slot],style:const TextStyle(color:Color(0xff17654f),fontWeight:FontWeight.bold)),
      title:Text(dish.title,style:const TextStyle(fontWeight:FontWeight.w600)),
      subtitle:dish.accompaniments.isEmpty?null:Text(dish.accompaniments,style:const TextStyle(height:1.45)),
      trailing:const Icon(Icons.chevron_right,size:18),
      onTap:()=>recipe(day,slot),
    );
  }
  @override
  Widget build(BuildContext context){
    final week=[for(int i=0;i<7;i++)DailyProgram(widget.plan.p,widget.plan.data,dayOffset(start,-i))];
    final range='${date(start)} 〜 ${date(week.last.day)}';
    final cart=groceries([for(final d in week)if(d.food)for(int i=0;i<4;i++)d.dish(i)],people);
    final marks=List<String>.from(checks[start]??[]);
    String item(String key)=>'${key}　${quantity(key,cart[key]!)}';
    final keys=cart.keys.toList()..sort((a,b)=>groupOf(a).compareTo(groupOf(b)));
    final pending=keys.where((k)=>!marks.contains(item(k))).toList();
    return Scaffold(appBar:AppBar(title:const Text('1週間の食事')),body:SafeArea(child:Column(children:[
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
        IconButton(tooltip:'前の7日間',onPressed:saving||start.compareTo(today)<=0?null:()=>change(from:dayOffset(start,7)),icon:const Icon(Icons.chevron_left)),
        Flexible(child:TextButton(onPressed:saving?null:()=>change(from:today),child:Text('$range\nタップで今日から7日間',textAlign:TextAlign.center))),
        IconButton(tooltip:'次の7日間',onPressed:saving||start.compareTo(dayOffset(today,-56))>=0?null:()=>change(from:dayOffset(start,-7)),icon:const Icon(Icons.chevron_right)),
      ]),
      counter(),
      SegmentedButton<bool>(showSelectedIcon:false,segments:const [
        ButtonSegment(value:false,label:Text('週間献立')),ButtonSegment(value:true,label:Text('買い物リスト'))],
        selected:{shopping},onSelectionChanged:(v)=>setState(()=>shopping=v.first)),
      const SizedBox(height:8),
      Expanded(child:ListView(key:ValueKey((start,shopping)),padding:const EdgeInsets.all(12),children:[
        if(week.any((d)=>!d.food))const Text('提案を休止している日は集計対象外です。'),
        if(!shopping)...[
          const Text('料理をタップすると材料と手順を確認できます。人数は調理量と買い物に反映されます。'),
          for(final d in week)Card(child:Column(children:[
            ListTile(title:Text('${date(d.day)}${d.day==today?"　今日":""}',style:const TextStyle(fontWeight:FontWeight.bold))),
            if(!d.food)Text(d.reason??'休止中') else for(int i=0;i<4;i++)
              mealRow(d,i),
          ])),
        ]else ...[
          ListTile(title:Text('残り ${pending.length} / ${keys.length} 品'),trailing:TextButton.icon(icon:const Icon(Icons.copy),
            label:const Text('残りをコピー'),onPressed:pending.isEmpty?null:()async{
              await Clipboard.setData(ClipboardData(text:['${range}　${people}人分',...pending.map(item)].join('\n')));
              if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('未購入の品をコピーしました')));
            })),
          const Text('米は炊飯前の概算（炊き上がりの重さ÷2.2）。肉・魚・野菜・果物は可食部です。外食分は除きます。消費期限を確認し、必要に応じて買い分けてください。'),
          for(int i=0;i<groups.length;i++)if(keys.any((k)=>groupOf(k)==i))...[
            Padding(padding:const EdgeInsets.only(top:18,left:12),child:Text(groups[i],style:Theme.of(context).textTheme.titleMedium)),
            for(final k in keys.where((k)=>groupOf(k)==i))CheckboxListTile(
              controlAffinity:ListTileControlAffinity.leading,title:Text(k),subtitle:Text(quantity(k,cart[k]!)),
              value:marks.contains(item(k)),onChanged:saving?null:(v)=>change(marks:[for(final m in marks)if(!m.startsWith('${k}　'))m,if(v==true)item(k)])),
          ],
        ],
      ])),
    ])));
  }
}
