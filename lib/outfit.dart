import 'benefits.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

const pieces=['ベッド'];
const looks=[['使わない','ミルクティー','月夜のベルベット']];
const keys=['bedding'];
bool owns(Map profile,int part,int tier)=>tier==0||
  (tier==2?premiumAccess(profile):profile['giftbedding']==true||profile['care']?['bed']==true);
class Outfit{
  final int bedding;
  const Outfit([this.bedding=0]);
  factory Outfit.read(Map p){
    final int id=p['bedding']??(p['luxury']==true?2:p['care']?['bed']==true?1:0);
    return Outfit(id>=0&&id<=2&&owns(p,0,id)?id:0);
  }
  int at(int index)=>bedding;
  Outfit preview(int i,int v)=>Outfit(v);
}

// Sprite coordinates within one 110 x 110 frame, including the meal poses.
typedef Rig=({Offset left,Offset mid,Offset right,Offset back,Offset belly});
bool hiddenBand(bool pup,int frame)=>frame==9||pup&&[10,12,13,14,15].contains(frame);
Rig rig(bool pup,int f){
  Rig r(double x,double y,double a,double b,double u,double v,double bx,double by,double gx,double gy)=>
    (left:Offset(x,y),mid:Offset(a,b),right:Offset(u,v),back:Offset(bx,by),belly:Offset(gx,gy));
  if(f==16)return pup?r(42,69,46,67,57,51,68,38,69,79):r(32,58,37,55,45,33,60,35,60,73);
  if(f==19)return pup?r(39,72,44,69,53,53,68,38,69,79):r(31,57,36,55,46,32,60,35,60,73);
  if(f==17||f==18)return pup?r(48,82,49,76,42,56,57,35,66,71):r(40,69,40,64,27,44,56,34,66,69);
  if(f<4){
    final dy=f>=2?2.0:0.0;
    return pup?r(35,59+dy,39,58+dy,54,46+dy,63,37,65,72):r(31,58,35,57,51,47,61,40,63,69);
  }
  if(f==7)return pup?r(35,46,39,45,57,35,65,34,55,64):r(25,40,32,41,49,37,58,35,51,61);
  if(f==8)return pup?r(26,65,40,71,57,66,65,49,64,79):r(28,65,35,67,53,57,64,48,67,76);
  if(f==11)return pup?r(39,41,53,38,66,39,55,48,55,72):r(43,40,57,40,68,47,57,48,57,70);
  if(f==12)return pup?r(33,80,42,82,54,77,65,48,72,80):r(33,80,41,79,55,69,60,45,72,75);
  if(f==13)return pup?r(47,33,52,35,64,38,61,36,52,58):r(32,36,41,38,56,37,59,39,52,59);
  if(f==14)return pup?r(43,68,48,67,53,62,74,35,84,64):r(41,61,45,59,55,46,60,33,67,64);
  if(f==15)return pup?r(34,68,43,70,56,66,72,48,75,75):r(31,70,37,71,54,57,75,48,77,75);
  if(f==10)return pup?r(35,51,52,55,66,51,72,43,68,69):r(23,52,30,54,46,46,60,40,61,66);
  if(f==6&&!pup)return r(27,48,34,50,50,43,60,39,62,66);
  return pup?r(42,51,56,55,70,51,73,49,70,78):r(25,50,32,52,49,45,60,39,62,66);
}

class Gear extends StatelessWidget{
  final Outfit outfit;
  final int tag,frame;
  final bool pup,walking;
  final double time;
  const Gear(this.outfit,this.tag,this.frame,this.pup,this.time,{this.walking=false,super.key});
  @override
  Widget build(BuildContext context){
    if(hiddenBand(pup,frame))return const SizedBox.shrink();
    final fit=rig(pup,frame);
    return IgnorePointer(child:LayoutBuilder(builder:(_,box){
      final u=box.maxWidth/110;
      final center=fit.mid;
      final d=u*(pup?12.8:11.5);
      return Stack(clipBehavior:Clip.none,fit:StackFit.expand,children:[
        if(tag>0&&tag<=3&&frame!=11)Positioned(
          left:center.dx*u-d/2,top:(center.dy-1.45)*u,width:d,height:d*1.22,
          child:Transform.rotate(alignment:Alignment.topCenter,
            angle:(walking ? .21:.055)*math.sin(time*(walking?9:3.4)),
            child:Image.asset('assets/charm$tag.webp',fit:BoxFit.contain,alignment:Alignment.topCenter))),
      ]);
    }));
  }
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
