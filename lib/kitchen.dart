import 'nutrition.dart';
import 'food_settings.dart';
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
  late final prefs=Map<String,dynamic>.from(widget.plan.p);
  List get saved=>prefs['cookbook']??[];
  bool get plus=>widget.plan.plus;
  bool get used=>!plus&&prefs['lastDraw']==today;
  void notice(String message)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  Future<bool> write(Map<String,dynamic> patch)async{
    if(!mounted||saving)return false;
    setState(()=>saving=true);
    final ok=await widget.persist(patch);
    if(!mounted)return false;
    setState((){
      if(ok)prefs.addAll(patch);
      saving=false;
    });
    if(!ok)notice('保存できませんでした。もう一度お試しください。');
    return ok;
  }
  Future<void> settings()async{
    final result=await Navigator.push<Map<String,dynamic>>(context,MaterialPageRoute(builder:(_)=>FoodSettings(prefs['menuPrefs']??{},plus)));
    if(result!=null)await write({'menuPrefs':result});
  }
  Future<void> reroll(DailyProgram day,int slot)async{
    if(used||saving)return;
    final key='${day.day}/$slot';
    final draws=Map<String,dynamic>.from(prefs['draws']??{})..removeWhere((k,v)=>k.compareTo(dayOffset(today,7))<0);
    final current=day.dish(slot);
    for(int delta=1;delta<=100;delta++){
      final int turn=(draws[key]??0)+delta;
      final next=day.rules.choose(day.menuDay,slot,day.portion,0,turn:turn);
      if(next.title==current.title||next.title==missing)continue;
      draws[key]=turn;
      if(await write({'draws':draws,if(!plus)'lastDraw':today})){
        notice('「${next.title}」に変更しました。買い物リストも更新しました。');
      }
      return;
    }
    if(mounted)notice('別の候補がありません。献立の設定をご確認ください。');
  }
  Future<void> favorites()async{
    final chosen=await showModalBottomSheet<int>(context:context,useSafeArea:true,showDragHandle:true,builder:(ctx)=>ListView(shrinkWrap:true,children:[
      ListTile(title:Text('お気に入り ・ ${saved.length}${plus?"件":"/5件"}'),subtitle:const Text('登録したときのレシピです。現在の献立設定は反映されません。')),
      if(saved.isEmpty)const ListTile(title:Text('料理を開いてハートで登録できます。')),
      for(final (i,f) in saved.indexed)ListTile(leading:const Icon(Icons.favorite),title:Text(f['title']),subtitle:Text(f['side']),onTap:()=>Navigator.pop(ctx,i)),
    ]));
    if(!mounted||chosen==null)return;
    final f=saved[chosen];
    recipe(widget.plan,f['slot'],stored:Dish(f['title'],Map<String,num>.from(f['items']),List<String>.from(f['steps']),f['summary'],f['side']));
  }

  void recipe(DailyProgram day,int slot,{Dish? stored}){
    final dish=stored??day.dish(slot);
    final id='${dish.title}/${dish.accompaniments}';
    bool liked()=>saved.any((f)=>f['id']==id);
    final checked=day.data[day.day]?['_meal$slot']==true;
    final swapped=plus&&(day.data[day.day]?['swap$slot']??0)!=0;
    showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,
      builder:(ctx)=>StatefulBuilder(builder:(c,update)=>SingleChildScrollView(
        padding:const EdgeInsets.fromLTRB(20,0,20,32),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(stored==null?'${date(day.day)} ・ ${slots[slot]}':'保存したレシピ ・ ${slots[slot]}'),
          Wrap(spacing:8,children:[
            if(dish.items.isNotEmpty)TextButton.icon(icon:Icon(liked()?Icons.favorite:Icons.favorite_border),
              label:Text(liked()?'登録を解除':!plus&&saved.length>=5?'5件登録済み ・ 茶々プレミアムで無制限':'お気に入り'),
              onPressed:saving||!liked()&&!plus&&saved.length>=5?null:()async{
                final list=[for(final f in saved)if(f['id']!=id)f,if(!liked()){'id':id,'slot':slot,'title':dish.title,'side':dish.accompaniments,'items':dish.items,'summary':dish.summary,'steps':dish.steps}];
                final task=write({'cookbook':list});
                update((){});
                await task;
                if(c.mounted)update((){});
              }),
            if(stored==null)TextButton.icon(icon:const Icon(Icons.shuffle),
              label:Text(checked?'記録済み':swapped?'置き換えを解除して再抽選':used?'本日の無料分は使用済み':plus?'この食事を再抽選':'再抽選（無料で1日1回）'),
              onPressed:saving||used||checked||swapped||day.day.compareTo(today)<0?null:(){
                Navigator.pop(ctx);
                reroll(day,slot);
              }),
          ]),
          Text(dish.title,style:Theme.of(c).textTheme.headlineSmall),
          Text('1人分の目安　${dish.summary}'),
          if(estimate([dish])!=null)Text(nutritionLine([dish])),
          if(dish.items.isNotEmpty)...[
            counter((fn){if(c.mounted)update(fn);}),
            for(final e in dish.items.entries)Padding(padding:const EdgeInsets.symmetric(vertical:5),
              child:Row(children:[Expanded(child:Text(e.key=='ご飯'?'ご飯（炊飯後）':e.key)),Text(quantity(e.key,e.value*people))])),
            if(dish.items.keys.any(spices.contains))const Text('計量スプーンのすり切りで計ります。粉末・みそなどの換算は目安です。'),
            const Divider(),
            const Text('手順',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
          ],
          for(final (i,text) in dish.steps.indexed)Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('${i+1}.  $text')),
          if(slot<3&&dish.items.isNotEmpty)const Text('時間は1人分の目安。人数が多いときは鍋に詰め込まず、数回に分けて調理してください。生肉・魚用と野菜用で包丁とまな板を分けましょう。'),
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
    final week=[for(int i=0;i<7;i++)DailyProgram(prefs,widget.plan.data,dayOffset(start,-i))];
    final range='${date(start)} 〜 ${date(week.last.day)}';
    final cart=groceries([for(final d in week)if(d.food)for(int i=0;i<4;i++)d.dish(i)],people);
    final marks=List<String>.from(checks[start]??[]);
    String item(String key)=>'${key}　${quantity(key,cart[key]!)}';
    final keys=cart.keys.toList()..sort((a,b)=>groupOf(a).compareTo(groupOf(b)));
    final pending=keys.where((k)=>!marks.contains(item(k))).toList();
    return Scaffold(appBar:AppBar(title:const Text('1週間の食事'),actions:[
      IconButton(tooltip:'お気に入り一覧',icon:const Icon(Icons.favorite_outline),onPressed:saving?null:favorites),
      IconButton(tooltip:'献立の設定',icon:const Icon(Icons.tune),onPressed:saving?null:settings),
    ]),body:SafeArea(child:Column(children:[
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
        if(week.any((d)=>d.food&&List.generate(4,d.dish).any((m)=>m.title==missing)))
          const Text('条件に合わない食事は買い物に含まれません。右上の献立の設定を確認してください。'),
        if(week.any((d)=>!d.food))const Text('提案を休止している日は集計対象外です。'),
        if(!shopping)...[
          const Text('右上で苦手な食材や魚の頻度を設定できます。料理をタップしてレシピ・お気に入り・再抽選へ。'),
          const ExpansionTile(title:Text('栄養の目安について'),children:[Padding(padding:EdgeInsets.all(12),child:Text('間食込みの1人分の概算です。必要量や上限、実際の摂取量とは異なります。足りないときは主食やおかずを補い、食事を抜かないでください。文部科学省「日本食品標準成分表（八訂）増補2023年」等を加工。食材の代表値を使い、卵は1個50g、市販の蒸し鶏は皮なし鶏むね肉で概算。商品や調理によって変わります。'))]),
          for(final d in week)Card(child:Column(children:[
            ListTile(title:Text('${date(d.day)}${d.day==today?"　今日":""}',style:const TextStyle(fontWeight:FontWeight.bold))),
            if(!d.food)Text(d.reason??'休止中') else for(int i=0;i<4;i++)
              mealRow(d,i),
            if(d.food)Padding(padding:const EdgeInsets.fromLTRB(12,6,12,14),child:Text("1人分・間食込みの目安\n${nutritionLine(List.generate(4,d.dish))}",style:const TextStyle(fontSize:13))),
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
