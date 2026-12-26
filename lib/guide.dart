import 'privacy.dart';
import 'package:flutter/material.dart';
import 'wellness.dart';

bool unsafeGoal(num? height,int? age,num? goal)=>height!=null&&age!=null&&goal!=null&&
  goal<(age<50?18.5:age<65?20.0:21.5)*height*height/10000;
const simpleMode='かんたん記録';
const coachMode='おまかせダイエット';
String usage(Map p)=>p['coachMode']??(p['autoFood']==true||p['autoMove']==true?coachMode:simpleMode);

typedef Measurements=({num? weight,num? goal,String source});

class StartGuide extends StatefulWidget{
  final Map profile;
  final Measurements Function() read;
  final Future<void> Function(String field) edit;
  final String? choice;
  const StartGuide(this.profile,this.read,this.edit,{this.choice,super.key});
  @override
  State<StartGuide> createState()=>_StartGuideState();
}

class _StartGuideState extends State<StartGuide>{
  late final Map p=widget.profile;
  late String mode=widget.choice??usage(p);
  late final values=<String,String>{
    for(final k in ['height','years'])k:p[k]?.toString()??'',
  };
  late String sex=p['sex']??'未設定',activity=p['activity']??'座り仕事が中心',experience=p['experience']??'これから';
  late bool lowImpact=p['lowImpact']==true;
  late bool restricted=p['restricted']==true;
  late String nickname=p['nickname']??'';
  bool confirmed=false;
  String? error;

  Widget number(String key,String label,String unit)=>Padding(
    padding:const EdgeInsets.only(bottom:12),child:TextFormField(key:ValueKey(key),
      initialValue:values[key],keyboardType:TextInputType.numberWithOptions(decimal:key!='years'),
      textInputAction:key=="years"?TextInputAction.done:TextInputAction.next,onChanged:(s)=>values[key]=s.trim(),
      decoration:InputDecoration(border:const OutlineInputBorder(),labelText:label,suffixText:unit,isDense:true)));
  Widget chips(String label,String current,List<String> choices,ValueChanged<String> change)=>Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:const TextStyle(fontWeight:FontWeight.bold)),
      Wrap(spacing:6,children:[for(final v in choices)ChoiceChip(label:Text(v),selected:current==v,
        showCheckmark:false,onSelected:(_)=>setState(()=>change(v)))]),
      const SizedBox(height:12),
    ]);
  void submit(){
    final guided=mode==coachMode;
    final result=<String,dynamic>{'coachMode':mode,'autoFood':false,'autoMove':false};
    void fail(String msg)=>setState(()=>error=msg);
    final current=widget.read();
    if(guided&&(current.weight==null||current.goal==null)){
      fail('体重と目標体重を登録してください。');
      return;
    }
    for(final key in ['height','years']){
      final raw=values[key]!;
      if(raw.isEmpty&&!guided){result[key]=null;continue;}
      final n=parseEntry(key,raw);
      if(n==null||!n.isFinite||n<=0||n>999||(key=='height'&&(n<50||n>270))||
        (key=='years'&&(n is! int||n<18||n>120))){
        fail('身長は50〜270cm、年齢は18〜120歳の整数で入力してください。');
        return;
      }
      result[key]=n;
    }
    result['nickname']=nickname;
    result['sex']=sex;
    if(unsafeGoal(result['height'],result['years'],current.goal)){
      fail('身長・年齢に対して目標体重が低すぎます。無理のない目標を設定してください。');
      return;
    }
    if(guided){
      if(!confirmed&&!restricted){
        fail('安全のため、健康状態と注意事項を確認してください。');
        return;
      }
      final existing=p['coachMode']==coachMode&&p['restricted']!=true;
      result.addAll({'activity':activity,'experience':experience,'lowImpact':lowImpact,
        'restricted':restricted,'autoFood':!restricted&&(!existing||p['autoFood']!=false),'autoMove':!restricted&&(!existing||p['autoMove']!=false),
        'level':existing&&experience==p['experience']&&p['level']!=null?p['level']:experience=='これから'||lowImpact||result['years']>=65?'軽め':'標準',
        'rope':existing&&p['rope']==true,'moreRice':existing&&activity==p['activity']?p['moreRice']==true:activity=='よく動く'});
    }
    Navigator.pop(context,result);
  }
  @override
  Widget build(BuildContext context){
    final guided=mode==coachMode;
    final current=widget.read();
    Widget measure(String key,String label,num? value)=>ListTile(
      key:ValueKey(key),contentPadding:EdgeInsets.zero,title:Text(label),
      trailing:Text(value==null?'＋ 登録':'$value kg',style:const TextStyle(color:pine,fontWeight:FontWeight.bold)),
      onTap:()async{
        await widget.edit(key);
        if(mounted)setState(()=>error=null);
      });
    return Scaffold(appBar:AppBar(title:Text(p['coachMode']==null?'茶々との始め方':'記録スタイルとプロフィール')),body:SafeArea(child:SingleChildScrollView(
      keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,
      padding:const EdgeInsets.fromLTRB(20,8,20,28),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        const Text('ひとりじゃ続かない。\n茶々となら、続けられる。',style:TextStyle(fontSize:23,height:1.35,fontWeight:FontWeight.w800,color:pine)),
        const SizedBox(height:10),
        const Text('あとから設定で切り替えられます。これまでの記録や自分で登録した習慣は残ります。'),
        for(final name in [simpleMode,coachMode])Card(elevation:0,margin:const EdgeInsets.only(top:10),
          color:mode==name?const Color(0xffddf0e5):Colors.white,
          child:ListTile(leading:Icon(name==simpleMode?Icons.edit_note:Icons.favorite_outline,color:pine),
            title:Text(name,style:const TextStyle(fontWeight:FontWeight.bold)),
            subtitle:Text(name==simpleMode?'体重と習慣を自分のペースで記録':'朝昼晩の献立と運動を習慣に自動で追加'),
            trailing:Icon(mode==name?Icons.check_circle:Icons.circle_outlined,color:pine),
            onTap:()=>setState((){mode=name;error=null;}))),
        const SizedBox(height:18),
        Text(guided?'あなたのプロフィール':'空欄のままでも始められます',style:const TextStyle(fontWeight:FontWeight.bold)),
        const SizedBox(height:14),
        TextFormField(initialValue:nickname,maxLength:16,decoration:const InputDecoration(labelText:'茶々からの呼び名（任意）',border:OutlineInputBorder()),onChanged:(v)=>nickname=v.trim()),
        measure('weight',current.source,current.weight),
        measure('goal','目標体重',current.goal),
        const Text('ホームと同じ記録です。タップして保存するとすぐに反映されます。',style:TextStyle(fontSize:12)),
        const SizedBox(height:14),
        number('height','身長','cm'),number('years','年齢','歳'),
        chips('性別（任意）',sex,['未設定','男性','女性'],(v)=>sex=v),
        if(guided)...[
          chips('普段の活動量',activity,['座り仕事が中心','立ち仕事が多い','よく動く'],(v)=>activity=v),
          chips('運動経験',experience,['これから','時々運動する','習慣がある'],(v)=>experience=v),
          SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('関節への負担を抑えたい'),
            subtitle:const Text('ジャンプを避け、椅子を使う軽い運動にします。'),value:lowImpact,onChanged:(v)=>setState(()=>lowImpact=v)),
          SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('食事や運動に制限・不安がある'),
            subtitle:const Text('治療中、痛み、妊娠・授乳中、摂食障害など。自動提案を休止し、専門家の指示を優先します。'),
            value:restricted,onChanged:(v)=>setState((){restricted=v;confirmed=false;})),
          if(!restricted)CheckboxListTile(controlAffinity:ListTileControlAffinity.leading,contentPadding:EdgeInsets.zero,value:confirmed,
            title:const Text('健康な成人向けの例であることを確認しました'),
            subtitle:const Text('減量の献立は18〜64歳向け。アレルギーには対応しません。体調不良時は休み、痛みやめまいが出たら運動を中止してください。'),
            onChanged:(v)=>setState(()=>confirmed=v!)),
          const Text('食事と運動は個別にオフにできます。年齢と体格によって減量向けの献立を休止する場合があります。'),
        ],
        const Text(medicalNote,style:TextStyle(fontSize:12)),
        if(error!=null)Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Text(error!,style:const TextStyle(color:Colors.red))),
        const SizedBox(height:12),
        FilledButton(onPressed:submit,child:Text(guided&&!restricted?'今日のプランを作る':'記録を始める')),
      ]))));
  }
}

class GuideEntry extends StatelessWidget{
  final void Function(String?)? open;
  final String? mode;
  const GuideEntry(this.open,{this.mode,super.key});
  @override
  Widget build(BuildContext context){
    if(mode!=null)return ListTile(leading:const Icon(Icons.tune,color:pine),title:Text(mode!),
      subtitle:const Text('記録スタイルとプロフィールを変更'),trailing:const Icon(Icons.chevron_right),
      onTap:open==null?null:()=>open!(null));
    return Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('茶々とどう始める？',style:TextStyle(fontSize:17,color:pine,fontWeight:FontWeight.bold)),
      const Text('いつでも変更できます',style:TextStyle(fontSize:12)),
      const SizedBox(height:8),
      Row(children:[
        for(final name in [simpleMode,coachMode])Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),
          child:FilledButton.tonal(style:FilledButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:5)),
            onPressed:open==null?null:()=>open!(name),child:Text(name,textAlign:TextAlign.center)))),
      ]),
    ]));
  }
}
