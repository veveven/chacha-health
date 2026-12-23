import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

// Original, hand-drawn どうして lettering. Replay pictures instead of laying out
// hundreds of strings or relying on a device's Japanese fallback font.
class InkWord extends StatelessWidget{
  final double width;
  const InkWord({this.width=196,super.key});
  @override
  Widget build(BuildContext context)=>Semantics(label:'どうして',child:CustomPaint(
    size:Size(width,width*.39),painter:InkPainter()));
}
class InkPainter extends CustomPainter{
  @override
  void paint(Canvas c,Size s)=>drawWord(c,s.width,2);
  @override
  bool shouldRepaint(InkPainter old)=>false;
}
final _words=List.generate(3,_engrave);
void drawWord(Canvas c,double width,int ink){
  c.save();
  c.scale(width/340);
  c.drawPicture(_words[ink]);
  c.restore();
}

ui.Picture _engrave(int index){
  final recorder=ui.PictureRecorder();
  final c=Canvas(recorder);
  final rng=math.Random(37);
  final ink=const [Color(0xff660308),Color(0xffab0509),Color(0xffdf1118)][index];
  final p=Paint()..color=ink;
  final strokes=[
    Path()..moveTo(14,6)..cubicTo(17,24,19,40,33,53),
    Path()..moveTo(60,30)..cubicTo(42,45,-9,78,17,92)..quadraticBezierTo(31,100,68,90),
    Path()..moveTo(49,12)..lineTo(56,25),
    Path()..moveTo(60,5)..lineTo(68,19),
    Path()..moveTo(100,8)..quadraticBezierTo(118,16,134,14)..lineTo(122,22),
    Path()..moveTo(83,51)..cubicTo(146,10,161,61,105,109),
    Path()..moveTo(182,4)..cubicTo(189,32,158,144,244,67),
    Path()..moveTo(240,40)..cubicTo(265,36,303,17,330,15)..cubicTo(292,19,253,86,314,103),
  ];
  for(final path in strokes){
    final line=path.computeMetrics().first;
    Offset at(double d)=>line.getTangentForOffset(d)!.position;
    for(int i=0;i<9;i++){
      final offset=(i-4)*.84;
      Offset? prior;
      for(double d=0;d<line.length;d+=1.5){
        final t=d/line.length;
        final v=line.getTangentForOffset(d)!.vector;
        final taper=.17+.87*math.pow(math.sin(t*math.pi),.47);
        final pt=at(d)+Offset(-v.dy,v.dx)*(offset*taper+rng.nextDouble()*1.1);
        if(prior!=null&&(i==4||rng.nextDouble()>.08)){
          p.strokeWidth=(i==4?2.1:1.18)*taper;
          c.drawLine(prior,pt,p);
        }
        prior=pt;
      }
    }
    for(int j=0;j<22;j++){
      final point=at(line.length*rng.nextDouble());
      c.drawCircle(point+Offset(rng.nextDouble()*14-7,rng.nextDouble()*13-6),rng.nextDouble()*.89,p);
    }
    if(line.length>40){
      final point=at(line.length*.83);
      final tip=point+Offset(-1,10+rng.nextDouble()*24);
      c.drawPath(Path()..moveTo(point.dx-1.1,point.dy)..lineTo(tip.dx,tip.dy)..lineTo(point.dx+1.1,point.dy)..close(),p);
      c.drawCircle(tip,.85,p);
    }
  }
  return recorder.endRecording();
}
