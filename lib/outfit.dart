import 'dart:math' as math;
import 'package:flutter/material.dart';

const pieces=['首輪','リード','ハーネス','ベッド'];
const looks=[
  ['いつもの赤','森のレザー','ミッドナイト'],
  ['いつものリード','森の編みリード','夜空のリード'],
  ['着けない','フォレスト','星降るネイビー'],
  ['使わない','ミルクティー','月夜のベルベット'],
];
const tone=[Color(0xffbb4432),Color(0xff137666),Color(0xff333c83)];
const brass=Color(0xffffd88a);
const keys=['band','lead','vest','bedding'];
bool owns(Map profile,int part,int tier){
  if(tier==0)return true;
  if(tier==2)return profile['paidSlots']==true;
  return profile['gift${keys[part]}']==true||part==3&&profile['care']?['bed']==true;
}
class Outfit{
  final int band,lead,vest,bedding;
  const Outfit([this.band=0,this.lead=0,this.vest=0,this.bedding=0]);
  factory Outfit.read(Map p){
    int item(int k){
      final int id=p[keys[k]]??(k==3?(p['luxury']==true?2:p['care']?['bed']==true?1:0):0);
      return id>=0&&id<=2&&owns(p,k,id)?id:0;
    }
    return Outfit(item(0),item(1),item(2),item(3));
  }
  int at(int index)=>[band,lead,vest,bedding][index];
  Outfit preview(int i,int v)=>Outfit(i==0?v:band,i==1?v:lead,i==2?v:vest,i==3?v:bedding);
}

// Sprite coordinates within one 110 x 110 frame, including the meal poses.
typedef Rig=({Offset left,Offset mid,Offset right,Offset back,Offset belly});
Rig rig(bool pup,int f){
  Rig r(double x,double y,double a,double b,double u,double v,double bx,double by,double gx,double gy)=>
    (left:Offset(x,y),mid:Offset(a,b),right:Offset(u,v),back:Offset(bx,by),belly:Offset(gx,gy));
  if(f>=16){
    if(f==16||f==19)return pup?r(29,65,47,64,60,32,68,38,69,79):r(32,57,43,56,48,30,60,35,60,73);
    return pup?r(27,76,44,60,46,43,57,35,66,71):r(26,75,42,58,40,41,56,34,66,69);
  }
  if(f<4)return pup?r(30,58,44,57,52,32,63,37,65,72):r(30,56,41,53,49,34,61,40,63,69);
  if(f==7)return pup?r(30,43,45,44,58,23,65,34,55,64):r(23,40,38,41,49,23,58,35,51,61);
  if(f==8)return pup?r(20,63,36,69,53,58,65,49,64,79):r(24,63,38,66,54,51,64,48,67,76);
  if(f==11)return pup?r(34,45,54,37,75,44,55,48,55,72):r(43,45,58,39,72,42,57,48,57,70);
  if(f==12)return pup?r(26,86,40,86,59,69,65,48,72,80):r(22,84,37,83,53,64,60,45,72,75);
  if(f==13)return pup?r(34,36,49,36,60,25,61,36,52,58):r(29,36,43,39,58,26,59,39,52,59);
  if(f==14)return pup?r(43,64,59,60,72,39,74,35,84,64):r(30,59,44,58,54,37,60,33,67,64);
  if(f==15)return pup?r(27,72,44,75,63,64,72,48,75,75):r(31,69,48,71,64,54,75,48,77,75);
  if(f==10)return pup?r(36,45,54,53,70,45,72,43,68,69):r(24,47,34,53,50,41,60,40,61,66);
  return pup?r(36,48,55,56,73,48,73,49,70,78):r(23,49,35,52,50,44,60,39,62,66);
}

void strap(Canvas c,Path path,int tier,double width){
  final p=Paint()..style=PaintingStyle.stroke..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  c.drawPath(path.shift(const Offset(.4,1)),p..color=Colors.black45..strokeWidth=width+1
    ..maskFilter=const MaskFilter.blur(BlurStyle.normal,.75));
  p.maskFilter=null;
  c.drawPath(path,p..color=const Color(0xff38251f)..strokeWidth=width+.32);
  final shade=tone[tier];
  final bounds=path.getBounds().inflate(width*.45);
  p.shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
    colors:[Color.lerp(shade,Colors.black,.5)!,Color.lerp(shade,Colors.white,.21)!,shade,Color.lerp(shade,Colors.black,.42)!,shade]).createShader(bounds);
  c.drawPath(path,p..strokeWidth=width);
  p.shader=null;
  c.drawPath(path.shift(Offset(0,-width*.28)),p..color=Colors.white30..strokeWidth=.55);
  if(tier!=0){
    p.color=const Color(0xffe1bc84);
    for(final line in path.computeMetrics()){
      for(double i=1;i<line.length;i+=3.6){
        final a=line.getTangentForOffset(i);
        if(a!=null)c.drawLine(a.position,a.position+a.vector*1.35,p);
      }
    }
  }
}

class Gear extends StatelessWidget{
  final Outfit outfit;
  final int tag,frame;
  final bool pup,walking;
  final double time;
  const Gear(this.outfit,this.tag,this.frame,this.pup,this.time,{this.walking=false,super.key});
  @override
  Widget build(BuildContext context){
    if(frame==9)return const SizedBox.shrink();
    final fit=rig(pup,frame);
    return IgnorePointer(child:LayoutBuilder(builder:(_,box){
      final u=box.maxWidth/110;
      final center=fit.mid;
      final d=u*(pup?12.8:11.5);
      return Stack(clipBehavior:Clip.none,fit:StackFit.expand,children:[
        CustomPaint(painter:_Straps(outfit,fit,walking)),
        if(tag>0&&tag<=3&&frame!=11)Positioned(
          left:center.dx*u-d/2,top:(center.dy+.9)*u,width:d,height:d*1.22,
          child:Transform.rotate(alignment:Alignment.topCenter,
            angle:(walking ? .21:.055)*math.sin(time*(walking?9:3.4)),
            child:Image.asset('assets/charm$tag.webp',fit:BoxFit.contain,alignment:Alignment.topCenter))),
      ]);
    }));
  }
}

class _Straps extends CustomPainter{
  final Outfit gear;
  final Rig r;
  final bool walking;
  _Straps(this.gear,this.r,this.walking);
  @override
  void paint(Canvas c,Size size){
    c.scale(size.width/110);
    final a=r.left,m=r.mid,b=r.right,d=r.back,e=r.belly;
    final p=Paint();
    if(walking&&gear.vest!=0){
      final chest=m+const Offset(2,9);
      final join=Offset.lerp(d,e,.53)!;
      final y=Path()..moveTo(d.dx,d.dy)..quadraticBezierTo(e.dx+4,join.dy,e.dx,e.dy);
      strap(c,y,gear.vest,7.5);
      strap(c,Path()..moveTo(d.dx,d.dy)..lineTo(chest.dx,chest.dy)..lineTo(e.dx,e.dy),gear.vest,5);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center:join,width:8,height:6),const Radius.circular(1.6)),p..color=brass);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center:join,width:5,height:3),const Radius.circular(.8)),p..color=tone[gear.vest]);
    }
    final path=Path()..moveTo(a.dx,a.dy)..quadraticBezierTo(
      m.dx*2-(a.dx+b.dx)/2,m.dy*2-(a.dy+b.dy)/2,b.dx,b.dy);
    final bandWidth=gear.band==0?3.1:4.9;
    c.saveLayer(path.getBounds().inflate(8),Paint());
    strap(c,path,gear.band,bandWidth);
    // The back of the collar passes under the ruff at either end.
    final strand=Paint()..blendMode=BlendMode.dstOut;
    for(final end in [a,b]){
      strand.shader=const RadialGradient(colors:[Colors.black,Colors.transparent])
        .createShader(Rect.fromCircle(center:end,radius:bandWidth));
      c.drawCircle(end,bandWidth,strand);
    }
    final line=path.computeMetrics().first;
    for(double i=0;i<line.length;i+=.88){
      final tangent=line.getTangentForOffset(i)!;
      final normal=Offset(-tangent.vector.dy,tangent.vector.dx);
      final outer=tangent.position-normal*(bandWidth*.56);
      final length=(.3+.7*math.sin(43*i).abs());
      c.drawLine(outer,outer+normal*length+const Offset(.22,.12),
        p..color=const Color(0x8adead76)..strokeWidth=.4);
    }
    c.restore();
    if(gear.band!=0){
      final tangent=path.computeMetrics().first.getTangentForOffset(4);
      if(tangent!=null){
        c.save();
        c.translate(tangent.position.dx,tangent.position.dy);
        c.rotate(math.atan2(tangent.vector.dy,tangent.vector.dx));
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-1.65,-2.7,3.3,5.4),const Radius.circular(.7)),
          p..color=brass..strokeWidth=.82..style=PaintingStyle.stroke);
        p.style=PaintingStyle.fill;
        c.restore();
      }
    }
    c.drawCircle(m,2.15,p..color=const Color(0xff845621));
    c.drawCircle(m,1.55,p..color=brass);
    c.drawCircle(m+const Offset(-.4,-.4),.65,p..color=Colors.white);
    if(walking){
      final anchor=gear.vest==0?b:d;
      c.drawCircle(anchor,3,p..style=PaintingStyle.stroke..strokeWidth=1.3..color=brass);
    }
  }
  @override
  bool shouldRepaint(_Straps old)=>r!=old.r||gear!=old.gear||walking!=old.walking;
}

class Nest extends StatelessWidget{
  final int tier;
  final bool front,wide;
  const Nest(this.tier,this.wide,{this.front=false,super.key});
  @override
  Widget build(BuildContext context)=>Align(alignment:const Alignment(0,.9),
    child:FractionallySizedBox(widthFactor:wide ? .61:.98,heightFactor:.48,
      child:ClipPath(clipper:front?_Lip(tier):null,child:Image.asset('assets/nest$tier.webp',fit:BoxFit.fill))));
}
class _Lip extends CustomClipper<Path>{
  final int tier;
  _Lip(this.tier);
  @override
  Path getClip(Size s){
    final w=s.width,h=s.height;
    final p=Path()..moveTo(0,h*.31);
    if(tier==1){
      p.cubicTo(w*.08,h*.76,w*.92,h*.76,w,h*.31);
    }else{
      p.cubicTo(w*.09,h*.55,w*.22,h*.46,w*.27,h*.58);
      p.cubicTo(w*.3,h*.84,w*.39,h*.75,w*.5,h*.77);
      p.cubicTo(w*.72,h*.78,w*.67,h*.78,w*.74,h*.56);
      p.quadraticBezierTo(w*.95,h*.47,w,h*.31);
    }
    return p..lineTo(w,h)..lineTo(0,h)..close();
  }
  @override
  bool shouldReclip(_Lip old)=>tier!=old.tier;
}
