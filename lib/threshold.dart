import 'dart:math' as math;
import 'package:flutter/material.dart';

class ThresholdScene extends StatelessWidget {
  final double t;
  final bool reduce;
  const ThresholdScene(this.t,this.reduce,{super.key});
  double ramp(double start,double duration){
    final x=((t-start)/duration).clamp(0.0,1.0);
    return x*x*(3-2*x);
  }
  @override
  Widget build(BuildContext context){
    final open=reduce?(t>=6?1.0:0.0):ramp(2.1,4.25);
    final reach=ramp(7.2,5.15);
    final fade=ramp(0,1.2)*(1-ramp(11.4,1.25));
    // Preserve the doorway within the frame on tablets and narrow phones.
    return Opacity(opacity:fade,child:FittedBox(fit:BoxFit.contain,
      child:SizedBox(width:340,height:604,child:Stack(clipBehavior:Clip.hardEdge,children:[
        Positioned.fill(child:Image.asset('assets/hall.webp',fit:BoxFit.fill)),
        Positioned.fill(child:CustomPaint(painter:_Door(open))),
        if(!reduce&&t>=7.2)Builder(builder:(_){
          final z=1/(1-.89*reach);
          final w=48*z;
          final palm=Offset.lerp(const Offset(254,238),const Offset(158,309),reach)!;
          final wrist=palm+Offset(w*.025,w*.69);
          return Stack(clipBehavior:Clip.none,children:[
            Positioned.fill(child:CustomPaint(painter:_Sleeve(wrist,w))),
            Positioned(left:palm.dx-w/2,top:palm.dy-w*.77,width:w,height:w*1.5,
              child:Opacity(opacity:ramp(7.2,.85),child:Transform.rotate(
                angle:-.22*(1-reach)+.04*math.sin(3*t),
                child:Image.asset('assets/hand.webp',fit:BoxFit.fill,
                  color:Color.fromRGBO(0,0,0,.64-.48*reach),colorBlendMode:BlendMode.srcATop)))),
          ]);
        }),
      ]))));
  }
}

class _Door extends CustomPainter{
  final double open;
  _Door(this.open);
  @override
  void paint(Canvas c,Size size){
    // Hinged at left jamb. Project the far edge and knob at different depths.
    final angle=open*1.52;
    Offset point(double x,double y){
      final depth=1+x*math.sin(angle)/215;
      return Offset(195+x*math.cos(angle)/depth,255+(y-255)/depth);
    }
    Path panel(double x,double y,double w,double h)=>Path()
      ..addPolygon([point(x,y),point(x+w,y),point(x+w,y+h),point(x,y+h)],true);
    final p=Paint();
    c.drawPath(panel(0,124,76,261),p..shader=const LinearGradient(colors:[Color(0xff060908),Color(0xff1a1d16),Color(0xff090c0b)]).createShader(const Rect.fromLTWH(195,124,76,260)));
    p.shader=null;
    p.style=PaintingStyle.stroke;
    c.drawPath(panel(6,135,62,235),p..color=Colors.black54);
    c.drawPath(panel(9,138,56,112),p..color=Colors.white10..strokeWidth=.6);
    c.drawPath(panel(9,257,56,109),p);
    c.drawLine(point(76,124),point(76,385),p..color=const Color(0xff705439));
    c.drawCircle(point(67,266),3.2-open,p..style=PaintingStyle.fill..color=const Color(0xff615340));
    c.drawCircle(point(68,265),1,p..color=Colors.white38);
  }
  @override
  bool shouldRepaint(_Door old)=>open!=old.open;
}

class _Sleeve extends CustomPainter{
  final Offset wrist;
  final double w;
  _Sleeve(this.wrist,this.w);
  @override
  void paint(Canvas c,Size size){
    final path=Path()..moveTo(250,211)
      ..quadraticBezierTo(274,250,wrist.dx+w*.11,wrist.dy)
      ..lineTo(wrist.dx-w*.11,wrist.dy)..quadraticBezierTo(218,260,242,213)..close();
    c.drawPath(path,Paint()..color=const Color(0xff080908));
  }
  @override
  bool shouldRepaint(_Sleeve old)=>old.wrist!=wrist;
}
