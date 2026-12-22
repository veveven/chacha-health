import 'dart:math' as math;
import 'package:flutter/material.dart';

class Meal extends StatelessWidget {
  final String kind;
  final bool puppy;
  const Meal(this.kind,{this.puppy=false,super.key});
  @override
  Widget build(BuildContext context) => Center(
    child:AspectRatio(aspectRatio:1,
      child:TweenAnimationBuilder<double>(
        tween:Tween(begin:0.0,end:1.0),
        duration:const Duration(milliseconds:3500),
        builder:(_,t,child){
          final cycles=kind=='food'?3:kind=='jerky'?2:4;
          final phase=(t*cycles)%1;
          final frame=t>.91?3:phase<.17?0:phase<.32?1:phase<.65?
              ((phase*18).floor().isEven?2:1):phase<.8?0:3;
          return Stack(fit:StackFit.expand,children:[
            const Align(alignment:Alignment(0,.79),child:FractionallySizedBox(
              widthFactor:.8,heightFactor:.05,
              child:DecoratedBox(decoration:BoxDecoration(color:Color(0x302d180b),
                borderRadius:BorderRadius.all(Radius.circular(60)))))),
            ClipRect(child:FractionallySizedBox(widthFactor:2,heightFactor:2,
              alignment:Alignment(frame.isEven?-1:1,frame<2?-1:1),
              child:child)),
            CustomPaint(painter:_Food(kind,t,frame)),
            Align(alignment:const Alignment(-.68,-.87),
              child:DecoratedBox(decoration:BoxDecoration(color:Colors.white,
                borderRadius:BorderRadius.circular(14)),
                child:Padding(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
                  child:Text(t>.9?'満足♡':kind=='food'?'もぐもぐ':kind=='bone'?'かじかじ':'はむっ',
                    style:const TextStyle(fontSize:12,fontWeight:FontWeight.bold,color:Color(0xff66452c)))))),
          ]);
        },
        child:Image.asset(puppy?'assets/puppy-meal.webp':'assets/meal.webp',fit:BoxFit.fill),
      )),
  );
}

class _Food extends CustomPainter {
  final String kind;
  final double t;
  final int frame;
  _Food(this.kind,this.t,this.frame);
  @override
  void paint(Canvas c,Size size){
    c.scale(size.width/250,size.height/250);
    final p=Paint();
    if(kind=='food'){
      c.drawOval(const Rect.fromLTWH(4,224,74,9),p..color=Colors.black26);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(6,205,69,23),const Radius.circular(8)),p..color=const Color(0xff168477));
      c.drawOval(const Rect.fromLTWH(5,197,71,18),p..color=const Color(0xffa7ede1));
      c.drawOval(const Rect.fromLTWH(9,200,63,12),p..color=const Color(0xff224633));
      for(int i=0;i<((.85-t)*30).ceil();i++){
        c.drawCircle(Offset(18+(i%6)*9.0,207-(i~/6)*3+math.sin(i)*2),4,
          p..color=i.isEven?const Color(0xffbc7333):const Color(0xff884423));
      }
      c.drawCircle(const Offset(40,220),3,p..color=Colors.white);
    }else if(t<.9){
      final bite=frame==3?const Offset(25,110):frame==0?const Offset(48,146):const Offset(46,217);
      final pos=Offset.lerp(const Offset(42,218),bite, t<.25?0:1)!;
      c.translate(pos.dx,pos.dy);
      c.rotate(-.29+math.sin(45*t)*.08);
      c.scale(1-t*.68);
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
  bool shouldRepaint(_Food old)=>old.t!=t||old.kind!=kind;
}
