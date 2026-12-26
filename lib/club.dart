import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'wellness.dart' show dayOffset;

typedef RecordMap=Map<String,dynamic>;
const _vault=MethodChannel('chacha/club');
Future<RecordMap> readClub(String text)async{
  final json=await _vault.invokeMethod<String>('read',text);
  return jsonDecode(json!) as RecordMap;
}
Future<RecordMap> storeClub(RecordMap row)async{
  if(row['club']==null)return row;
  final copy={...row}..remove('club');
  final box=await _vault.invokeMethod<String>('save',jsonEncode(row['club']));
  if(box==null||box.isEmpty)throw StateError('Club storage unavailable');
  return {...copy,'clubBox':box};
}
final _cipher=AesGcm.with256bits();
Future<String> invite()async=>'CC1-${base64UrlEncode(await (await _cipher.newSecretKey()).extractBytes())}';
SecretKey _key(String invite){
  if(!invite.startsWith('CC1-')||invite.length!=48)throw const FormatException();
  final bytes=base64Url.decode(invite.substring(4));
  if(bytes.length!=32)throw const FormatException();
  return SecretKey(bytes);
}
Future<String> seal(String secret,String kind,RecordMap data)async{
  final json=jsonEncode({...data,'type':kind,'time':DateTime.now().toUtc().millisecondsSinceEpoch});
  final box=await _cipher.encrypt(utf8.encode(json),secretKey:_key(secret));
  return 'CH1-${base64UrlEncode(box.concatenation())}';
}
Future<RecordMap> unseal(String secret,String kind,String token,int last)async{
  if(token.length>32000||!token.startsWith('CH1-'))throw const FormatException();
  final box=SecretBox.fromConcatenation(base64Url.decode(token.substring(4)),nonceLength:12,macLength:16);
  final bytes=await _cipher.decrypt(box,secretKey:_key(secret));
  final v=jsonDecode(utf8.decode(bytes)) as RecordMap;
  if(v['type']!=kind||v['time'] is! int||v['time']<=last||
     v['time']>DateTime.now().millisecondsSinceEpoch+300000)throw const FormatException();
  bool valid(dynamic t,int n)=>t is String&&t.trim().isNotEmpty&&t.length<=n;
  if(kind=='note'){
    if(!valid(v['message'],400))throw const FormatException();
  }else{
    if(!valid(v['date'],10)||DateTime.tryParse(v['date'])==null||
        v['checks'] is! Map||v['checks'].length>30||v['weights'] is! Map||v['weights'].length>7)throw const FormatException();
    for(final e in (v['checks'] as Map).entries){
      if(!valid(e.key,160)||e.value is! bool)throw const FormatException();
    }
    for(final e in (v['weights'] as Map).entries){
      if(!valid(e.key,10)||DateTime.tryParse(e.key)==null||e.value is! num||e.value<=0||e.value>999)throw const FormatException();
    }
  }
  return v;
}

RecordMap report(Map data,String day,Map<String,String> names,bool weights,bool habits){
  final w=<String,num>{};
  if(weights){
    for(int i=0;i<7;i++){
      final d=dayOffset(day,i);
      if(data[d]?['weight']!=null)w[d]=data[d]['weight'];
    }
  }
  return {'date':day,'weights':w,'checks':{if(habits)for(final e in names.entries)e.value:data[day]?[e.key]==true}};
}

class ClubPage extends StatefulWidget{
  final RecordMap club;
  final Future<bool> Function(RecordMap) persist;
  final RecordMap Function(bool,bool) snapshot;
  const ClubPage(this.club,this.persist,this.snapshot,{super.key});
  @override
  State<ClubPage> createState()=>_ClubState();
}
class _ClubState extends State<ClubPage>{
  late RecordMap club={...widget.club};
  RecordMap get people=>RecordMap.from(club['people']??{});
  bool trainer=false,working=false,weight=false,habits=false;
  void error(String s){
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
  }
  Future<void> save(RecordMap next)async{
    if(!await widget.persist(next))throw StateError('save');
    if(mounted)setState(()=>club=next);
  }
  Future<void> run(Future<void> Function() body)async{
    if(working)return;
    setState(()=>working=true);
    try{await body();}catch(_){error('処理できませんでした。相手、コードの種類、取込済みの記録かどうかを確認してください。');}
    finally{if(mounted)setState(()=>working=false);}
  }
  Future<String?> input(String title,String help,{int limit=32000})async{
    String text='';
    return showDialog<String>(context:context,builder:(ctx)=>AlertDialog(scrollable:true,title:Text(title),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        Text(help),TextField(autofocus:true,maxLength:limit,maxLines:limit>24?4:1,
          enableSuggestions:false,autocorrect:false,onChanged:(s)=>text=s.trim()),
      ]),actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('戻る')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,text.isEmpty?null:text),child:const Text('確定')),
      ]));
  }
  Future<void> offer(String label,String token,{bool key=false})async{
    if(!mounted)return;
    await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(scrollable:true,title:Text(label),
      content:Text(key?'この会員専用の秘密コードです。本人だけに対面など安全な方法で渡してください。記録や返信と同じ経路で送らないでください。':
        '暗号化したコードをコピーして相手に渡してください。アプリから自動送信はしません。'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('閉じる')),
        FilledButton(onPressed:()async{
          await Clipboard.setData(ClipboardData(text:token));
          if(ctx.mounted)Navigator.pop(ctx);
          error('コピーしました。受け渡し後はクリップボードから削除してください。');
        },child:const Text('コードをコピー')),
      ]));
  }
  Future<void> remove(String? name)async{
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:Text(name==null?'連携を解除しますか？':'$name の情報を削除しますか？'),
      content:const Text('この端末の連携情報と受信内容を削除します。相手の端末に渡した情報は消えません。'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('戻る')),
        TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('削除'))]));
    if(ok!=true)return;
    if(name==null){
      await save({...club}..remove('secret')..remove('note'));
      weight=false;habits=false;
    }else{
      await save({...club,'people':people..remove(name)});
    }
  }
  Future<void> add()async{
    final name=await input('会員の追加','本名を避け、会員ごとに異なる呼び名を入力してください。',limit:24);
    if(name==null)return;
    if(people.containsKey(name)){error('この呼び名は登録済みです。');return;}
    final secret=await invite();
    await save({...club,'people':{...people,name:{'secret':secret}}});
    await offer('$name の連携用コード',secret,key:true);
  }
  Future<void> receive([String? name])async{
    final token=await input(name==null?'返信を取り込む':'$name の記録を取り込む','相手から届いた最新のコードを貼り付けます。前回の内容は置き換わります。');
    if(token==null)return;
    if(name==null){
      final note=await unseal(club['secret'],'note',token,club['note']?['time']??0);
      await save({...club,'note':note});
    }else{
      final person=people[name];
      final r=await unseal(person['secret'],'report',token,person['report']?['time']??0);
      await save({...club,'people':{...people,name:{...Map.from(person),'report':r}}});
    }
  }
  Future<void> respond(String name)async{
    final message=await input('$name へのひとこと','会員が取り込むと、ホームにトレーナーの助言として表示されます。',limit:200);
    if(message!=null)await offer('$name への返信',await seal(people[name]['secret'],'note',{'message':message}));
  }
  Widget person(String name){
    final member=people[name],r=member['report'];
    final checks=RecordMap.from(r?['checks']??{}),weights=RecordMap.from(r?['weights']??{});
    final dates=weights.keys.toList()..sort();
    final summary=[
      if(dates.isNotEmpty)'${weights[dates.last]} kg（${dates.last.substring(5)}）',
      if(checks.isNotEmpty)'習慣 ${checks.values.where((v)=>v==true).length}/${checks.length}',
    ];
    return Card(child:ExpansionTile(key:ValueKey(name),title:Text(name),
      subtitle:Text(r==null?'まだ共有されていません':'${r["date"]}　${summary.join(" ・ ")}'),
      children:[
        for(final d in dates)Text('$d　${weights[d]} kg'),
        for(final e in checks.entries)ListTile(dense:true,leading:Icon(e.value?Icons.check_circle_outline:Icons.circle_outlined),title:Text(e.key)),
        Wrap(children:[
          TextButton(onPressed:()=>run(()=>receive(name)),child:const Text('記録を取り込む')),
          TextButton(onPressed:()=>run(()=>respond(name)),child:const Text('ひとことを作る')),
          TextButton(onPressed:()=>run(()=>offer('$name の連携用コード',member['secret'],key:true)),child:const Text('連携用コード')),
          TextButton(onPressed:()=>run(()=>remove(name)),child:const Text('会員を削除')),
        ]),
      ]));
  }
  Widget instructions(bool linked){
    final steps=trainer?[
      ('会員を追加','「会員を追加」で仮の呼び名を登録。連携用コードを本人だけに対面で渡します。'),
      ('記録を確認','下の会員名を開き、「記録を取り込む」に会員から届いた記録コードを貼ります。'),
      ('返信を渡す','「ひとことを作る」で助言を入力し、返信コードをコピーして会員に渡します。'),
    ]:[
      ('初回の連携','担当トレーナーに「会員を追加」をお願いし、受け取った連携用コードを下のボタンから登録します。'),
      ('記録を渡す','直近7日分の体重や今日の習慣から共有したい項目を選びます。内容を確認し、記録コードをコピーして担当者に渡します。'),
      ('返信を読む','「トレーナーの返信を取り込む」に返信コードを貼ると、この画面で読めます。茶々のひとことが表示されるときはホームにも届きます。'),
    ];
    return Card(elevation:0,color:const Color(0xffedf6f0),margin:EdgeInsets.zero,child:Padding(
      padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(trainer?'会員の記録を見て、ひとことを返す':'担当トレーナーに記録を見せて、助言をもらう',
          style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:Color(0xff155b49))),
        const SizedBox(height:6),
        Text(trainer?'会員ごとに最後に取り込んだ内容が残ります。更新は手動です。':'担当者がいる方向けの任意機能です。ひとりで使う場合は設定不要です。'),
        ExpansionTile(key:ValueKey((trainer,linked)),tilePadding:EdgeInsets.zero,
          initiallyExpanded:trainer?people.isEmpty:!linked,
          title:const Text('使い方 ・ 3つの手順'),
          children:[for(final (i,step) in steps.indexed)
            Padding(padding:const EdgeInsets.only(bottom:10),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
              CircleAvatar(radius:12,child:Text('${i+1}',style:const TextStyle(fontSize:13))),
              const SizedBox(width:9),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(step.$1,style:const TextStyle(fontWeight:FontWeight.bold)),Text(step.$2),
              ])),
            ]))]),
      ])));
  }
  @override
  Widget build(BuildContext context){
    final preview=widget.snapshot(weight,habits);
    final linked=club['secret']!=null;
    return Scaffold(appBar:AppBar(title:const Text('ジム連携 ・ 試用版')),body:AbsorbPointer(absorbing:working,child:ListView(
      padding:const EdgeInsets.all(16),children:[
        SegmentedButton<bool>(showSelectedIcon:false,segments:const [
          ButtonSegment(value:false,label:Text('会員')),ButtonSegment(value:true,label:Text('トレーナー'))],
          selected:{trainer},onSelectionChanged:(s)=>setState(()=>trainer=s.first)),
        const SizedBox(height:12),
        const Text('試用中は架空の記録だけを使ってください。自動送信・自動同期はありません。',style:TextStyle(color:Color(0xff844823))),
        const SizedBox(height:10),
        instructions(linked),
        const SizedBox(height:8),
        const Text('連携データは端末内で暗号化します。ロックを設定した個人端末で使い、連携用コードは記録や返信と別の方法で渡してください。'),
        if(trainer)...[
          const SizedBox(height:14),
          FilledButton.icon(onPressed:()=>run(add),icon:const Icon(Icons.person_add_alt),label:const Text('会員を追加')),
          const Text('本人の同意を得た記録だけを取り込んでください。会員名をタップすると、記録の取り込みと返信ができます。'),
          for(final name in people.keys)person(name),
        ]else if(!linked)...[
          const SizedBox(height:16),
          FilledButton(onPressed:()=>run(()async{
            final key=await input('トレーナーと連携','信頼できるトレーナーから自分専用の連携用コードを受け取り、ここに貼り付けてください。');
            if(key==null)return;
            _key(key);
            await save({...club,'secret':key});
          }),child:const Text('連携用コードを登録')),
        ]else ...[
          const SizedBox(height:16),
          const Text('共有する項目を選択',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
          CheckboxListTile(value:weight,onChanged:(v)=>setState(()=>weight=v!),title:const Text('直近7日分の体重')),
          CheckboxListTile(value:habits,onChanged:(v)=>setState(()=>habits=v!),title:const Text('今日の習慣名とチェック状況')),
          Text('共有内容　${preview["date"]}'),
          for(final e in (preview['weights'] as Map).entries)Text('${e.key}　${e.value} kg'),
          for(final e in (preview['checks'] as Map).entries)Text('${e.value?"✓":"○"} ${e.key}'),
          FilledButton(onPressed:preview['weights'].isEmpty&&preview['checks'].isEmpty?null:()=>run(()async{
            await offer('選択内容の共有に同意',await seal(club['secret'],'report',preview));
            if(mounted)setState((){weight=false;habits=false;});
          }),child:const Text('同意して記録コードを作る')),
          OutlinedButton(onPressed:()=>run(()=>receive()),child:const Text('トレーナーの返信を取り込む')),
          if(club['note']!=null)ListTile(title:const Text('トレーナーのひとこと'),subtitle:Text(club['note']['message'])),
          TextButton(onPressed:()=>run(()=>remove(null)),child:const Text('連携を解除')),
        ],
      ])));
  }
}
