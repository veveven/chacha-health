import 'privacy.dart';
import 'records.dart';
import 'kitchen.dart';
import 'motion.dart';
import 'guide.dart';
import 'weekly.dart';
import 'benefits.dart';
import 'ink.dart';
import 'wellness.dart';
import 'program.dart';
import 'club.dart';
import 'atelier.dart';
import 'outfit.dart';
import 'journey.dart';
import 'reflection.dart';
import 'tip_feed.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'habit_options.dart';
import 'steps.dart';
import 'life.dart';
import "walk.dart";
import 'places.dart';
import 'care.dart';
import 'ads.dart';
import 'lake.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

const habits = [
  '寝る直前の食事を控えた',
  '食事のバランスを意識した',
  'こまめに水分をとった',
  '体を動かした',
  '睡眠時間を確保した',
];
const ages = ['未設定', '18〜29歳', '30〜64歳', '65〜74歳', '75歳以上'];
String fiber(String sex, String age) {
  final i = ages.indexOf(age);
  if (i <= 0 || !['男性', '女性'].contains(sex)) return '豆やきのこにも食物繊維が含まれるよ。';
  final grams = (sex == '男性' ? [0, 20, 22, 21, 20] : [0, 18, 18, 18, 17])[i];
  return '$ageの$sexでは、食物繊維の目標量は1日$grams g以上だよ。';
}

Map<String, String> choices(RowData p) => p['items'] == null
    ? {for (final h in habits) h: h}
    : Map<String, String>.from(p['items']);
const labels = ['ホーム', '習慣', '記録', '冒険', '設定'];
const icons = [
  Icons.home_outlined,
  Icons.task_alt,
  Icons.bar_chart,
  Icons.landscape_outlined,
  Icons.tune,
];
String date(DateTime d) => d.toIso8601String().substring(0, 10);
int points(Map data) => data.entries
    .where((e) => e.key != 'profile')
    .fold<int>(
      0,
      (s, e) => s + (e.value as Map).values.where((v) => v == true).length,
    );
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final db = await openDatabase(
      'health.db',
      onConfigure:(db)async{await db.rawQuery('PRAGMA secure_delete=ON');},
      version: 1,
      onCreate: (db, v) => db.execute(
        'CREATE TABLE journal(day TEXT PRIMARY KEY, body TEXT NOT NULL)',
      ),
    );
    final data = {
      for (final row in await db.query('journal'))
        row['day'] as String:
            jsonDecode(row['body'] as String) as Map<String, dynamic>,
    };
    if(data['profile']?['clubBox']!=null){
      final p=data['profile']!;
      try{
        p['club']=await readClub(p['clubBox']);
        p.remove('clubBox');
      }catch(_){
        // Leave the sealed data intact. Other health records stay accessible.
      }
    }
    final cached=data.remove('_tips');
    TipBook book;
    String? checked;
    try{
      book=parseBook(cached?['raw']??'');
      checked=cached?['day'];
    }catch(_){
      book=parseBook(await rootBundle.loadString('assets/tips.json'));
    }
    final feed=TipFeed(book,(d,raw)async{
      await db.insert('journal',{'day':'_tips','body':jsonEncode({'raw':raw,'day':d})},
        conflictAlgorithm:ConflictAlgorithm.replace);
    },checked:checked);
    Future<void> replace(Journal rows)async{
      await db.transaction((tx)async{
        await tx.delete('journal');
        final batch=tx.batch();
        for(final entry in rows.entries){
          batch.insert('journal',{'day':entry.key,'body':jsonEncode(entry.value)});
        }
        await batch.commit(noResult:true);
      });
      runApp(const SizedBox.shrink());
      await WidgetsBinding.instance.endOfFrame;
      await main();
    }
    runApp(
      Health(data, (day, row) async {
        final stored=day=='profile'?await storeClub(row):row;
        await db.insert('journal', {
          'day': day,
          'body': jsonEncode(stored),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      },feed:feed,replace:replace),
    );
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('記録を開けません。空き容量を確認してください。'))),
      ),
    );
  }
}

typedef RowData = Map<String, dynamic>;

class Health extends StatefulWidget {
  final Map<String, RowData> data;
  final Future<void> Function(String, RowData) write;
  final TipFeed? feed;
  final Future<void> Function(Journal)? replace;
  final VoidCallback? exitLab;
  const Health(this.data, this.write, {super.key,this.feed,this.exitLab,this.replace});
  @override
  State<Health> createState() => _Health();
}

class _Health extends State<Health> with WidgetsBindingObserver {
  void openLab(){
    final ctx=nav.currentState!.overlay!.context;
    final sample=<String,RowData>{'profile':{
      'life':{'mode':'life','farewells':1,'memory':'検証用の思い出'},
      'care':{'awake':DateTime.now().millisecondsSinceEpoch+3600000,'jerky':99,'bone':99,'bed':true},
      'bond':720,'paidSlots':true,
    }};
    Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(outer)=>Health(sample,(k,v)async{},
      exitLab:()=>Navigator.of(outer).pop())));
  }

  void preset(String id)async{
    if(lab&&id=='献立とジムの見本'){
      final a=await invite(),b=await invite();
      if(!mounted)return;
      setState((){
        widget.data['profile']={...profile,'autoFood':true,'autoMove':true,'height':165,'goal':59,'years':40,'initial':67,
          'club':{'people':{
            '会員 A':{'secret':a,'report':{'date':day,'time':0,'weights':{day:67,dayOffset(day,3):67.3},'checks':{'朝 ・ 朝食':true,'昼 ・ 散歩':false}}},
            '会員 B':{'secret':b,'report':{'date':day,'time':0,'weights':{day:64.5},'checks':{'朝 ・ ストレッチ':true}}},
          },'secret':a,'note':{'time':0,'message':'今週は朝食を続けられましたね。次回、一緒に振り返りましょう。'}}};
        widget.data[day]={'weight':67};
        tab=1;
      });
      return;
    }
    if(busy)return;
    mealEnd?.cancel();
    setState((){
      if(lab&&id=='おまかせと週報の見本'){
        widget.data['profile']={...profile,'coachMode':coachMode,'autoFood':true,'autoMove':true,
          'monthly':true,'years':44,'height':165,'goal':55,'initial':67,'activity':'座り仕事が中心',
          'experience':'時々運動する','restricted':false,'level':'標準','lowImpact':false};
        for(int i=0;i<35;i++){
          widget.data[dayOffset(day,i)]={'weight':64.8+((i*3)%5)/10,'sleep':6.5+(i%5)/4,
            'steps':3500+(i*1037)%5000,'targets':[...autoLabels.keys],'_meal0':true,
            '_meal1':i%3!=0,'_meal2':i%4!=0,'_move':i%3==1};
        }
        tab=1;
        return;
      }
      if(lab&&id=='健康記録の見本'){
        for(int i=0;i<180;i++){
          widget.data[dayOffset(day,i)]={'weight':(648+i~/6+(i*5)%7)/10,'steps':3400+(i*1379)%5500,'sleep':6+(i*7)%10/4};
        }
        tab=2;
        return;
      }
      meal=null;
      final now=DateTime.now().millisecondsSinceEpoch;
      final v=life.v;
      if(id=='生存時の演出'||id=='お別れ時の演出'||id=='通常のお別れ'){
        v['mode']='life';
        v['gone']=id!='生存時の演出';
        v['memory']='検証用の思い出';
        v['farewells']=1;
        v['reflection']=id!='通常のお別れ';
        v['unresolved']=v['reflection'];
      }else{
        v['mode']='life';
        v['gone']=false;
        v['reflection']=false;
        v['unresolved']=false;
        v['stress']=id=='ストレス限界直前'?5:0;
        v['lastRough']=now;
        v['sick']=id=='病気';
        v['upset']=id=='食べすぎ';
        pet.v['apart']=id=='さみしい'?780:0;
        pet.v['food']=id=='空腹'?480:0;
        pet.v['treatTimes']=id=='おやつ注意'?[now-120000,now-60000]:<int>[];
        if(id=='絵はがき全開放')widget.data['profile']!['galleryDemo']=true;
        if(id=='子犬'||id=='成犬'||id=='シニア')v['days']=id=='子犬'?0:id=='成犬'?36:144;
        pet.v.addAll({'awake':id=='睡眠'?0:now+3600000,'debt':id=='睡眠'?360:0,
          'locked':id=='不機嫌','mood':id=='不機嫌'?0:id=='ストレス限界直前'?4:80,'dirty':id=='トイレ',
          'jerky':99,'bone':99});
        pet.v.remove('until');
        if(id=='睡眠')pet.v['forceSleep']=true;else pet.v.remove('forceSleep');
      }
      tab=0;
      widget.data['profile']={...profile,'life':v,'care':pet.v};
    });
  }
  Widget labMenu()=>PopupMenuButton<String>(
    tooltip:'検証項目',icon:const Icon(Icons.science_outlined),
    onSelected:preset,itemBuilder:(_)=>[
      for(final item in ['おまかせと週報の見本','献立とジムの見本','健康記録の見本','子犬','成犬','シニア','睡眠','病気','不機嫌','トイレ','ストレス限界直前','生存時の演出','通常のお別れ','お別れ時の演出','さみしい','空腹','おやつ注意','食べすぎ','絵はがき全開放'])
        PopupMenuItem(value:item,child:Text(item))
    ]);
  Future<void> setupStyle(String? choice)async{
    if(busy||watching)return;
    Measurements read(){
      final previous=previousDate(widget.data,day);
      final today=widget.data[day]?['weight']!=null;
      return (weight:program.current,goal:profile['goal'] as num?,
        source:today?'今日の体重':previous!=null?'直近の体重（${shortDate(previous)}）':profile['initial']!=null?'開始時の体重':'今日の体重');
    }
    final result=await nav.currentState!.push<Map<String,dynamic>>(
      MaterialPageRoute(builder:(_)=>StartGuide(profile,read,editMeasurement,choice:choice)));
    if(result==null||!mounted)return;
    while(mounted&&busy){await Future<void>.delayed(const Duration(milliseconds:60));}
    if(!mounted)return;
    final next=<String,dynamic>{...profile,...result};
    if(next['years']==null&&profile['years']!=null){
      for(final key in ['age','acceptedGoal','reviewDay']){next.remove(key);}
    }
    final int? years=next['years'];
    if(years!=null){
      next['age']=ages[years<30?1:years<65?2:years<75?3:4];
      if(profile['years']!=years){next.remove('acceptedGoal');next.remove('reviewDay');}
    }
    await save('profile',next);
    if(!mounted||!identical(profile,next))return;
    setState(()=>tab=result['coachMode']==coachMode&&program.active?1:0);
    if(result['coachMode']==coachMode&&program.reason!=null){
      messenger.currentState?.showSnackBar(SnackBar(content:Text(program.reason!)));
    }
  }
  Future<void> swapMeal(int index)async{
    if(busy||!subscribed||!program.food)return;
    final dateKey=day,id='_meal$index',field='swap$index';
    final options=program.alternatives(index);
    final selected=await showModalBottomSheet<int>(context:nav.currentState!.overlay!.context,
      useSafeArea:true,isScrollControlled:true,showDragHandle:true,builder:(ctx)=>SafeArea(
        child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Text('食事の置き換え',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
          const Padding(padding:EdgeInsets.all(12),child:Text('今日のこの食事だけ変更します。食材や量は組み合わせの一例で、同じ栄養価とは限りません。')),
          for(int i=0;i<=options.length;i++)ListTile(
            title:Text(i==0?'元の献立に戻す':options[i-1]),
            trailing:(widget.data[dateKey]?[field]??0)==i?const Icon(Icons.check_circle,color:green):null,
            onTap:i>0&&options[i-1]=='条件に合う献立がありません'?null:()=>Navigator.pop(ctx,i)),
        ]))));
    if(selected==null||!mounted||busy||day!=dateKey||!subscribed)return;
    final r=<String,dynamic>{...?widget.data[dateKey]};
    if(r[id]==true){messenger.currentState?.showSnackBar(const SnackBar(content:Text('変更するときは食事のチェックを外してください。')));return;}
    r[field]=selected;
    await save(dateKey,r);
  }

  bool get subscribed=>monthly(profile);
  String subStatus='unavailable';
  String? subPrice;
  Future<void> monthlyAction()async{
    if(lab||busy)return;
    final manage=subscribed;
    if(!manage&&subStatus!='ready')return;
    if(!manage)setState(()=>subStatus='opening');
    try{
      if(await habitStore.invokeMethod<bool>(manage?'manage':'subscribe')==true)return;
    }catch(_){}
    if(mounted)setState(()=>subStatus='unavailable');
  }
  Widget membership()=>panel([
    ExpansionTile(title:const Text('茶々プレミアム（月額）'),leading:const Icon(Icons.workspace_premium_outlined,color:green),
      subtitle:Text(subscribed?lab?'検証用・料金は発生しません':'利用中':subPrice==null?'食事の置き換え・詳しい週報・広告なし':'月額 $subPrice ・ 自動更新'),
      onExpansionChanged:(v){if(v)checkStore();},children:[
        const Padding(padding:EdgeInsets.symmetric(horizontal:16),child:Text(
          '契約中は茶々プラスの全特典が含まれます。別途購入は不要です。\n献立の再抽選とお気に入りが無制限。節約・時短・食材の使い回し、外食・コンビニ・お弁当・主菜の変更、先週の実績に合わせた運動調整、詳しい週報と4週間の体重分析。広告を見ずにおやつを受け取れます。')),
        if(profile['paidSlots']==true)const Padding(padding:EdgeInsets.all(12),child:Text('購入済みの買い切り特典は、月額プランを解約しても残ります。')),
        if(lab)SwitchListTile(title:const Text('月額特典を試す'),value:subscribed,onChanged:busy?null:(v)=>save('profile',{...profile,'monthly':v}))
        else ...[
          Padding(padding:const EdgeInsets.all(14),child:Text(subscribed?'Google Playで更新日や解約手続きを確認できます。':switch(subStatus){
            'pending'=>'お支払いの完了を待っています。',
            'opening'=>'Google Playを開いています。',
            'ready'=>'月額 $subPrice。解約するまで毎月自動更新。Google Playの定期購入から解約できます。',
            'cancelled'=>'購入をキャンセルしました。',
            _=>'現在、購入を利用できません。',
          })),
          if(subscribed||subStatus=='ready')FilledButton(onPressed:busy?null:monthlyAction,
            child:Text(subscribed?'定期購入を管理・解約':'月額 $subPrice で登録')),
          TextButton(onPressed:checkStore,child:const Text('購入状況を確認・復元')),
        ],
      ]),
  ]);
  bool get allowNight=>lab||life.mode=='life'&&profile['nightVisual']==true;
  bool get showingNight=>allowNight&&life.v['reflection']==true;
  Future<void> manageRecords()async{
    if(busy||syncing||watching||widget.replace==null)return;
    setState(()=>busy=true);
    try{
      await nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>RecordsPage(widget.data,(rows)async{
        if(widget.feed?.loading==true)throw StateError('Loading');
        await widget.replace!(rows);
      })));
    }finally{if(mounted)setState(()=>busy=false);}
  }
  bool get lab=>widget.exitLab!=null;
  String storeStatus='unavailable';
  String? storePrice;
  Future<void> checkStore() async {
    if(lab)return;
    try{
      await habitStore.invokeMethod<void>('check');
    }catch(_){
      if(mounted)setState(()=>storeStatus='unavailable');
    }
  }
  Future<void> buySlots() async {
    if(storeStatus!='ready'||premium)return;
    setState(()=>storeStatus='opening');
    try{
      if(await habitStore.invokeMethod<bool>('buy')==true)return;
    }catch(_){}
    if(mounted)setState(()=>storeStatus='unavailable');
  }
  final _versions=[0,0];
  Future<void> storeUpdate(String status,String? price,bool subscription)async{
    if(!mounted)return;
    final idx=subscription?1:0;
    final version=++_versions[idx];
    setState((){
      if(subscription){subStatus=status;subPrice=price;}
      else{storeStatus=status;storePrice=price;}
    });
    if(!['ready','owned','unlisted','absent','pending'].contains(status))return;
    while(mounted&&busy){await Future<void>.delayed(const Duration(milliseconds:80));}
    if(!mounted||version!=_versions[idx])return;
    final paid=status=='owned',key=subscription?'monthly':'paidSlots';
    if((profile[key]==true)!=paid)await save('profile',{...profile,key:paid});
  }
  Future<void> fitGear()async{
    if(busy||watching)return;
    final selection=await showModalBottomSheet<(int,int)>(
      context:nav.currentState!.overlay!.context,isScrollControlled:true,useSafeArea:true,
      backgroundColor:const Color(0xfffaf8f1),showDragHandle:true,
      builder:(_)=>FittingRoom(profile,collar,life.puppy,lab,storePrice));
    if(selection==null||!mounted||busy||watching)return;
    final (part,tier)=selection;
    final key=keys[part];
    if(!owns(profile,part,tier)){
      if(tier==2){
        await checkStore();
        if(!mounted)return;
        await showModalBottomSheet<void>(context:nav.currentState!.overlay!.context,
          showDragHandle:true,builder:(_)=>SingleChildScrollView(child:Padding(
            padding:const EdgeInsets.all(16),child:Column(mainAxisSize:MainAxisSize.min,children:[
              const Text('茶々プラス（買い切り）',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
              const Text('一度の購入で限定ベッド、宝石の飾り、限定の部屋、習慣12枠、達成率の分析が使えます。月額限定の献立・週報機能は含みません。'),
              const SizedBox(height:12),
              if(storeStatus=='ready'&&!premium)FilledButton(onPressed:(){
                Navigator.pop(nav.currentState!.overlay!.context);
                buySlots();
              },child:Text('購入する  ${storePrice??""}'))
              else Text(premium?'ベッドを選べます。':'現在、購入を利用できません。'),
            ]))));
        return;
      }
      setState(()=>watching=true);
      bool earned=false;
      try{earned=subscribed||lab||await watch();}catch(_){}
      if(!mounted)return;
      setState(()=>watching=false);
      if(!earned){
        messenger.currentState?.showSnackBar(const SnackBar(content:Text('視聴が完了しませんでした。今の装備のままです。')));
        return;
      }
    }
    while(mounted&&busy){await Future<void>.delayed(const Duration(milliseconds:50));}
    if(!mounted||tier==2&&!premium)return;
    final next=<String,dynamic>{...profile,key:tier,if(tier==1)'gift$key':true,
      if(part==0&&tier==1)'care':{...pet.v,'bed':true}};
    await save('profile',next);
    if(!mounted||!identical(profile,next))return;
    if(part==0&&tier==1)setState(()=>pet.v['bed']=true);
    messenger.currentState?.showSnackBar(SnackBar(content:Text('${pieces[part]} ・ ${looks[part][tier]} に変更しました')));
  }
  bool get premium=>premiumAccess(profile);
  int get collar {
    final int selected=profile['tag']??0;
    return selected==3&&!premium?0:selected;
  }
  Widget slotOptions(int count,{bool review=false})=>ExpansionTile(
    title:Text(review?'期間を比較する':'習慣の登録枠　$count / ${habitLimit(profile)}'),
    subtitle:Text(subscribed?'茶々プレミアム利用中 ・ 12枠':review?'体重・睡眠・歩数の平均を前の同じ日数と比較。買い切り・月額どちらでも利用できます。':'無料5枠 ・ 広告で6枠 ・ 有料で12枠'),
    onExpansionChanged:(open){if(open)checkStore();},
    children:[
      if(!premium&&!review)ListTile(title:const Text('テスト広告を見て1枠追加'),
        subtitle:const Text('この端末で1回限り'),
        trailing:profile['adSlot']==true?const Icon(Icons.check_circle,color:green):
          TextButton(onPressed:busy||watching?null:()=>earn('slot'),child:Text(watching?'読込中':'広告を見る'))),
      if(!subscribed||profile['paidSlots']==true)ListTile(title:const Text('茶々プラス（買い切り）'),
        subtitle:Text(profile['paidSlots']==true?'購入済み':switch(storeStatus){
          'pending'=>'お支払いの完了を待っています',
          'opening'=>'Google Playで確認中',
          'ready'=>'Google Playの購入画面で確認できます',
          'cancelled'=>'購入をキャンセルしました',
          _=>'現在は購入できません。Google Playでの商品提供が必要です。',
        }),
        trailing:storeStatus=='ready'&&profile['paidSlots']!=true?
          TextButton(onPressed:busy?null:buySlots,child:Text(storePrice??'価格を確認')):null),
      const Padding(padding:EdgeInsets.symmetric(horizontal:16),child:Text('茶々プラスは一度のお支払いで使えます。茶々プレミアム（月額）の契約中も以下の特典が使えます。\n健康記録の期間比較と習慣12枠。旅の表紙選択、限定の部屋・ダイヤ・限定ベッド・よろこびジャンプと、記録日の習慣別達成率が使えます。')),
      TextButton(onPressed:checkStore,child:const Text('購入状況を確認・復元')),
    ]);
  bool syncing=false;
  bool foreground=true;
  String? stepNote;
  String? checked;
  Steps get steps=>Steps(profile);

  Future<void> syncSteps({bool enable=false,bool recent=false}) async {
    if(!mounted||syncing||busy||watching||!foreground||(!enable&&!steps.enabled))return;
    setState(()=>syncing=true);
    try {
      final Object? result;
      if(enable){
        final status=await stepChannel.invokeMethod<String>('enable');
        if(!mounted)return;
        if(status!='ok'){
          await stepProblem(status);
          return;
        }
      }
      final today=date(DateTime.now());
      final dates=enable?[today]:steps.dates(today,recent);
      result=await stepChannel.invokeMethod<Object>('read',{'dates':dates});
      if(!mounted||busy||watching||today!=day||today!=date(DateTime.now()))return;
      if(!enable&&!steps.enabled)return;
      if(result is! Map){
        await stepProblem(result?.toString());
        return;
      }
      final totals=Map<String,dynamic>.from(profile['stepData']??{});
      for(final d in dates){
        final count=result[d];
        if(count is int && count>=0){
          totals[d]=count;
        }else{
          totals.remove(d);
        }
      }
      final next=<String,dynamic>{...profile,'stepAuto':true,'stepData':totals,
        if(enable)'stepStart':today};
      final int? count=result[today];
      final added=count==null||life.gone?0:Steps(next).credit(today,count);
      if(added>0){
        final updated=Care({...profile,'care':pet.v},DateTime.now());
        updated.act('walk',DateTime.now());
        if(added>1)updated.mood(10*(added-1));
        updated.say(life.sick?'今日は休ませてね…':walkPhrase(count!));
        final updatedLife=Life({...profile,'life':life.v},day)..mark('walk');
        next['care']=updated.v;
        next['life']=updatedLife.v;
      }
      await save('profile',next);
      if(!mounted||!identical(profile,next))return;
      setState((){
        if(added>0)refreshPet();
        checked=DateTime.now().toString().substring(11,16);
        stepNote=count==null?'歩数の反映待ちです。歩いたあとに再度更新できます。':null;
      });
    }catch(_){
      if(mounted)await stepProblem('error');
    }finally{
      if(mounted)setState(()=>syncing=false);
    }
  }

  Future<void> stepProblem(String? status) async{
    final stop=status=='unsupported'||status=='denied';
    setState((){
      stepNote=status=='unsupported'?'この端末では標準の歩数計測を利用できません。AndroidとGoogle Playシステムの更新をご確認ください。':
        status=='denied'?'歩数の許可がありません。ヘルスコネクトの「アプリの権限」で許可できます。':
        '歩数を読み込めませんでした。少し待って再度お試しください。';
    });
    if(stop&&steps.enabled)await save('profile',{...profile,'stepAuto':false});
  }

  Future<void> clearSteps() async{
    final ok=await showDialog<bool>(context:nav.currentState!.overlay!.context,builder:(c)=>AlertDialog(
      title:const Text('取り込んだ歩数を削除しますか？'),
      content:const Text('自動取得を停止し、アプリ内の自動取得分を削除します。手入力やヘルスコネクト側の記録、獲得済みの絆は残ります。'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('戻る')),
        TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('削除')),
      ]));
    if(ok!=true||!mounted||busy)return;
    await save('profile',{...profile,'stepAuto':false}..remove('stepData')..remove('stepStart'));
    if(mounted)setState((){checked=null;stepNote=null;});
  }

  void explainSteps(){
    showDialog<void>(context:nav.currentContext!,builder:(ctx)=>AlertDialog(
      title:const Text('今日の目標の決め方'),
      content:SingleChildScrollView(child:Text(
        '今の目標は${steps.goal}歩（${steps.manualGoal?"手動":profile["acceptedGoal"]==null?"仮の目安":"確認済み"}）。\n\n'
        '厚生労働省「健康づくりのための身体活動・運動ガイド2023」では、成人は約8,000歩、65歳以上は約6,000歩に相当する身体活動が目安です。年齢未設定時は成人の目安を表示します。体調や医師の指示を優先してください。\n\n'
        'おまかせでは昨日までの7日間がそろうと平均＋500歩を提案します。年齢別の目安までを提案の上限とします。確認から7日後以降、達成6〜7日は＋500歩、4〜5日は維持、3日以下は平均＋500歩まで引き下げを検討します。これはアプリ独自のルールです。未計測日は除きます。未達で茶々の寿命は縮みません。\n\n'
        '距離は身長の40%を一歩として推定。普通歩行（時速4km、3メッツ）を仮定し、安静時を除く消費量を（3−1）×直近の体重kg×歩行時間で概算します。実際の速度や歩幅で変わります。')),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('閉じる'))]));
  }

  Widget reviewCard(WalkWeek w){
    final n=w.proposal;
    final same=n==steps.goal;
    final quiet=profile['mute']==true||life.gone;
    final words=w.initial?'まずはこの歩数で一緒に歩いてみない？':
      n>steps.goal?'よく歩けたね！ あと500歩増やしてみる？':
      n<steps.goal?'少し目標を下げて、ゆっくり歩こうか？':
      w.hits<=3?'無理せず、目標を見直してもいいよ。':'今週もこのペースでいこう！';
    return Padding(padding:const EdgeInsets.only(top:12),child:Column(children:[
      Text('${w.initial?"最初の提案":"7日中${w.hits}日達成"} ・ ${n}歩',style:const TextStyle(fontWeight:FontWeight.bold)),
      if(!quiet)Text('茶々「$words」'),
      Wrap(spacing:8,alignment:WrapAlignment.center,children:[
        if(!same)TextButton(onPressed:busy||syncing?null:()=>save('profile',w.decide(false)),child:const Text('今のまま')),
        FilledButton(onPressed:busy||syncing?null:()=>save('profile',w.decide(true)),child:Text(same?'このまま続ける':'$n歩にする')),
        if(!w.initial&&w.hits<=3)TextButton(onPressed:busy?null:()=>input('profile','stepGoal','手動で設定','歩',999999),child:const Text('自分で決める')),
      ])
    ]));
  }
  Widget stepSettings()=>panel([
    SwitchListTile(
      title:const Text('歩数を自動取得'),
      subtitle:const Text('ヘルスコネクトの歩数のみ読み取ります。位置情報は使いません。'),
      value:steps.enabled,
      onChanged:busy||syncing?null:(v)async{
        if(v){await syncSteps(enable:true);return;}
        await save('profile',{...profile,'stepAuto':false});
        if(mounted)setState(()=>stepNote=null);
      }),
    if(syncing)const LinearProgressIndicator(),
    if(stepNote!=null)Padding(padding:const EdgeInsets.all(12),child:Text(stepNote!)),
    SwitchListTile(title:const Text('目標歩数をおまかせ'),
      subtitle:const Text('週ごとの提案を確認してから変更できます。'),
      value:!steps.manualGoal,onChanged:busy||syncing?null:(v){
        final next={...profile}..remove('stepGoal')..remove('acceptedGoal')..remove('reviewDay');
        if(!v)next['stepGoal']=steps.goal;
        save('profile',next);
      }),
    ListTile(title:Text('1日の目標 ${steps.goal}歩'),subtitle:const Text('タップで手動設定'),
      trailing:IconButton(onPressed:explainSteps,tooltip:'目標の根拠',icon:const Icon(Icons.info_outline)),
      onTap:busy?null:()=>input('profile','stepGoal','手動で設定','歩',999999)),
    const ExpansionTile(title:Text('歩数とお散歩の仕組み'),children:[Padding(padding:EdgeInsets.all(12),child:Text('許可した日から、起動・復帰時に今日と過去7日分、表示中は約1分ごとに今日の合計を更新します。連携した時計などの歩数も含む場合があります。歩数は端末内に保存し、広告には使いません。\n\n今日の自動取得分は1,000歩ごとに散歩1回・絆1個。絆3個で冒険のスタンプ1個分です。手入力と自動取得は合算しません。')),]),
    if(profile['stepData']!=null)TextButton(onPressed:busy||syncing?null:clearSteps,child:const Text('取り込んだ歩数を削除')),
  ]);

  Widget stepSummary(){
    final value=steps.display(day,widget.data[day]?['steps']);
    final ratio=(value??0)/steps.goal;
    final week=WalkWeek(steps,day,widget.data);
    final km=walkingKm(value,profile['height']);
    final weights=widget.data.keys.where((d)=>d!='profile'&&d.compareTo(day)<=0&&widget.data[d]?['weight']!=null).toList()..sort();
    final kcal=activityKcal(km,weights.isEmpty?profile['initial']:widget.data[weights.last]?['weight']);
    return panel([
      ListTile(
        leading:IconButton(onPressed:explainSteps,tooltip:'歩数の根拠',icon:const Icon(Icons.info_outline)),
        title:Text('目標 ${steps.goal} 歩　${value==null?"—":"${(100*ratio).round()}%"}'),
        subtitle:Text(steps.enabled?
          (stepNote??'ヘルスコネクト ${checked??""}　絆 ${steps.bond} 個'):
          (stepNote??(widget.data[day]?['steps']==null&&steps.read(day)!=null?'保存済みの歩数 ・ 自動取得オフ':'手入力 ・ 設定から自動取得をオンにできます'))),
        trailing:IconButton(tooltip:steps.enabled?'歩数を更新':'歩数の設定',
          onPressed:busy||syncing?null:()=>steps.enabled?syncSteps(recent:true):setState(()=>tab=4),
          icon:Icon(steps.enabled?Icons.refresh:Icons.settings_outlined))),
      LinearProgressIndicator(value:ratio.clamp(0.0,1.0),minHeight:6,color:green),
      const SizedBox(height:10),
      Text('推定 ${km?.toStringAsFixed(2)??"—"} km  ・  ${kcal??"—"} kcal（活動分）'),
      if(value!=null&&kcal==null)const Text('身長と体重を登録すると両方の目安が出ます。'),
      Text('昨日までの7日間　平均 ${week.average??"—"} 歩（${week.counts.length}日分）'),
      if(!steps.manualGoal&&week.counts.length<7)const Text('7日分そろうと目標を提案します。'),
      if(ratio>=1&&!life.afraid&&!life.sick&&!life.gone&&profile['mute']!=true)const Text('茶々「今日もいっぱい歩いたね！」'),
      if(week.due)reviewCard(week),
    ]);
  }

  Future<void> syncClock({bool resume=false}) async{
    if(!foreground)return;
    if(busy||watching||!mounted)return;
    final now=DateTime.now();
    final d=date(now);
    if(d!=day||now.millisecondsSinceEpoch~/60000!=pet.n('tick')~/60000){
      final dayChanged=d!=day;
      if(dayChanged){tipIndex=0;refreshTips();}
      final before=life.gone;
      setState((){day=d;refreshPet();if(!before&&life.gone)tab=0;});
      await keepPet();
      await syncSteps(recent:resume||dayChanged);
    }else if(resume){
      await syncSteps(recent:true);
    }
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.paused&&life.darkEnding&&life.v['reflection']==true){
      setState((){life.v['reflection']=false;tab=0;});
    }
    foreground=state==AppLifecycleState.resumed;
    if(foreground){refreshTips();syncClock(resume:true);}
    if(foreground&&!lab)checkStore();
  }

  final nav = GlobalKey<NavigatorState>();
  final messenger = GlobalKey<ScaffoldMessengerState>();
  late Life life;
  Future<void> selectLife(String mode) async {
    if((!life.unlocked&&mode=='forever')||busy||watching)return;
    final welcome=life.gone;
    final confirmed=await showDialog<bool>(
      context:nav.currentState!.overlay!.context,
      builder:(ctx)=>AlertDialog(
        title:Text(modes[mode]!),
        content:Text('${mode=='life'?'お別れを含みます。怖い演出は設定で許可した場合のみ表示します。\n':''}${explanations[mode]}\n\n健康記録やスタンプ、持ち物は残ります。'),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('戻る')),
          FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(welcome?'迎える':'変更する')),
        ],
      ),
    );
    if(!mounted||busy||confirmed!=true||life.gone!=welcome)return;
    final next=Life({'life':life.v},day)..choose(mode,day);
    final care=welcome?<String,dynamic>{
      for(final k in ['bed','jerky','bone','half'])if(pet.v.containsKey(k))k:pet.v[k],
      'tick':DateTime.now().millisecondsSinceEpoch~/60000*60000,
    }:pet.v;
    await save('profile',{...profile,'life':next.v,'care':care});
    if(mounted)setState((){
      refreshPet();
      if(welcome&&!life.gone)tab=0;
    });
  }

  Widget modesPanel()=>panel([
    if(life.gone)...[
      const Icon(Icons.local_florist_outlined,color:green,size:34),
      const Text('茶々とのお別れ',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      Text(life.v['memory'],textAlign:TextAlign.center),
      if(life.darkEnding&&!allowNight)const Padding(padding:EdgeInsets.all(16),child:Text('茶々と過ごした時間を、ゆっくり振り返ってみよう。')) else if(life.darkEnding)const Padding(padding:EdgeInsets.all(20),child:InkWord(width:128)) else
      const Padding(padding:EdgeInsets.all(16),child:Text('お散歩で見つけた葉っぱも、一緒にお昼寝した日も、ずっと大切な思い出だよ。ありがとう。\n　　　　　　　　　茶々より')),
      if(life.n('farewells')==1)
        const Text('「ずっと一緒」が解放されました',textAlign:TextAlign.center,style:TextStyle(color:green,fontWeight:FontWeight.bold)),
      const Text('次の茶々を迎えるときに選べます。今は選ばず、記録を続けても大丈夫です。'),
    ]else...[
      ListTile(leading:const Icon(Icons.pets,color:green),title:Text(life.label),
        subtitle:Text(modes[life.mode]!)),
      if(!life.unlocked)const Text('初めてのお別れ後に「ずっと一緒」も選べます。'),
      if(life.mode=='life')const Text('12日で1歳。散歩や食事、トイレの清潔さが体調に影響します。習慣の達成は元気の助けになります。体重や減量ペースは寿命に影響しません。'),
    ],
    for(final key in [if(life.unlocked)'forever','grow','life'])
        ListTile(
          title:Text(modes[key]!),
          subtitle:Text(explanations[key]!),
          trailing:Icon(!life.gone&&life.mode==key?Icons.check_circle:Icons.chevron_right,color:green),
          onTap:busy||(!life.gone&&life.mode==key)?null:()=>selectLife(key),
        ),
    if(!life.gone&&life.unlocked)ListTile(title:const Text('前の茶々との思い出'),subtitle:Text(life.v['memory']??'')),
  ]);
  late Care pet;
  void openKitchen([int? slot]){
    nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>Kitchen(program,(values)async{
      if(!mounted||busy)return false;
      final next=<String,dynamic>{...profile,...values};
      await save('profile',next);
      return mounted&&identical(profile,next);
    },slot:slot)));
  }
  void openMotion()=>nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>ExercisePlayer(program)));
  DailyProgram get program=>DailyProgram(profile,widget.data,day);
  Map<String,String> get dailyItems{
    final result={...choices(profile),...program.tasks};
    if(pet.locked&&result.isEmpty)result.addAll(choices({}));
    return result;
  }
  Iterable<String> get petIds=>dailyItems.keys;
  void openClub(){
    final ctx=nav.currentState!.overlay!.context;
    Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>ClubPage(
      Map<String,dynamic>.from(profile['club']??{}),
      (club)async{
        if(!mounted||busy)return false;
        await save('profile',{...profile,'club':club});
        return mounted&&identical(profile['club'],club);
      },
      (weights,habits)=>report(widget.data,day,{
        for(final e in dailyItems.entries)e.key:'${periodOf(profile,e.key)} ・ ${e.value}'
      },weights,habits),
    )));
  }
  int progress=0;
  bool watching=false;
  void refreshPet(){
    life=Life(profile,day)..settle(DateTime.now().millisecondsSinceEpoch);
    life.advance(day,widget.data,choices(profile).keys,Map<String,dynamic>.from(profile['care']??{}));
    if(!allowNight)life.v['reflection']=false;
    pet=Care(profile,DateTime.now());
    if(life.gone){
      pet.v['locked']=false;
      meal=null;
      progress=0;
      return;
    }
    progress=pet.recovery(widget.data,day,petIds);
  }
  Future<void> keepPet()=>save('profile',{...profile,'care':pet.v,'life':life.v});
  String? meal;
  Timer? mealEnd;
  Future<void> act(String key) async {
    if(busy||watching)return;
    if(meal!=null||life.gone)return;
    if(key=='jerky'||key=='bone'){
      if(life.sick||life.afraid)return;
      if(pet.recent(DateTime.now()).length>=2){
        final give=await showDialog<bool>(context:nav.currentContext!,builder:(ctx)=>AlertDialog(
          title:const Text('おやつはひと休み'),
          content:const Text('4時間以内にもう2個食べたよ。次の1個でおなかをこわしてしまうよ。'),
          actions:[
            TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('それでもあげる')),
            FilledButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('あとにする')),
          ]));
        if(!mounted||give!=true||busy||life.gone||life.sick||meal!=null)return;
      }
    }
    if(const {'food','jerky','bone'}.contains(key)){
      if(pet.asleep(DateTime.now()) || (key!='food' && pet.n(key)<1))return;
      setState(()=>meal=key);
      mealEnd=Timer(const Duration(milliseconds:3600),(){
        if(mounted)setState(()=>meal=null);
      });
    }
    if(key=='walk'){
      if(pet.asleep(DateTime.now())||life.sick)return;
      final place=currentPlace(profile['place'] as int?,points(widget.data)+steps.bonus);
      showDialog<void>(context:nav.currentState!.overlay!.context,builder:(_)=>Walk(trail(place),collar,outfit:Outfit.read(profile),puppy:life.puppy,senior:life.senior,quiet:life.afraid));
    }
    if(key=='play'&&life.afraid)key='rough';

    if(key=='rough'||key=='wake'){
      life.disturb(DateTime.now().millisecondsSinceEpoch);
      if(!allowNight)life.v['reflection']=false;
      if(life.n('stress')>=2){
        pet.mood(-8);
        messenger.currentState?.hideCurrentSnackBar();
        if(life.v['reflection']!=true)messenger.currentState?.showSnackBar(const SnackBar(content:Text('茶々が嫌がっています。手を止めて、そっとしておこう。')));
      }
    }
    life.mark(key);
    pet.act(key,DateTime.now());
    if(key=='jerky'||key=='bone')life.snack(pet.recent(DateTime.now()).length);
    if(key=='rough')pet.say('もうやめて… そっとしておいて。');
    progress=pet.recovery(widget.data,day,petIds);
    await keepPet();
  }
  Future<void> checkHabit(String id,bool? value) async{
    if(busy)return;
    final row=widget.data[day]??{};
    await save(day,{...row,id:value,'targets':petIds.toList()});
    if(!mounted||!pet.locked)return;
    setState(()=>progress=pet.recovery(widget.data,day,petIds));
    if(!pet.locked)await keepPet();
  }
  Future<void> earn(String key)async{
    if(busy||watching)return;
    setState(()=>watching=true);
    bool ok=false;
    try{ok=subscribed||lab||await watch();}catch(_){}
    if(!mounted)return;
    setState(()=>watching=false);
    if(ok){
      if(subscribed&&key=='bone')pet.v['half']=1;
      if(key=='slot'){
        await save('profile',{...profile,'adSlot':true});
        return;
      }
      if(key=='bed'){
        final next=<String,dynamic>{...profile,'giftbedding':true,'bedding':1,'care':{...pet.v,'bed':true}};
        await save('profile',next);
        if(mounted&&identical(profile,next))setState(()=>pet.v['bed']=true);
        return;
      }
      pet.reward(key);
      await keepPet();
    }else{
      messenger.currentState?.showSnackBar(const SnackBar(content:Text('広告を読み込めないか、視聴が完了しませんでした。')));
    }
  }
  Future<void> openCard(int i,Journey trip)async{
    final count=stops[i];
    final when=trip.days.length>=count?trip.days[count-1]:'検証用';
    await showDialog<void>(context:nav.currentContext!,builder:(ctx)=>Dialog(
      backgroundColor:const Color(0xfffffcf3),clipBehavior:Clip.antiAlias,
      child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        PostcardArt(i),
        Padding(padding:const EdgeInsets.all(18),child:Column(children:[
          Text('第${i+1}便   ・   $when',style:const TextStyle(color:green)),
          Text(scenes[i],style:const TextStyle(fontSize:21,fontWeight:FontWeight.bold)),
          const SizedBox(height:10),Text(notes[i],style:const TextStyle(height:1.6)),
          const Divider(height:26),
          if(premium)TextButton.icon(icon:const Icon(Icons.push_pin_outlined),
            onPressed:busy?null:(){
              Navigator.pop(ctx);
              save('profile',{...profile,'favorite':i});
            },label:const Text('旅の表紙にする')),
          FilledButton(onPressed:()=>Navigator.pop(ctx),child:const Text('閉じる')),
        ])),
      ]))));
  }
  Future<void> collect(Journey trip)async{
    if(busy||!trip.ready||trip.today!=day||DateTime.now().toIso8601String().substring(0,10)!=day)return;
    final updated={...profile,'journey':trip.collect};
    await save('profile',updated);
    if(!mounted||!identical(updated,profile))return;
    final index=stops.indexOf(trip.collect.length);
    if(index>=0){
      await openCard(index,Journey(day,profile,{},0,0,steps.goal));
    }else{
      messenger.currentState?.showSnackBar(const SnackBar(content:Text('足あとを残したよ。ひと休みしても旅は続くよ。')));
    }
  }
  final albumAnchor=GlobalKey();
  void visitAlbum(){
    setState(()=>tab=3);
    WidgetsBinding.instance.addPostFrameCallback((_){
      final target=albumAnchor.currentContext;
      if(mounted&&target!=null)Scrollable.ensureVisible(target,duration:const Duration(milliseconds:320),curve:Curves.easeOut);
    });
  }
  Widget album(Journey trip){
    final count=lab&&profile['galleryDemo']==true?9:trip.unlocked;
    return panel([
      ListTile(leading:const Icon(Icons.local_post_office_outlined,color:green),
        title:Text('旅の絵はがき　$count / 9'),
        subtitle:const Text('ホームで1日1つ足あとを残すと、通算30日で全9枚。休んでも集めた足あとは残ります。')),
      Padding(padding:const EdgeInsets.all(12),child:Column(children:[
        for(int r=0;r<3;r++)Row(children:[
          for(int i=r*3;i<r*3+3;i++)Expanded(child:Padding(padding:const EdgeInsets.all(3),
            child:ClipRRect(borderRadius:BorderRadius.circular(9),child:i<count?
              GestureDetector(onTap:()=>openCard(i,trip),child:Semantics(button:true,label:scenes[i],child:PostcardArt(i))):
              AspectRatio(aspectRatio:1.5,child:ColoredBox(color:const Color(0xffe9efe8),
                child:Center(child:Text('${stops[i]} 日',style:const TextStyle(color:green,fontWeight:FontWeight.bold)))))))),
        ])
      ])),
      if(!premium)TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('有料プランで好きな絵を表紙に ・ 習慣の登録枠へ')),
    ]);
  }
  final homeScroll=ScrollController();

  Future<void> feedAtHome(String kind)async{
    if(homeScroll.hasClients&&homeScroll.offset>0){
      await homeScroll.animateTo(0,duration:const Duration(milliseconds:180),curve:Curves.easeOut);
    }
    if(!mounted||tab!=0||life.gone)return;
    await act(kind);
  }

  Future<void> chooseSnack()async{
    if(busy||watching||meal!=null||life.gone)return;
    bool earning=false;
    String? note;
    final sheet=ModalBottomSheetRoute<String>(
      isScrollControlled:true,useSafeArea:true,showDragHandle:true,
      builder:(ctx)=>StatefulBuilder(builder:(c,refresh){
        final blocked=pet.asleep(DateTime.now())||life.sick||life.afraid;
        return SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(16,0,16,18),child:Column(
          mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Text('茶々のおやつ',style:Theme.of(c).textTheme.titleLarge),
            const SizedBox(height:8),
            Text(blocked?'今は休ませてあげよう。':'4時間以内に食べたおやつ　${pet.recent(DateTime.now()).length}個 / 2個'),
            if(note!=null)Text(note!,style:const TextStyle(color:green)),
            for(final (key,label) in [('jerky','ジャーキー'),('bone','鹿の骨')])
              ListTile(contentPadding:EdgeInsets.zero,
                title:Text('$label ×${pet.n(key)}'),
                subtitle:pet.n(key)>0?null:Text(subscribed||lab?'受け取り可能':key=='bone'?'視聴 ${pet.n("half")} / 2 回で1個':'広告1回で入手'),
                trailing:pet.n(key)>0
                  ?FilledButton(onPressed:earning||blocked?null:()=>Navigator.pop(c,key),child:const Text('あげる'))
                  :OutlinedButton(onPressed:earning?null:()async{
                    final half=pet.n('half');
                    refresh((){earning=true;note=null;});
                    await earn(key);
                    if(!c.mounted)return;
                    refresh((){
                      earning=false;
                      note=pet.n(key)>0?'${label}を受け取りました':pet.n('half')>half?'あと1回で受け取れます':'受け取れませんでした。もう一度お試しください。';
                    });
                  },child:Text(subscribed||lab?'受け取る':'広告を見る'))),
            if(earning)const LinearProgressIndicator(),
          ])));
      }));
    final key=await nav.currentState!.push(sheet);
    if(key==null||!mounted)return;
    await sheet.completed;
    if(mounted)await feedAtHome(key);
  }

  Widget feedButtons(){
    final asleep=pet.asleep(DateTime.now());
    final disabled=busy||watching||meal!=null||asleep;
    final snacks=pet.n('jerky')+pet.n('bone');
    Widget action(String label,IconData icon,Color background,VoidCallback? tap)=>Expanded(
      child:FilledButton.icon(
        style:FilledButton.styleFrom(backgroundColor:background,foregroundColor:green,
          padding:const EdgeInsets.symmetric(horizontal:6),minimumSize:const Size(0,44)),
        onPressed:tap,icon:Icon(icon,size:19),label:Text(label)));
    return Column(children:[
      const SizedBox(height:8),
      Row(children:[
        action('ごはん',Icons.rice_bowl_outlined,const Color(0xffdeefe1),disabled?null:()=>feedAtHome('food')),
        const SizedBox(width:8),
        action('おやつ',Icons.cookie_outlined,const Color(0xffffe7c5),disabled||life.sick||life.afraid?null:chooseSnack),
      ]),
      if(meal==null&&(asleep||life.sick||life.afraid||snacks>0))
        Text(asleep?'おやすみ中。起きたらごはんにしよう':life.sick||life.afraid?'今はおやつをお休みしています':'ジャーキー ${pet.n("jerky")}個　鹿の骨 ${pet.n("bone")}個',
          style:const TextStyle(color:green,fontSize:12)),
    ]);
  }
  Widget carePanel(){
    final sleeping=pet.asleep(DateTime.now());
    final snacks=pet.recent(DateTime.now()).length;
    Widget button(String title,String key,IconData icon)=>TextButton.icon(
      icon:Icon(icon,size:18),label:Text(title),
      onPressed:busy||watching||meal!=null||((key=='bone'||key=='jerky')&&(life.sick||life.afraid))||(key=='walk'&&life.sick)||(sleeping&&key!='clean')?null:()=>act(key),
    );
    final line=meal==null?(life.afraid?'こわいよ… 近づかないで。':life.upset?'おなかが痛いよ…':life.sick?'横になっていたいな…':pet.line(DateTime.now())):meal=='food'?'もぐもぐ…':'はむっ、かみかみ…';
    return Card(color:Colors.white,elevation:0,margin:const EdgeInsets.symmetric(vertical:5),
      child:Column(children:[
      Row(children:[
        Expanded(child:ExpansionTile(
          tilePadding:const EdgeInsets.only(left:12,right:4),dense:true,
          title:const Text('茶々のようす',style:TextStyle(fontWeight:FontWeight.bold,color:green)),
          subtitle:Text(line,style:const TextStyle(fontSize:13)),children:[
        for(final entry in {'さみしさ':pet.loneliness,'空腹':pet.hunger,'警戒心':life.fear,'おやつの量':(snacks*100~/3).clamp(0,100)}.entries)
          Padding(padding:const EdgeInsets.fromLTRB(18,4,18,12),child:Row(children:[
            SizedBox(width:94,child:Text(entry.key)),
            Expanded(child:LinearProgressIndicator(value:entry.value/100,minHeight:7,borderRadius:BorderRadius.circular(8),color:entry.value>=65?const Color(0xffc7653a):green)),
            if(lab)Text('  ${entry.value}%'),
          ])),
        const Padding(padding:EdgeInsets.all(14),child:Text('さみしい時は一緒に過ごそう。怖がっていたら手を止めてね。おやつは4時間に2個まで。茶々のゲーム内の目安だよ。')),
      ])),
      button('散歩','walk',Icons.directions_walk),
      ]),
      if(pet.dirty)const Text('室内トイレのお掃除が必要です'),
      Wrap(alignment:WrapAlignment.center,children:[
        if(pet.lonely&&!life.afraid)button('そばにいる','stay',Icons.favorite_outline),
        if(pet.dirty)button('掃除','clean',Icons.cleaning_services),
      ]),
      if(snacks>0)Text(snacks>=2?'おやつはしばらくお休みしよう':'4時間以内のおやつ 1個',style:const TextStyle(color:Color(0xff82522c))),
    ]));
  }
  int tab = 0;
  int historyBack = 0;
  bool busy = false;
  String day = date(DateTime.now());
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    if(!lab)habitStore.setMethodCallHandler((call)async{
      if(call.method=='status')await storeUpdate(call.arguments['state'],call.arguments['price'],call.arguments['monthly']==true);
    });
    if(!lab)checkStore();
    refreshPet();
    WidgetsBinding.instance.addPostFrameCallback((_)async{if(mounted&&!busy){await keepPet();await syncSteps(recent:true);}});
    refreshTips();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(seconds: 5), (_) => syncClock());
  }

  @override
  void dispose() {
    if(!lab)habitStore.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    mealEnd?.cancel();
    timer.cancel();
    homeScroll.dispose();
    super.dispose();
  }

  Future<void> save(String key, RowData row) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      // A terminal scene belongs only to this foreground session.
      final stored=key=='profile'&&row['life']?['gone']==true&&row['life']?['reflection']==true
          ? <String,dynamic>{...row,'life':{...Map<String,dynamic>.from(row['life']),'reflection':false}}:row;
      await widget.write(key, stored);
      if (mounted) setState(() => widget.data[key] = row);
    } catch (_) {
      if (mounted)
        messenger.currentState?.showSnackBar(
          const SnackBar(content: Text('保存できませんでした。再度お試しください。')),
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> editMeasurement(String field)async{
    while(mounted&&busy){await Future<void>.delayed(const Duration(milliseconds:60));}
    if(!mounted)return;
    if(field=='weight'){
      await input(day,'weight','体重','kg',999);
    }else{
      await input('profile','goal','目標体重','kg',999);
    }
  }

  Future<void> input(
    String key,
    String field,
    String title,
    String unit,
    num limit,
  ) async {
    String val = widget.data[key]?[field]?.toString() ?? '';
    if(field=='sleep'&&val.isNotEmpty){
      final minutes=(num.parse(val)*60).round();
      val='${minutes~/60}:${(minutes%60).toString().padLeft(2,'0')}';
    }
    final prev=field=='weight'?previousDate(widget.data,key):null;
    final num? seed=widget.data[prev]?['weight']??profile['initial'];
    int revision=0;
    String? error;
    final result = await showDialog<String>(
      context: nav.currentContext!,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          scrollable:true,
          title: Text(key=='profile'?title:'$title　${shortDate(key)}'),
          content:Column(mainAxisSize:MainAxisSize.min,children:[TextFormField(
            key:ValueKey(revision),
            initialValue: val,
            autofocus: true,
            onChanged: (s) => val = s.trim(),
            keyboardType: field=='sleep'?TextInputType.datetime:TextInputType.numberWithOptions(
              decimal: field != 'steps' && field != 'stepGoal' && field != 'years',
            ),
            decoration: InputDecoration(suffixText:unit,errorText:error,helperText:field=='sleep'?'7時間30分 → 7:30 または 7.5':null),
          ),
          if(field=='weight')...[
            if(seed!=null)TextButton(onPressed:()=>refresh((){val=seed.toString();revision++;error=null;}),
              child:Text('${prev==null?"開始時":shortDate(prev)} の ${seed}kg を使う')),
            Wrap(alignment:WrapAlignment.spaceEvenly,spacing:8,children:[
              for(final offset in [-1,1])OutlinedButton(style:OutlinedButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:8)),onPressed:(){
                final base=parseEntry(field,val)??(val.isEmpty?seed:null);
                if(base==null){refresh(()=>error='体重を入力してください');return;}
                refresh((){val=(((base*10).round()+offset)/10).clamp(.1,999).toStringAsFixed(1);revision++;error=null;});
              },child:Text(offset<0?'−0.1':'+0.1')),
            ]),
          ]]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('戻る'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: const Text('消去'),
            ),
            FilledButton(
              onPressed: () {
                final x = parseEntry(field,val);
                if (x == null ||
                    !x.isFinite ||
                    (field == 'years' && (x is! int || x<18)) || (field == 'height' && x < 50) ||
                    x < 0 ||
                    x > limit ||
                    ((field == 'steps'||field == 'stepGoal') && x is! int) ||
                    (x == 0 && field != 'steps' && field != 'sleep')) {
                  refresh(() => error = '入力値を確認してください');
                  return;
                }
                if(field=='goal'&&unsafeGoal(profile['height'],profile['years'],x)){
                  refresh(()=>error='年齢と身長に対して目標が低すぎます');
                  return;
                }
                Navigator.pop(ctx, x.toString());
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    while(mounted&&busy){await Future<void>.delayed(const Duration(milliseconds:60));}
    if(!mounted)return;
    final row = <String, dynamic>{...?widget.data[key]};
    if (result.isEmpty) {
      row.remove(field);
    } else {
      row[field] = num.parse(result);
    }
    if(field=='stepGoal'){
      row.remove('reviewDay');
      row.remove('acceptedGoal');
    }
    await save(key, row);
  }

  int tipIndex = 0;
  Future<void> refreshTips({bool force=false})async{
    final feed=widget.feed;
    if(feed==null||feed.loading||profile['mute']==true||(!force&&profile['tipAuto']!=true))return;
    final pending=feed.refresh(date(DateTime.now()),force:force);
    if(force)setState((){});
    await pending;
    if(mounted)setState((){});
  }
  RowData get profile => widget.data['profile'] ?? <String, dynamic>{};
  Future<void> editHabit([String? id]) async {
    final list = choices(profile);
    if(id==null && list.length>=habitLimit(profile))return;
    String period=id==null?'いつでも':periodOf(profile,id);
    String value = list[id] ?? '';
    String? error;
    final result = await showDialog<String>(
      context: nav.currentContext!,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          scrollable: true,
          title: Text(id == null ? '習慣を追加' : '習慣を編集'),
          content: Column(mainAxisSize:MainAxisSize.min,children:[
            Wrap(spacing:4,children:[
              for(final part in periods)ChoiceChip(
                label:Text(part),selected:period==part,
                onSelected:(_)=>update((){period=part;error=null;}),
              ),
            ]),
            TextFormField(
            initialValue: value,
            autofocus: true,
            maxLength: 60,
            decoration: InputDecoration(
              hintText: '例　夕食後に歯を磨く',
              errorText: error,
            ),
            onChanged: (s) => value = s.trim(),
          )]),
          actions: [
            if (id != null)
              TextButton(
                onPressed: () => Navigator.pop(ctx, ''),
                child: const Text('一覧から外す'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('戻る'),
            ),
            FilledButton(
              onPressed: () {
                if (value.isEmpty ||
                    sameHabit(list,profile,id,value,period)) {
                  update(() => error = value.isEmpty?'習慣名を入力してください':'この時間帯には登録済みです');
                  return;
                }
                Navigator.pop(ctx, value);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    final slots=Map<String,String>.from(profile['periods']??{});
    if (result.isEmpty) {
      list.remove(id);
      slots.remove(id);
    } else {
      if(id==null && list.length>=habitLimit(profile))return;
      final key=id??'habit_${DateTime.now().microsecondsSinceEpoch}';
      list[key]=result;
      slots[key]=period;
    }
    await save('profile', {...profile, 'items': list,'periods':slots});
  }

  Widget tips() {
    final height = profile['height'];
    final days =
        widget.data.keys
            .where(
              (d) =>
                  d != 'profile' &&
                  d.compareTo(day) <= 0 &&
                  widget.data[d]?['weight'] != null,
            )
            .toList()
          ..sort();
    final w = days.isEmpty
        ? profile['initial']
        : widget.data[days.last]?['weight'];
    final start = profile['initial']??(days.isEmpty?null:widget.data[days.first]?['weight']);
    final seed=DateTime.parse(day).difference(DateTime(2026)).inDays.abs();
    final extras=dailyTips(widget.feed?.book??{},DateTime.parse(day));
    final messages = [
      if(w==null||height==null)worldTips[seed%worldTips.length],
      if (w != null && height != null)
        '成人の体格の目安、BMIは${(w * 10000 / height / height).toStringAsFixed(1)}。身長と${days.isEmpty ? '開始時' : '直近'}の体重から計算したよ。体脂肪率とは別の指標だよ。',
      for(int j=0;j<extras.length||j+1<worldTips.length;j++)...[
        if(j+1<extras.length)extras[j+1],
        if(j+1<worldTips.length)worldTips[(seed+j+1)%worldTips.length],
      ],
      if (start != null && days.isNotEmpty)
        '開始時からの変化は${w > start ? '+' : ''}${(w - start).toStringAsFixed(1)} kg。グラフで数日分の流れを見てみよう。',
      '${fiber(profile['sex'] ?? '', profile['age'] ?? '')} 次の食事で、みそ汁にきのこを足してみるのはどう？',
      '座りっぱなしが続いたら、次の休憩で少し体を動かしてみよう。無理のない範囲でね。',
      '「習慣」の鉛筆ボタンで、自分が続けたいことに書き換えられるよ。',
    ];
    return panel([
      ListTile(
        leading: const Icon(Icons.pets, color: green),
        title: const TipTitle(),
        subtitle: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          if(profile['club']?['note']!=null)Container(
            padding:const EdgeInsets.all(10),margin:const EdgeInsets.symmetric(vertical:8),
            decoration:BoxDecoration(color:const Color(0xffe8f5ec),borderRadius:BorderRadius.circular(12)),
            child:Text('トレーナーより\n${profile["club"]["note"]["message"]}',style:const TextStyle(color:green))),
          if(extras.isNotEmpty&&tipIndex%messages.length==0)
            Padding(padding:const EdgeInsets.only(bottom:6),child:Text(extras.first,style:const TextStyle(color:green))),
          Text("${(profile['nickname']??'').isEmpty?'':'${profile['nickname']}、'}${messages[tipIndex % messages.length]}"),
          if(w!=null&&height!=null&&tipIndex%messages.length==0)
            Text(worldTips[seed%worldTips.length]),
        ]),
        trailing: IconButton(
          tooltip: '次のひとこと',
          icon: const Icon(Icons.arrow_forward_ios, size: 17),
          onPressed: () => setState(() => tipIndex++),
        ),
      ),
    ]);
  }

  Widget metric(
    String key,
    String field,
    String title,
    String unit,
    num limit,
  ) {
    final auto=field=='steps'&&steps.enabled&&steps.read(key)!=null;
    final x=field=='steps'?steps.display(key,widget.data[key]?[field]):widget.data[key]?[field];
    return ListTile(
      title: Text(auto?'歩数（自動）':title),
      trailing: Text(
        x == null ? '＋ 入力' : '$x $unit',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xff17624b),
          fontSize: 17,
        ),
      ),
      onTap: busy||auto ? null : () => input(key, field, title, unit, limit),
    );
  }

  Widget panel(List<Widget> children) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 14),
    child: Column(children: children),
  );
  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final row = data[day] ?? <String, dynamic>{};
    final items=dailyItems;
    final manualCount=choices(profile).length;
    final plan=program;
    final details=plan.details;
    final planOptions=panel([PlanOptions(plan,busy?null:(k,v)=>save('profile',{...profile,k:v,
      if(v==true&&(k=='autoFood'||k=='autoMove'))'coachMode':coachMode}))]);
    final letter=!life.gone&&!life.afraid&&!life.sick&&profile['mute']!=true;
    final started=profile['coachMode']!=null||plan.active;
    final setup=panel([GuideEntry(busy?null:setupStyle,mode:usage(profile))]);
    final done = items.keys.where((h) => row[h] == true).length;
    final trip=Journey(day,profile,row,done,steps.display(day,row['steps'])??0,steps.goal);
    final total = points(data)+steps.bonus;
    final place=premium&&profile['place']==-2?-2:currentPlace(profile['place'] as int?,total);

    final now = DateTime.parse(day);
    final week=List.generate(7,(i)=>dayOffset(day,historyBack+i));
    final style=collar;
    final dashboard=WeightCard(data,day,Series(data,steps,day,7,'weight'),
      busy?null:()=>editMeasurement('weight'),
      busy?null:()=>editMeasurement('goal'),
      ()=>setState(()=>tab=2));
    final chart=panel([Review(data,steps,day,premium,(d,f){
      if(!busy)input(d,f,fields[f]!,f=='weight'?'kg':f=='steps'?'歩':'時間',f=='weight'?999:f=='steps'?999999:24);
    })]);
    final checks = panel([
      if(pet.locked)ListTile(
        title:const Text('茶々と仲直りしよう'),
        subtitle:Text('習慣をあと${recoveryGoal(items.length)-progress}個達成すると仲直りできます。翌日にも引き継げます。'),
      ),

      ListTile(
        leading: SizedBox.square(
          dimension: 30,
          child: CircularProgressIndicator(
            value: items.isEmpty ? 0 : done / items.length,
            color: green,
            backgroundColor: const Color(0xffdeefe1),
          ),
        ),
        title: Text(
          '今日の習慣  $done / ${items.length}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: tab == 0
            ? TextButton(
                onPressed: () => setState(() => tab = 1),
                child: const Text('編集・一覧'),
              )
            : null,
      ),
      if (tab == 1)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('朝・昼・晩・いつでもの合計です。時間を決めない習慣は「いつでも」に。鉛筆で変更できます。'),
        ),
      if(tab==1&&plan.food)Container(
        width:double.infinity,margin:const EdgeInsets.all(12),padding:const EdgeInsets.all(12),
        decoration:BoxDecoration(color:const Color(0xffedf5ec),borderRadius:BorderRadius.circular(16)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(plan.maintain?'目標に到達 ・ 維持の献立例':'目標 ${profile["goal"]} kg まであと ${(plan.current!-profile["goal"]).toStringAsFixed(1)} kg',
            style:const TextStyle(fontWeight:FontWeight.bold,color:green)),
          Text('間食の例　${plan.snack}'),
          const Text('ご飯は炊いた後、肉・魚や野菜は調理前の可食部の重さです。主菜は食品の重さです。分量は一例。空腹や活動量に合わせて主食や副菜を補いましょう。',style:TextStyle(fontSize:12)),
        ])),
      if(tab==1&&plan.move)Padding(padding:const EdgeInsets.all(12),child:Text('${plan.basis}\n体調が悪い日は休み、痛みやめまいが出たら中止しましょう。')),
      if(tab==1&&plan.food)const Padding(padding:EdgeInsets.all(12),child:Text('食べ過ぎたと感じても、次の食事は抜かず、いつもの量とリズムに戻しましょう。')),
      for(final period in periods)
        if(items.keys.any((k)=>periodOf(profile,k)==period))...[
          Align(alignment:Alignment.centerLeft,child:Padding(
            padding:const EdgeInsets.fromLTRB(16,10,16,0),
            child:Text(period,style:const TextStyle(color:green,fontWeight:FontWeight.bold)))),
          for(final e in items.entries.where((e)=>periodOf(profile,e.key)==period))
        ...[CheckboxListTile(
          subtitle:tab!=1||details[e.key]==null?null:Text(details[e.key]!),
          secondary: tab == 1 && !autoLabels.containsKey(e.key)
              ? IconButton(
                  tooltip: '習慣を編集',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: busy ? null : () => editHabit(e.key),
                )
              : const Icon(Icons.checklist, color: green),
          title: Text(e.value, style: const TextStyle(fontSize: 14)),
          checkboxShape: const CircleBorder(),
          value: row[e.key] == true,
          onChanged: busy
              ? null
              : (v) => checkHabit(e.key,v),
        ),
        if(tab==1&&mealPeriods.containsKey(e.key)&&plan.food)
          TextButton.icon(onPressed:()=>openKitchen(int.parse(e.key.substring(5))),icon:const Icon(Icons.menu_book),label:Text('${mealPeriods[e.key]}の材料と手順')),
        if(tab==1&&mealPeriods.containsKey(e.key)&&subscribed)
          Align(alignment:Alignment.centerRight,child:TextButton.icon(icon:const Icon(Icons.swap_horiz),
            onPressed:busy||row[e.key]==true?null:()=>swapMeal(int.parse(e.key.substring(5))),
            label:Text('${mealPeriods[e.key]}の食事を置き換える'))),
        if(tab==1&&e.key=='_move')ExpansionTile(title:const Text('動き方と注意点'),children:[
          Padding(padding:const EdgeInsets.all(14),child:Text(plan.how))]),
        ],
        ],
      if(tab==1)slotOptions(manualCount),
      if ((tab == 1 || items.isEmpty) && manualCount<habitLimit(profile))
        TextButton.icon(
          onPressed: busy ? null : () => editHabit(),
          icon: const Icon(Icons.add),
          label: const Text('習慣を追加'),
        ),
    ]);
    final lake = Lake(stats:dashboard,lonely:pet.lonely,senior:life.senior,sick:life.sick,afraid:life.afraid,premium:premium,outfit:Outfit.read(profile),puppy:life.puppy,place:place,meal:meal,sleeping:pet.asleep(DateTime.now()),locked:pet.locked,care:act,
      style: style,
      done: done,
    );
    Widget tile(
      String field,
      String label,
      String unit,
      num limit,
      IconData icon,
      Color color,
    ) {
      final auto=field=='steps'&&steps.enabled&&steps.read(day)!=null;
      final x=field=='steps'?steps.display(day,row[field]):row[field];
      final mins = x == null ? 0 : (x * 60).round();
      return Expanded(
        child: panel([
          InkWell(
            onTap: busy ? null : auto ? ()=>syncSteps(recent:true) : () => input(day, field, label, unit, limit),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(auto?'歩数（自動）':label),
                        FittedBox(
                          child: Text(
                            x == null
                                ? '＋ 入力'
                                : field == 'sleep'
                                ? '${mins ~/ 60}時間${mins % 60}分'
                                : '$x 歩',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      );
    }

    final metrics = Row(
      children: [
        tile(
          'sleep',
          '睡眠',
          '時間',
          24,
          Icons.nightlight_round,
          const Color(0xff8485dc),
        ),
        const SizedBox(width: 10),
        tile(
          'steps',
          '歩数',
          '歩',
          999999,
          Icons.directions_walk,
          const Color(0xffe88840),
        ),
      ],
    );
    final pages = <List<Widget>>[
      [
        if(life.gone)modesPanel(),
        if(life.gone)dashboard else ...[
          Text(life.label,style:const TextStyle(color:green,fontWeight:FontWeight.bold)),
          const SizedBox(height:6),
          lake,
          feedButtons(),
          carePanel(),
          if(life.sick)ListTile(
            title:Text(life.upset?'おやつを食べすぎて、おなかをこわしました':life.v['critical']==true?'茶々がぐったりしています':'今日は体調が悪いみたい…'),
            subtitle:Text(life.upset?'動物病院で診てもらおう。':'放っておくと命に関わります。動物病院で治療できます。'),
            trailing:FilledButton(onPressed:busy?null:()async{
              if(life.upset)pet.v.remove('treatTimes');life.treat();pet.say('診てもらって元気になったよ！');await keepPet();
            },child:const Text('無料で治療')),
          ),

        ],
        dashboard.summary(),
        metrics,
        const SizedBox(height:10),
        panel([ListTile(leading:const Icon(Icons.checklist,color:green),
          title:Text('今日の習慣　$done / ${items.length}'),
          subtitle:Text(plan.active?[if(plan.food)'週間献立・買い物',if(plan.move)'運動のお手本'].join(' ・ '):'チェック・習慣の編集'),
          trailing:const Icon(Icons.chevron_right),onTap:()=>setState(()=>tab=1))]),
        if(!started&&!life.gone&&!trip.ready)panel([GuideEntry(busy?null:setupStyle)]),
        DailyRoute(trip,busy?null:()=>collect(trip),visitAlbum,[
          busy?null:()=>showDialog<void>(context:nav.currentContext!,builder:(ctx)=>SimpleDialog(
            title:const Text('今日の記録'),children:[
              SimpleDialogOption(onPressed:(){Navigator.pop(ctx);editMeasurement('weight');},child:const Text('体重を記録')),
              SimpleDialogOption(onPressed:(){Navigator.pop(ctx);input(day,'sleep','睡眠','時間',24);},child:const Text('睡眠を記録')),
            ])),
          ()=>setState(()=>tab=1),
          busy?null:()=>steps.enabled?syncSteps(recent:true):input(day,'steps','歩数','歩',999999),
        ],premium?profile['favorite']:null),
        if(!started&&!life.gone&&trip.ready)panel([GuideEntry(busy?null:setupStyle)]),
        if(now.weekday==7)panel([WeekCard(day,data,steps,subscribed,letter,home:true)]),
        if(letter)tips(),
      ],
      [
        if(plan.active)Wrap(alignment:WrapAlignment.center,children:[
          if(plan.food)FilledButton.tonalIcon(icon:const Icon(Icons.shopping_basket_outlined),onPressed:()=>openKitchen(),label:const Text('週間献立・買い物')),
          if(plan.move)FilledButton.tonalIcon(icon:const Icon(Icons.play_circle_outline),onPressed:openMotion,label:const Text('運動のお手本')),
        ]),
        checks,
        if(usage(profile)!=coachMode&&!plan.active)setup,
      ],
      [
        chart,
        stepSummary(),
        panel([WeekCard(day,data,steps,subscribed,letter)]),
        if(plan.bmi!=null)panel([ListTile(title:const Text('BMI ・ 直近の体重から計算'),trailing:Text(plan.bmi!.toStringAsFixed(1),style:const TextStyle(fontSize:20,color:green,fontWeight:FontWeight.bold)))]),
        if(!premium)panel([slotOptions(manualCount,review:true)]),
        if(premium)panel([
          ExpansionTile(title:const Text('習慣別の達成率 ・ 直近30日'),
            subtitle:const Text('習慣を記録した日のうち、その項目があった日を集計'),
            children:[
              for(final item in items.entries)Builder(builder:(_){
                final (n,d)=recordedRate(data,List.generate(30,(i)=>date(DateTime(now.year,now.month,now.day-i))),item.key);
                return ListTile(title:Text('${periodOf(profile,item.key)} ・ ${item.value}'),
                  subtitle:LinearProgressIndicator(value:d==0?0:n/d),
                  trailing:Text(d==0?'未記録':'$n/$d日 ・ ${(n*100/d).round()}%'));
              }),
            ]),
        ]),
        Row(children:[
          IconButton(tooltip:'前の7日間',onPressed:()=>setState(()=>historyBack+=7),icon:const Icon(Icons.chevron_left)),
          Expanded(child:Text('${week.last} 〜 ${shortDate(week.first)}',textAlign:TextAlign.center)),
          IconButton(tooltip:'次の7日間',onPressed:historyBack==0?null:()=>setState(()=>historyBack-=7),icon:const Icon(Icons.chevron_right)),
        ]),
        if(historyBack>0)TextButton(onPressed:()=>setState(()=>historyBack=0),child:const Text('今日に戻る')),
        const Text('日付を選んで修正'),
        panel([
          for (final d in week)
            Builder(
              builder: (_) {
                final r = data[d] ?? {};
                final target = d == day
                    ? items.keys
                    : (r['targets'] as List?)?.cast<String>() ?? habits;
                final n = target.where((h) => r[h] == true).length;
                return ExpansionTile(
                  title: Text('${d.substring(5)}   習慣 $n / ${target.length}'),
                  subtitle: Text(
                    r['weight'] == null ? '体重未記録' : "${r['weight']} kg",
                  ),
                  children: [
                    metric(d, 'weight', '体重', 'kg', 999),
                    metric(d, 'sleep', '睡眠', '時間', 24),
                    metric(d, 'steps', '歩数', '歩', 999999),
                  ],
                );
              },
            ),
        ]),
      ],
      [
        if(!life.gone)...[
        Lake(lonely:pet.lonely,senior:life.senior,sick:life.sick,afraid:life.afraid,premium:premium,outfit:Outfit.read(profile),puppy:life.puppy,place:place,meal:meal,sleeping:pet.asleep(DateTime.now()),locked:pet.locked,care:act,style: style, done: done),
        const SizedBox(height: 12),
        const Text('茶々をタップしてお手。連続で触ると…？\n長押しでお昼寝、横に払うとボール遊び。'),
        const SizedBox(height: 12),
        const Text('首輪のチャーム',style:TextStyle(fontWeight:FontWeight.bold,color:green)),
        Wrap(
          spacing: 6,
          children: [
            for (int i = 0; i < (premium?4:3); i++)
              ChoiceChip(
                avatar:i==0?null:Image.asset('assets/charm$i.webp',width:22,height:22),
                showCheckmark:false,
                label: Text(['なし', 'お花', '星','ダイヤ'][i]),
                selected: style == i,
                onSelected: busy
                    ? null
                    : (_) => save('profile', {...?data['profile'], 'tag': i}),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ],
        panel([ListTile(
          leading:Image.asset('assets/nest2.webp',width:62),
          title:const Text('茶々のベッド',style:TextStyle(fontWeight:FontWeight.bold,color:green)),
          subtitle:const Text('ベッドの選択とプレビュー'),
          trailing:const Icon(Icons.chevron_right),onTap:busy||watching?null:fitGear),
          Padding(padding:const EdgeInsets.fromLTRB(16,0,16,12),child:Wrap(spacing:8,children:[
            for(int i=0;i<1;i++)if(Outfit.read(profile).at(i)>0)
              Text(looks[i][Outfit.read(profile).at(i)],style:const TextStyle(color:green,fontSize:12))
          ])),
        ]),
        if(!life.gone)panel([
      ExpansionTile(title:const Text('ベッドを受け取る'),subtitle:Text(subscribed?'茶々プレミアム ・ 広告なし':watching?'広告を読み込み中…':'テスト広告を見て受け取る'),
        children:[
          for(final e in {'bed':'ミルクティーのベッド'}.entries)
            ListTile(title:Text(e.value),
              subtitle:Text(e.key=='bed'&&pet.bed?'入手済み・冒険の「茶々のベッド」で変更':subscribed?'広告なしで受け取れます':e.key=='bone'?'視聴 ${pet.n("half")} / 2 回で1個':'広告1回で入手'),
              trailing:e.key=='bed'&&pet.bed?const Icon(Icons.check_circle,color:green):
                TextButton(onPressed:busy||watching?null:()=>earn(e.key),child:Text(subscribed?'受け取る':'広告を見る'))),
        ]),
        ]),
        KeyedSubtree(key:albumAnchor,child:album(trip)),
        if(premium)...[
          ListTile(leading:const SizedBox(width:62,height:46,child:PlaceView(-2)),
            title:const Text('夕暮れの山荘'),subtitle:const Text('茶々プラス・茶々プレミアム共通'),
            trailing:Icon(place==-2?Icons.check_circle:Icons.chevron_right),
            onTap:busy?null:()=>save('profile',{...profile,'place':-2})),
          const Text('起きている茶々をダブルタップすると、よろこびジャンプ！'),
        ],
        Text('背景を選ぶ ・ 合計 $total 個（絆ボーナス ${steps.bonus} 個）'),
        const SizedBox(height: 14),
        panel([
          for(final m in places.entries)
            ListTile(
              enabled:total>=requiredStamps[m.key]!,
              selected:place==m.key,
              leading:ClipRRect(borderRadius:BorderRadius.circular(9),
                child:SizedBox(width:62,height:46,child:PlaceView(m.key))),
              title:Text(m.value),
              subtitle:Text(total<requiredStamps[m.key]! ?'あと ${requiredStamps[m.key]!-total} 個':place==m.key?'今の背景':'タップして移動'),
              trailing:Icon(total<requiredStamps[m.key]! ?Icons.lock_outline:place==m.key?Icons.check_circle:Icons.chevron_right),
              onTap:busy||total<requiredStamps[m.key]! ?null:()async{
                await save('profile',{...profile,'place':m.key});
                if(mounted && profile['place']==m.key){
                  messenger.currentState?.showSnackBar(SnackBar(
                    duration:const Duration(seconds:2),content:Text('${m.value}に移動したよ！'),
                    action:SnackBarAction(label:'ホーム',onPressed:()=>setState(()=>tab=0))));
                }
              },
            ),
        ]),
        const Text('どの習慣も1日1個。チェックを外すとスタンプも戻ります。'),
      ],
      [
        setup,
        if(usage(profile)==coachMode||plan.active)planOptions,

        panel([ListTile(leading:const Icon(Icons.groups_outlined),title:const Text('ジム連携 ・ 試用版'),
          subtitle:Text(profile['clubBox']!=null?'連携情報を開けません。端末のロック解除後に再起動してください。':'会員とトレーナーがコードで記録と返信を交換します。使い方はこちら'),trailing:const Icon(Icons.chevron_right),onTap:busy||profile['clubBox']!=null?null:openClub)]),
        if(!lab)stepSettings(),
        if(!lab)panel([
          if(widget.replace!=null)ListTile(leading:const Icon(Icons.folder_outlined),title:const Text('記録の管理'),subtitle:const Text('バックアップ・復元・体重CSV・全記録の削除'),onTap:busy||syncing||watching?null:manageRecords),
          ListTile(leading:const Icon(Icons.privacy_tip_outlined),title:const Text('プライバシーと健康情報'),onTap:()=>nav.currentState!.push(MaterialPageRoute<void>(builder:(_)=>const PrivacyPage()))),
        ]),
        if(!lab&&const bool.fromEnvironment('CHACHA_LAB'))
          panel([ListTile(title:const Text('管理者モード'),leading:const Icon(Icons.science_outlined),
            subtitle:const Text('確認版専用。全エリア解放済みの試用データで検証します。終了すると変更は消えます。'),
            onTap:openLab)]),
        panel([
          const ListTile(leading:Icon(Icons.pets,color:green),title:TipTitle()),
          SwitchListTile(
            title: const Text('ミュート',maxLines:1),
            subtitle: const Text('茶々の動きはそのまま、ひとことを非表示にします。'),
            value: profile['mute'] == true,
            onChanged: busy
                ? null
                : (v) async {await save('profile', {...profile, 'mute': v});if(mounted&&!v)refreshTips();},
          ),
          SwitchListTile(
            title:const Text('自動更新',maxLines:1),
            subtitle:const Text('新しいひとことが自動で追加されます。ミュート中はお休みします。'),
            value:profile['tipAuto']==true,
            onChanged:busy?null:(v)async{
              await save('profile',{...profile,'tipAuto':v});
              if(v&&mounted)refreshTips();
            },
          ),
          if(widget.feed!=null&&profile['mute']!=true)
            ListTile(title:Text(widget.feed!.checked==null?'内蔵のひとことを使用中':'最終確認 ${widget.feed!.checked}'),
              subtitle:widget.feed!.retry!=null?const Text('更新できなかったため保存済みの内容を表示中です。'):null,
              trailing:TextButton(onPressed:widget.feed!.loading?null:()=>refreshTips(force:true),
                child:Text(widget.feed!.loading?'確認中':'今すぐ確認'))),
          const ExpansionTile(
            title: Text('出典と使い方'),
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  '成人向けの一般情報です。性別と年齢区分は食物繊維の参考値に使います。妊娠・授乳中や食事・運動の制限がある場合は個別の指示を優先してください。\n厚生労働省「日本人の食事摂取基準（2025年版）」食物繊維、「健康づくりのための身体活動・運動ガイド2023」、e-ヘルスネット「BMI」\n環境省「花粉症環境保健マニュアル」「熱中症環境保健マニュアル」、内閣府「大雪への備え」\n海外の話題：英国NHS「5 A Day」、米国CDC「About Sleep」、カナダ食事ガイド「Eat meals with others」、WHO「Physical activity」。海外の目安はその国での例です。',
                ),
              ),
            ],
          ),
        ]),

        membership(),
        modesPanel(),
        if(life.mode=='life')panel([
          SwitchListTile(title:const Text('怖い演出を許可する'),
            subtitle:const Text('茶々が嫌がる行動が続くと、暗い映像、怖い顔や文字が表示されます。いつでも閉じられます。'),
            value:profile['nightVisual']==true,onChanged:busy?null:(v)=>save('profile',{...profile,'nightVisual':v,'nightAudio':false})),
          if(profile['nightVisual']==true)SwitchListTile(title:const Text('いのちモードの演出音'),
            subtitle:const Text('不気味な効果音を再生します。'),
            value:profile['nightAudio']==true,onChanged:busy?null:(v)=>save('profile',{...profile,'nightAudio':v})),
        ]),
        const Text(
          '睡眠は手入力です。睡眠は7時間30分なら7:30 または 7.5と入力してください。記録は端末内に保存され、アンインストールすると消えます。',
        ),
      ],
    ];
    return MaterialApp(
      navigatorKey: nav,
      scaffoldMessengerKey: messenger,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily:const bool.fromEnvironment("STORE_SHOTS")?"StoreJP":null,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff17624b)),
        scaffoldBackgroundColor: const Color(0xfff6f6ef),
      ),
      home: Builder(
        builder: (ctx) => Stack(fit:StackFit.expand,children:[
          TickerMode(enabled:!showingNight,child:Offstage(
            offstage:showingNight,child:Scaffold(
          appBar: AppBar(
            leading:lab?IconButton(tooltip:'検証終了',onPressed:widget.exitLab,icon:const Icon(Icons.close)):null,
            title: FittedBox(
              child: Text(
                lab?'検証中 ・ ${labels[tab]}':tab == 0 ? 'Chacha Health' : labels[tab],
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            actions: [
              if(lab)labMenu() else Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${now.month}月${now.day}日（${'月火水木金土日'[now.weekday - 1]}）',
                ),
              ),
            ],
          ),
          body: ListView(
            key: ValueKey((tab,life.mode,life.gone)),
            controller:tab==0?homeScroll:null,
            padding: const EdgeInsets.all(16),
            children: [
              Column(crossAxisAlignment:CrossAxisAlignment.stretch, children:pages[tab]),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [
              for (int i = 0; i < 5; i++)
                NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
            ],
          ),
        ))),
          if(showingNight)ReflectionScene(
          gone:life.gone,sound:profile['nightAudio']==true,
          close:(){
            if(busy)return;
            setState((){
              life.v['reflection']=false;
              life.v['stress']=0;
              tab=0;
            });
            keepPet();
          }),
        ]),
      ),
    );
  }
}


class TipTitle extends StatelessWidget {
  const TipTitle({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder:(context,box){
    const full='茶々からのひとこと';
    final style=DefaultTextStyle.of(context).style.copyWith(fontWeight:FontWeight.bold);
    final painter=TextPainter(
      text:TextSpan(text:full,style:style),
      textDirection:Directionality.of(context),
      textScaler:MediaQuery.textScalerOf(context),
      locale:Localizations.maybeLocaleOf(context),
    )..layout();
    final fits=painter.width.ceil()<=box.maxWidth;
    painter.dispose();
    return Align(alignment:Alignment.centerLeft,child:FittedBox(
      fit:BoxFit.scaleDown,
      child:Text(fits?full:'ひとこと',style:style,maxLines:1,softWrap:false,semanticsLabel:full),
    ));
  });
}
