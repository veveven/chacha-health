import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef Journal=Map<String,Map<String,dynamic>>;
const _files=MethodChannel('chacha/files');
final _cipher=AesGcm.with256bits();
const maxBytes=16*1024*1024;
bool validDay(String s)=>RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)&&
  DateTime.tryParse(s)?.toIso8601String().substring(0,10)==s;
String csvOf(Journal data){
  final days=data.keys.where(validDay).toList()..sort();
  return '\ufeff日付,体重(kg)\r\n'+[for(final d in days)if(data[d]!['weight'] is num)'$d,${data[d]!["weight"]}\r\n'].join();
}

Journal portable(Journal data){
  final p=Map<String,dynamic>.from(data['profile']??{});
  for(final key in ['club','clubBox','monthly','paidSlots','stepAuto','stepStart','stepData','nightVisual','nightAudio','tipAuto','galleryDemo']){
    p.remove(key);
  }
  if(p['life']!=null)p['life']={...Map<String,dynamic>.from(p['life']),'reflection':false};
  return {'profile':p,for(final d in data.keys.where(validDay))d:data[d]!};
}
Future<(String,String)> archive(Journal data)async{
  final bytes=utf8.encode(jsonEncode({'format':'chacha-1','journal':portable(data)}));
  final key=await _cipher.newSecretKey();
  final box=await _cipher.encrypt(bytes,secretKey:key);
  final file='CHA1.${base64Encode(box.concatenation())}';
  if(file.length>maxBytes)throw const FormatException();
  return (file,base64UrlEncode(await key.extractBytes()));
}
Future<Journal> unarchive(String file,String code)async{
  if(file.length>maxBytes||!file.startsWith('CHA1.')||code.length!=44)throw const FormatException();
  final key=base64Url.decode(code);
  if(key.length!=32)throw const FormatException();
  final box=SecretBox.fromConcatenation(base64Decode(file.substring(5)),nonceLength:12,macLength:16);
  final obj=jsonDecode(utf8.decode(await _cipher.decrypt(box,secretKey:SecretKey(key))));
  if(obj['format']!='chacha-1'||obj['journal'] is! Map)throw const FormatException();
  final rows=Journal.from(obj['journal']);
  if(rows['profile']==null)throw const FormatException();
  for(final e in rows.entries){
    if(e.key=='profile')continue;
    if(!validDay(e.key))throw const FormatException();
    final w=e.value['weight'];
    if(w!=null&&(w is! num||w<=0||w>999))throw const FormatException();
  }
  final p=rows['profile']!;
  for(final k in ['care','life','items','draws','menuPrefs']){
    if(p[k]!=null&&p[k] is! Map)throw const FormatException();
  }
  if(p['items']!=null)Map<String,String>.from(p['items']);
  if(p['life']!=null){
    for(final k in ['start','last']){
      if(!validDay(p['life'][k]))throw const FormatException();
    }
  }
  return portable(rows);
}

class RecordsPage extends StatefulWidget{
  final Journal data;
  final Future<void> Function(Journal) replace;
  const RecordsPage(this.data,this.replace,{super.key});
  @override
  State<RecordsPage> createState()=>_RecordsPageState();
}
class _RecordsPageState extends State<RecordsPage>{
  bool busy=false;
  String status='';
  Future<bool> confirm(String title,String body,String action)async=>
    await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(scrollable:true,title:Text(title),content:Text(body),actions:[
      TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('キャンセル')),
      FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(action)),
    ]))==true;
  Future<void> run(String op)async{
    if(busy)return;
    setState((){busy=true;status='';});
    try{
      if(op=='erase'){
        if(await confirm('端末内の全記録を削除しますか？','体重・習慣・茶々の思い出・プロフィール・連携設定をすべて消去します。取り消せません。保存済みファイル、ヘルスコネクトの原本、Google Playの契約は残ります。','すべて削除')&&mounted)await widget.replace({});
        return;
      }
      if(op=='restore'){
        final file=await _files.invokeMethod<String>('open');
        if(file==null||!mounted)return;
        String input='';
        final code=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(scrollable:true,title:const Text('復元コードを入力'),
          content:TextField(autocorrect:false,enableSuggestions:false,obscureText:true,onChanged:(v)=>input=v.trim()),
          actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('戻る')),FilledButton(onPressed:()=>Navigator.pop(ctx,input),child:const Text('内容を確認'))]));
        if(code==null||!mounted)return;
        final rows=await unarchive(file,code);
        final days=rows.keys.where(validDay).toList()..sort();
        if(!mounted)return;
        final range=days.isEmpty?'日別記録なし':'${days.first} 〜 ${days.last}（${days.length}日分）';
        if(await confirm('この内容に置き換えますか？','$range\n現在の記録・連携設定を上書きします。合算されません。ご自身のバックアップだけを復元してください。','置き換える')&&mounted)await widget.replace(rows);
        return;
      }
      final day=DateTime.now().toIso8601String().substring(0,10);
      final csv=op=='csv';
      if(csv&&!await confirm('CSVは暗号化されません','日付と体重が読み取れるファイルです。保存先と共有範囲を確認してください。','保存先を選ぶ'))return;
      if(!mounted)return;
      final (body,key)=csv?(csvOf(widget.data),''):await archive(widget.data);
      if(!mounted)return;
      if(!csv){
        final noted=await showDialog<bool>(context:context,barrierDismissible:false,builder:(ctx)=>AlertDialog(scrollable:true,title:const Text('復元コードを保管'),
          content:Column(mainAxisSize:MainAxisSize.min,children:[
            const Text('コードは毎回変わります。再発行はできません。長押しで選択し、ファイルと別の安全な場所に保存してください。'),
            SelectableText(key,style:const TextStyle(fontFamily:'monospace')),
          ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('中止')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('保管したので保存先を選ぶ'))]));
        if(noted!=true||!mounted)return;
      }
      final saved=await _files.invokeMethod<bool>('save',{'name':csv?'weight-$day.csv':'chacha-$day.cha','body':body});
      if(saved==true)status='ファイルを保存しました。';
    }catch(_){status='処理できませんでした。ファイル、復元コード、空き容量を確認してください。';}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context)=>PopScope(canPop:!busy,child:Scaffold(appBar:AppBar(title:const Text('記録の管理')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('機種変更の前に',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const Text('体重・手入力の歩数・睡眠・習慣・献立設定・茶々の記録を暗号化して保存できます。端末を変更する場合はファイルと復元コードを別々に保管してください。'),
    const SizedBox(height:10),
    const Text('自動取得の歩数、ジム連携データ、購入状態は移行されません。復元後に再連携・購入状況の確認をしてください。'),
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    for(final (op,label,icon) in [('backup','バックアップを保存',Icons.lock_outline),('restore','ファイルから復元',Icons.restore),('csv','体重をCSVに書き出す',Icons.table_chart_outlined),('erase','端末内の全記録を削除',Icons.delete_outline)])
      ListTile(leading:Icon(icon),title:Text(label),onTap:busy?null:()=>run(op)),
  ]))));
}
