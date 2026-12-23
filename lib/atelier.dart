import 'package:flutter/material.dart';
import 'outfit.dart';
import 'walk.dart';
import 'lake.dart';
import 'places.dart';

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
  late int tier=equipped.band;
  @override
  Widget build(BuildContext context){
    final shown=equipped.preview(part,tier);
    final owned=owns(widget.profile,part,tier);
    final wearing=equipped.at(part)==tier;
    final action=wearing?'使用中':owned?'これを使う':tier==1?
      (widget.lab?'検証用に受け取る':'テスト広告を1回見て入手'):
      widget.price==null?'プレミアムの詳細':'プレミアムの詳細 ・ ${widget.price}';
    return SafeArea(top:false,child:SingleChildScrollView(
      padding:const EdgeInsets.fromLTRB(16,4,16,14),child:Column(mainAxisSize:MainAxisSize.min,children:[
        Row(children:[
          const Expanded(child:Text('茶々の試着室',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:green))),
          TextButton(onPressed:()=>setState(()=>pup=!pup),child:Text(pup?'成犬で見る':'子犬で見る')),
          IconButton(tooltip:'閉じる',onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close)),
        ]),
        IgnorePointer(child:ClipRRect(borderRadius:BorderRadius.circular(20),child:
          part==3?Lake(style:widget.tag,done:0,outfit:shown,sleeping:true,puppy:pup):
          AspectRatio(aspectRatio:400/237,child:FittedBox(fit:BoxFit.cover,child:SizedBox(width:400,height:264,
            child:WalkFrame(0,1.84,widget.tag,const PlaceView(0),puppy:pup,outfit:shown)))))),
        const SizedBox(height:8),
        Wrap(alignment:WrapAlignment.center,spacing:5,children:[
          for(int i=0;i<pieces.length;i++)ChoiceChip(showCheckmark:false,label:Text(pieces[i]),
            selected:i==part,onSelected:(_)=>setState((){part=i;tier=equipped.at(i);})),
        ]),
        const SizedBox(height:8),
        for(int i=0;i<3;i++)Card(margin:const EdgeInsets.symmetric(vertical:3),
          elevation:0,color:i==tier?const Color(0xffe6f2e9):Colors.white,
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14),
            side:BorderSide(color:i==tier?green:const Color(0xffe7e4dc))),
          child:ListTile(dense:true,contentPadding:const EdgeInsets.symmetric(horizontal:12),
            leading:part==3&&i!=0?Image.asset('assets/nest$i.webp',width:44):
              CircleAvatar(radius:17,backgroundColor:tone[i],child:Icon(
                i==0&&part>=2?Icons.remove:[Icons.pets,Icons.gesture,Icons.hiking,Icons.bed][part],
                color:Colors.white,size:18)),
            title:Text(looks[part][i],style:const TextStyle(fontWeight:FontWeight.bold)),
            subtitle:Text(equipped.at(part)==i?'使用中':owns(widget.profile,part,i)?'入手済み':i==1?'広告1回でずっと使える':'茶々プレミアム ・ 買い切り'),
            trailing:Icon(i==tier?Icons.check_circle:Icons.circle_outlined,color:i==tier?green:Colors.black26),
            onTap:()=>setState(()=>tier=i))),
        const SizedBox(height:6),
        Text(part==3?'寝ているときに使用します。':part==0?'食事中も着けられます。眠るときは外します。':'散歩のときに使います。',style:const TextStyle(fontSize:12)),
        const SizedBox(height:8),
        SizedBox(width:double.infinity,child:FilledButton(onPressed:wearing?null:()=>Navigator.pop(context,(part,tier)),child:Text(action))),
      ])));
  }
}
