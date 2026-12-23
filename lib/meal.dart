import 'outfit.dart';
import 'coat.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

Offset muzzle(bool puppy,int frame)=>(puppy
    ?const [Offset(42,144),Offset(49,224),Offset(58,228),Offset(40,144)]
    :const [Offset(51,146),Offset(49,211),Offset(47,218),Offset(30,112)])[frame];

class Meal extends StatelessWidget {
  final String kind;
  final bool puppy,senior,sick,afraid;
  final Outfit outfit;
  final int tag;
  const Meal(this.kind,{this.outfit=const Outfit(),this.tag=0,this.puppy=false,this.senior=false,this.sick=false,this.afraid=false,super.key});
  @override
  Widget build(BuildContext context) => Center(
    child:AspectRatio(aspectRatio:1,
      child:TweenAnimationBuilder<double>(
        tween:Tween(begin:0.0,end:1.0),
        duration:const Duration(milliseconds:3500),
        builder:(_,t,child){
          final cycles=sick||afraid?1:senior?2:kind=='food'?3:kind=='jerky'?2:4;
          final phase=(t*cycles)%1;
          final frame=t>.91?3:phase<.17?0:phase<.32?1:phase<.65?
              ((phase*18).floor().isEven?2:1):phase<.8?0:3;
          return Stack(fit:StackFit.expand,children:[
            const Align(alignment:Alignment(0,.79),child:FractionallySizedBox(
              widthFactor:.8,heightFactor:.05,
              child:DecoratedBox(decoration:BoxDecoration(color:Color(0x302d180b),
                borderRadius:BorderRadius.all(Radius.circular(60)))))),
            if(kind=='food')CustomPaint(painter:_Food(kind,t,frame,puppy,cycles,back:true)),
            ClipRect(child:FractionallySizedBox(widthFactor:2,heightFactor:2,
              alignment:Alignment(frame.isEven?-1:1,frame<2?-1:1),
              child:child)),
            Gear(outfit,tag,16+frame,puppy,t*3.5),
            CustomPaint(painter:_Food(kind,t,frame,puppy,cycles)),
            Align(alignment:const Alignment(-.68,-.87),
              child:DecoratedBox(decoration:BoxDecoration(color:Colors.white,
                borderRadius:BorderRadius.circular(14)),
                child:Padding(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
                  child:Text(sick||afraid?'少しずつ…':t>.9?'満足♡':kind=='food'?'もぐもぐ':kind=='bone'?'かじかじ':'はむっ',
                    style:const TextStyle(fontSize:12,fontWeight:FontWeight.bold,color:Color(0xff66452c)))))),
          ]);
        },
        child:coat(puppy?'assets/puppy-meal.webp':'assets/meal.webp',band:outfit.band,senior:senior,sick:sick),
      )),
  );
}

class _Food extends CustomPainter {
  final String kind;
  final double t;
  final int frame;
  final bool puppy;
  final bool back;
  final int cycles;
  _Food(this.kind,this.t,this.frame,this.puppy,this.cycles,{this.back=false});
  @override
  void paint(Canvas c,Size size){
    c.scale(size.width/250,size.height/250);
    final p=Paint();
    final bite=muzzle(puppy,frame);
    final dish=puppy?const Offset(53,222):const Offset(48,211);
    if(kind=='food'){
      if(!back)c.clipRect(Rect.fromLTWH(0,dish.dy+6,250,40));
      c.translate(dish.dx-40,dish.dy-205);
      c.scale(1,.82);
      c.translate(0,45);
      c.drawOval(const Rect.fromLTWH(4,224,74,9),p..color=Colors.black26);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(6,205,69,23),const Radius.circular(8)),p..color=const Color(0xff168477));
      c.drawOval(const Rect.fromLTWH(5,197,71,18),p..color=const Color(0xffa7ede1));
      c.drawOval(const Rect.fromLTWH(9,200,63,12),p..color=const Color(0xff224633));
      for(int i=0;i<((.85-t)*30).ceil();i++){
        if(frame==1||frame==2){
          if((i%6-3).abs()<2)continue;
        }
        c.drawCircle(Offset(18+(i%6)*9.0,207-(i~/6)*3+math.sin(i)*2),4,
          p..color=i.isEven?const Color(0xffbc7333):const Color(0xff884423));
      }
      c.drawCircle(const Offset(40,220),3,p..color=Colors.white);
    }else if(t<.9){
      final held=t>=.17/cycles;
      final pos=held?bite:dish;
      c.translate(pos.dx,pos.dy);
      c.rotate(held?-.35+math.sin(45*t)*.06:0);
      final ratio=1-t*.68;
      c.scale(ratio);
      if(held)c.translate(-20,0);
      if(kind=='jerky'){
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-30,-6,58,12),const Radius.circular(4)),p..color=const Color(0xff863516));
        c.drawLine(const Offset(-25,-3),const Offset(23,-3),p..color=const Color(0xffe49660)..strokeWidth=2);
      }else{
        p.color=const Color(0xffffe2ac);
        c.drawRect(const Rect.fromLTWH(-22,-6,44,12),p);
        for(final x in [-23.0,23.0]){
          for(final y in [-5.0,5.0]){c.drawCircle(Offset(x,y),8,p);}
        }
      }
    }
  }
  @override
  bool shouldRepaint(_Food old)=>old.t!=t||old.kind!=kind||old.puppy!=puppy||old.frame!=frame||old.back!=back;
}
