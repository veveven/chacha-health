import 'benefits.dart';
import 'package:flutter/material.dart';
import 'outfit.dart';
import 'lake.dart';

class FittingRoom extends StatefulWidget{
  final Map profile;
  final int tag;
  final bool pup,lab;
  final String? price;
  const FittingRoom(this.profile,this.tag,this.pup,this.lab,this.price,{super.key});
  @override
  State<FittingRoom> createState()=>_FittingRoom();
}

class _FittingRoom extends State<FittingRoom>{
  late final Outfit equipped=Outfit.read(widget.profile);
  late bool pup=widget.pup;
  int part=0;
  late int tier=equipped.bedding;
  @override
  Widget build(BuildContext context){
    final shown=equipped.preview(part,tier);
    final owned=owns(widget.profile,part,tier);
    final wearing=equipped.at(part)==tier;
    final action=wearing?'使用中':owned?'これを使う':tier==1?
      (monthly(widget.profile)?'広告なしで受け取る':widget.lab?'検証用に受け取る':'テスト広告を1回見て入手'):
      widget.price==null?'プレミアムの詳細':'プレミアムの詳細 ・ ${widget.price}';
    return SafeArea(top:false,child:SingleChildScrollView(
      padding:const EdgeInsets.fromLTRB(16,4,16,14),child:Column(mainAxisSize:MainAxisSize.min,children:[
        Row(children:[
          const Expanded(child:Text('茶々のベッド',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:green))),
          TextButton(onPressed:()=>setState(()=>pup=!pup),child:Text(pup?'成犬で見る':'子犬で見る')),
          IconButton(tooltip:'閉じる',onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close)),
        ]),
        IgnorePointer(child:ClipRRect(borderRadius:BorderRadius.circular(20),child:
          Lake(style:widget.tag,done:0,outfit:shown,sleeping:true,puppy:pup))),
        const SizedBox(height:8),
        for(int i=0;i<3;i++)Card(margin:const EdgeInsets.symmetric(vertical:3),
          elevation:0,color:i==tier?const Color(0xffe6f2e9):Colors.white,
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14),
            side:BorderSide(color:i==tier?green:const Color(0xffe7e4dc))),
          child:ListTile(dense:true,contentPadding:const EdgeInsets.symmetric(horizontal:12),
            leading:i!=0?Image.asset('assets/nest$i.webp',width:44):
              const Icon(Icons.bed_outlined),
            title:Text(looks[part][i],style:const TextStyle(fontWeight:FontWeight.bold)),
            subtitle:Text(equipped.at(part)==i?'使用中':owns(widget.profile,part,i)?'入手済み':i==1?monthly(widget.profile)?'広告なし':'広告1回でずっと使える':'茶々プレミアム ・ 買い切り'),
            trailing:Icon(i==tier?Icons.check_circle:Icons.circle_outlined,color:i==tier?green:Colors.black26),
            onTap:()=>setState(()=>tier=i))),
        const SizedBox(height:6),
        const Text('寝ているときに使用します。',style:TextStyle(fontSize:12)),
        const SizedBox(height:8),
        SizedBox(width:double.infinity,child:FilledButton(onPressed:wearing?null:()=>Navigator.pop(context,(part,tier)),child:Text(action))),
      ])));
  }
}
