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
    final push=reduce?0.0:ramp(5.7,6.6);
    final angle=math.acos(.54)*open;
    final span=66*math.cos(angle);
    final hall=Image.asset('assets/hall.webp',fit:BoxFit.fill);
    return Opacity(opacity:fade,child:FittedBox(fit:BoxFit.contain,
      child:SizedBox(width:340,height:604,child:ClipRect(child:Transform(
        alignment:const Alignment(.46,-.29),
        transform:Matrix4.diagonal3Values(1+1.65*push,1+1.65*push,1),
        child:Stack(fit:StackFit.expand,children:[
          hall,
          // The original photo includes the partly open door, handle and jamb.
          // Project that exact surface about its left hinge in photo coordinates.
          if(open<1)ClipPath(clipper:_Panel(span),child:Transform(
            transform:doorProjection(span),child:hall)),
          if(!reduce&&t>=7.2)Opacity(opacity:ramp(7.2,.45),child:_Reach(reach)),
        ]),
      )))));
  }
}

Matrix4 doorProjection(double span){
  // Map the photographed panel's four corners onto the moving quadrilateral.
  final top=span/36;
  final bottom=(span+2)/39;
  final depth=top/bottom-1;
  final shear=(4*(1+depth)-4*top)/250;
  final m=Matrix4.identity();
  m.setEntry(0,0,top);
  m.setEntry(0,1,shear+198*depth/250);
  m.setEntry(0,3,198*(1-top)-130*m.entry(0,1));
  m.setEntry(1,1,1+380*depth/250);
  m.setEntry(1,3,130*(1-m.entry(1,1)));
  m.setEntry(3,1,depth/250);
  m.setEntry(3,3,1-depth*130/250);
  return m;
}

class _Panel extends CustomClipper<Path>{
  final double span;
  _Panel(this.span);
  @override
  Path getClip(Size size)=>Path()..moveTo(198,130)..lineTo(198+span,130)
    ..lineTo(204+span,380)..lineTo(202,380)..close();
  @override
  bool shouldReclip(_Panel old)=>span!=old.span;
}

class _Reach extends StatelessWidget{
  final double u;
  const _Reach(this.u);
  @override
  Widget build(BuildContext context){
    // A bent elbow rises first. The palm pivots about the cuff, never its centre.
    final lift=Curves.easeInOut.transform((u*2.25).clamp(0.0,1.0));
    final extend=math.pow(u,2.6).toDouble();
    final elbow=Offset(248-7*lift+74*extend,232+17*lift+118*extend);
    final cuff=Offset(248-17*lift+18*extend,265-29*lift+65*extend);
    final w=14+10*lift+108*extend;
    final a=-2.95+2.35*lift+.28*extend;
    return Stack(clipBehavior:Clip.none,children:[
      Positioned.fill(child:CustomPaint(painter:_Arm(elbow,cuff,w))),
      Positioned(left:cuff.dx-w*.474,top:cuff.dy-w*1.47,width:w,height:w*1.5,
        child:Transform.rotate(alignment:const Alignment(-.052,.96),angle:a,
          child:ShaderMask(blendMode:BlendMode.dstIn,shaderCallback:(bounds)=>
            const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
              colors:[Colors.white,Colors.white,Colors.transparent],stops:[0,.87,.988]).createShader(bounds),
            child:Image.asset('assets/hand.webp',fit:BoxFit.fill,
            color:Color.fromRGBO(0,0,0,.77-.46*u),colorBlendMode:BlendMode.srcATop)))),
    ]);
  }
}

class _Arm extends CustomPainter{
  final Offset elbow,cuff;
  final double w;
  _Arm(this.elbow,this.cuff,this.w);
  @override
  void paint(Canvas c,Size size){
    const shoulder=Offset(248,197);
    final p=Paint()..strokeCap=StrokeCap.round;
    // Occlude the hanging arm in the still as the sleeve comes forward.
    c.drawPath(Path()..moveTo(240,197)..quadraticBezierTo(238,255,241,292)
      ..lineTo(261,305)..lineTo(261,191)..close(),p..color=const Color(0xff070809)
      ..maskFilter=const MaskFilter.blur(BlurStyle.normal,1.3));
    p.maskFilter=null;
    final r=3+w*.123;
    final upper=elbow-shoulder;
    final side=Offset(-upper.dy,upper.dx)/math.max(1.0,upper.distance);
    c.drawPath(Path()..addPolygon([shoulder+side*6,shoulder-side*6,
      elbow-side*r,elbow+side*r],true),p..color=const Color(0xff090a0b));
    c.drawCircle(elbow,r,p);
    final axis=cuff-elbow;
    final normal=Offset(-axis.dy,axis.dx)/math.max(axis.distance,1);
    final edge=cuff+axis*(r*.61/math.max(axis.distance,1));
    final path=Path();
    for(final sign in [1.0,-1.0]){
      for(int i=0;i<=32;i++){
        final fraction=sign>0?i/32:1-i/32;
        final pos=Offset.lerp(elbow,edge,fraction)!+normal*(sign*r*(1+.069*math.sin(fraction*26+sign)+.042*math.sin(fraction*57)));
        if(i==0&&sign>0){path.moveTo(pos.dx,pos.dy);}else{path.lineTo(pos.dx,pos.dy);}
      }
    }
    path.close();
    p.shader=const LinearGradient(begin:Alignment.bottomLeft,end:Alignment.topRight,colors:[Color(0xff080908),Color(0xff1c1c1a),Color(0xff101210),Color(0xff191b18),Color(0xff050605)])
      .createShader(path.getBounds().inflate(2));
    c.drawPath(path,p);
    p.shader=null;
    for(int i=0;i<7;i++){
      final center=Offset.lerp(edge,elbow,.12+i*.122)!;
      final from=center-normal*r*.91;
      final to=center+normal*r*.94;
      c.drawPath(Path()..moveTo(from.dx,from.dy)..quadraticBezierTo(center.dx-r*.68,center.dy+r*.38,to.dx,to.dy),
        p..style=PaintingStyle.stroke..color=Colors.black38..strokeWidth=r*.14);
    }
  }
  @override
  bool shouldRepaint(_Arm old)=>old.cuff!=cuff;
}
