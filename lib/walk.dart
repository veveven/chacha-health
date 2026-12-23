import 'coat.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'places.dart';

int trail(int place) => place == -1 ? 0 : place;

class Walk extends StatefulWidget {
  final int place, tag;
  final bool puppy,senior,quiet;
  const Walk(this.place, this.tag, {this.puppy=false,this.senior=false,this.quiet=false,super.key});
  @override
  State<Walk> createState() => _Walk();
}

class _Walk extends State<Walk> with SingleTickerProviderStateMixin {
  late final int seconds = widget.place == 30 ? 13 : 9;
  late final AnimationController clock = AnimationController(
    vsync:this, duration:Duration(seconds:seconds),
  )..forward();

  @override
  void dispose(){
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding:const EdgeInsets.symmetric(horizontal:12,vertical:8),
    clipBehavior:Clip.antiAlias,
    backgroundColor:const Color(0xfffaf8f0),
    child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      Row(children:[
        const SizedBox(width:16),
        const Icon(Icons.pets,color:Color(0xff236b52)),
        const SizedBox(width:8),
        Expanded(child:Text('${places[widget.place]}をお散歩',style:const TextStyle(fontWeight:FontWeight.bold))),
        IconButton(tooltip:'閉じる',onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close)),
      ]),
      AspectRatio(aspectRatio:400/264,child:RepaintBoundary(child:FittedBox(
        fit:BoxFit.contain,
        child:SizedBox(width:400,height:264,child:AnimatedBuilder(
          animation:clock,
          child:PlaceView(widget.place,night:DateTime.now().hour>=22||DateTime.now().hour<6),
          builder:(_,background)=>WalkFrame(widget.place,clock.value*seconds,widget.tag,background!,puppy:widget.puppy,senior:widget.senior,quiet:widget.quiet),
        )),
      ))),
      Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
        TextButton.icon(onPressed:()=>clock.forward(from:0),icon:const Icon(Icons.replay),label:const Text('もう一度')),
        FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('戻る')),
      ]),
    ])),
  );
}

double _unit(double x)=>x.clamp(0.0,1.0).toDouble();
double _ease(double x){
  final a=_unit(x);
  return a*a*(3-2*a);
}

class WalkFrame extends StatelessWidget {
  final int place, tag;
  final double t;
  final Widget background;
  final bool puppy,senior,quiet;
  const WalkFrame(this.place,this.t,this.tag,this.background,{this.puppy=false,this.senior=false,this.quiet=false,super.key});

  @override
  Widget build(BuildContext context) {
    final stride=(t*11).floor()%4;
    final bounce=6*math.sin(t*math.pi*2.75).abs();
    int f=stride;
    double x=218-93*_ease((t-.45)/2.05), y=83-bounce;
    bool sniff=false;
    double turn=0;
    Offset? leaf, ball, snow;
    double depth=0, spray=0, threat=0;
    String words='おさんぽ、行こう！';
    if(senior||quiet){
      x=218-140*_ease((t-(t-5).clamp(0,2))/(place==30?13:9));
      y=83-2*math.sin(t*3).abs();
      f=(t*3).floor()%4;
      if(t>5&&t<7){f=8;x=218-140*_ease(5/(place==30?13:9));}
      words=quiet?'少し離れて歩いてね…':f==8?'ひと休みしよう':'ゆっくり行こうね';
    }else if(t<.45){f=4;y=83;}
    else if(t<2.5){words='るんるん ♪';}
    else if(place==5){
      final approach=_ease((t-2.5)/1.6);
      final jump=_unit((t-5.25)/.65);
      x=125-59*approach+124*_ease(jump)-24*_ease(t-6.6);
      threat=_ease((t-4.95)*4)*(1-_ease(t-7.2));
      words='あれ？ カニさんだ！';
      if(t>=4.1 && t<5.25){
        sniff=true;
        f=t<4.32?0:1;
        y=77+2*math.sin(18*t);
        words='くんくん…';
      }else if(t>=5.25){
        f=jump<1?7:t<7?10:4;
        y=83-46*math.sin(math.pi*jump);
        words=t<7?'わっ！ びっくりした！':'そ〜っと帰ろうね';
      }
    }else if(place==30){
      x=125+29*_ease(t-2.5);
      final leap=_unit((t-3.15)/.9);
      final jump=47*math.sin(math.pi*leap);
      y=83-jump;
      f=leap>0&&leap<1?13:4;
      words='こっちに投げて！';
      if(t>=2.6&&t<3.6){
        final a=t-2.6;
        ball=Offset(-10+220*a,108-140*a+100*a*a);
      }
      if(t>=3.6){
        words='ぱくっ！';
        if(t<3.89)ball=Offset(x+55,y+33);
        spray=_unit((t-3.6)*2.6);
      }
      if(t>=4.65){
        spray=0;
        ball=null;
        words='ふかふかだ〜！';
        depth=_ease((t-4.65)/1.25)*(1-_ease((t-8.4)/.85));
        x=154-108*_ease((t-4.65)/4.4);
        y=83+depth*9-bounce;
        f=stride;
        if(t>=8.4){
          final pop=_unit((t-8.4)/1.15);
          y=83-43*math.sin(math.pi*pop);
          x=46+78*_ease(pop);
          f=pop<.64?7:4;
          words='ぴょん！';
          if(t>9.22&&t<10.86){
            snow=puppy?Offset(x+82,y+54):Offset(x+48,y+51);
            words='お鼻、つめたい…';
          }
          if(t>=10.65&&t<11.95){
            turn=.15*math.sin(37*t)*math.sin(math.pi*(t-10.65)/1.3);
            f=5;
            spray=_unit((t-10.86)/.85);
            words='ぶるぶるっ！';
          }
          if(t>=11.95){f=6;words='もう一回、遊ぼう！';}
        }
      }
    }else{
      final a=t-2.5;
      final flutter=math.sin(2.1*a);
      x=125+42*flutter;
      leaf=Offset(x-24+19*math.sin(4.2*a),109+53*math.cos(2.5*a));
      words='葉っぱ、まって〜！';
      for(final start in [3.3,5.8]){
        final u=(t-start)/.82;
        if(u>=0&&u<1){
          f=7;
          y=83-48*math.sin(math.pi*u);
          leaf=Offset(x-14+47*math.sin(math.pi*u),y+24);
        }
      }
      if(t>6.8&&t<=7.4){
        leaf=Offset.lerp(leaf,Offset(x,y)+(puppy?const Offset(47,112):const Offset(42,103)),_ease((t-6.8)/.6));
      }
      if(t>7.4){
        f=12;
        y=83;
        x=125+42*math.sin(2.1*4.9);
        leaf=Offset(x,y)+(puppy?const Offset(47,112):const Offset(42,103));
        words='つかまえた！';
      }
    }
    final collar=sniff?(f==0?const Offset(57,70):const Offset(51,91)):
        f<4?const Offset(73,71):f==13?const Offset(66,54):
        f==7?const Offset(56,55):f==12?const Offset(59,110):const Offset(55,73);
    final neck=Offset(x,y)+(puppy&&!sniff&&f>=4&&f<=6?const Offset(80,80):collar);
    final caught=leaf!=null&&f==12;
    return Stack(clipBehavior:Clip.hardEdge,children:[
      Positioned.fill(child:background),
      Positioned.fill(child:CustomPaint(painter:_Scene(t,neck,caught?null:leaf,threat,place,depth))),
      Positioned(left:x,top:y,width:160,height:160,child:Transform.rotate(angle:turn,child:
        ClipRect(child:FractionallySizedBox(
          widthFactor:sniff?2:4,heightFactor:sniff?2:4,
          alignment:sniff?Alignment(f==0?-1:1,-1):Alignment((f%4)*2/3-1,(f~/4)*2/3-1),
          child:coat(sniff?(puppy?'assets/puppy-meal.webp':'assets/meal.webp'):(puppy?'assets/puppy.webp':'assets/pet.webp'),senior:senior),
        )))),
      if(caught)Positioned.fill(child:CustomPaint(painter:_Leaf(leaf,t))),
      if(tag>0&&depth<.3)
        Positioned(left:neck.dx-9,top:neck.dy-7,child:Icon(tag==3?Icons.diamond:tag==1?Icons.local_florist:Icons.star_rounded,size:17,color:tag==3?Colors.cyanAccent:tag==1?Colors.pinkAccent:Colors.amber)),
      Positioned.fill(child:CustomPaint(painter:_Powder(t,Offset(x,y),ball,snow,depth,spray))),
      Positioned(top:12,left:12,child:DecoratedBox(
        decoration:BoxDecoration(color:const Color(0xfafffdf6),borderRadius:BorderRadius.circular(18)),
        child:Padding(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),
          child:Text(words,style:const TextStyle(color:Color(0xff214a38),fontSize:16,fontWeight:FontWeight.bold))))),
    ]);
  }
}

class _Scene extends CustomPainter {
  final double t, threat, depth;
  final Offset neck;
  final Offset? leaf;
  final int place;
  _Scene(this.t,this.neck,this.leaf,this.threat,this.place,this.depth);

  @override
  void paint(Canvas c,Size size){
    final p=Paint()..strokeCap=StrokeCap.round;
    c.drawOval(Rect.fromCenter(center:Offset(neck.dx+18,224),width:126,height:14),p..color=Colors.black26);
    final end=Offset.lerp(const Offset(410,54),neck,_ease(t/.42))!;
    final leash=Path()..moveTo(406,42)..quadraticBezierTo(
      318,125+12*math.sin(t*5),end.dx,end.dy);
    c.drawPath(leash,p..style=PaintingStyle.stroke..color=const Color(0xff743322)..strokeWidth=5);
    c.drawPath(leash,p..color=const Color(0xffff7650)..strokeWidth=3);
    c.drawCircle(end,4,p..color=const Color(0xffffdb74)..strokeWidth=2);
    p.style=PaintingStyle.fill;
    if(t>.6&&t<2.5){
      for(int i=0;i<2;i++){
        final a=(t+i*.5)%1;
        final o=neck+Offset(-65.0+i*24,-42-35*a);
        p.color=Color.fromRGBO(255,229,103,1-a);
        c.drawCircle(o,5,p);
        c.drawLine(o+const Offset(4,0),o+const Offset(4,-16),p..strokeWidth=3);
        c.drawLine(o+const Offset(4,-16),o+const Offset(10,-13),p);
      }
    }
    if(leaf!=null){
      _Leaf(leaf!,t).paint(c,size);
    }
    if(place==5&&t>2.45){
      c.save();
      c.translate(52*_ease((t-2.45)/.7),211+2*math.sin(8*t));
      const red=Color(0xffce391f);
      for(final side in [-1.0,1.0]){
        c.save();
        c.scale(side,1);
        for(int i=0;i<3;i++){
          c.drawPath(Path()..moveTo(12,i*4.0)..lineTo(29.0-i*3,2+i*5.0)..lineTo(33.0-i*4,10+i*4.0),
            p..style=PaintingStyle.stroke..color=red..strokeWidth=3);
        }
        final claw=Offset(29,-9-threat*24+2*math.sin(t*15));
        c.drawLine(const Offset(15,0),claw,p..strokeWidth=5);
        c.drawArc(Rect.fromCircle(center:claw,radius:10),-1,5.1,true,p..style=PaintingStyle.fill..color=const Color(0xffff5833));
        c.restore();
      }
      c.drawOval(const Rect.fromLTWH(-21,-10,42,22),p..color=red);
      for(final x in [-9.0,9.0]){
        c.drawCircle(Offset(x,-10),6,p..color=Colors.white);
        c.drawCircle(Offset(x+2,-11),3,p..color=Colors.black);
      }
      c.restore();
    }
  }
  @override
  bool shouldRepaint(_Scene old)=>old.t!=t||old.place!=place;
}

class _Powder extends CustomPainter {
  final double t,depth,spray;
  final Offset dog;
  final Offset? ball,snow;
  _Powder(this.t,this.dog,this.ball,this.snow,this.depth,this.spray);
  @override
  void paint(Canvas c,Size size){
    final p=Paint();
    if(depth>0){
      final bank=Path()..moveTo(0,264);
      for(int i=0;i<=400;i++){
        final u=i-dog.dx;
        // Snow rises between the ears and the curled tail.
        final edge=u<39?33.0:u<70?41.0:u<93?30.0:59.0;
        bank.lineTo(i.toDouble(),264*(1-depth)+depth*(dog.dy+edge+2*math.sin(i*.15+t*5)));
      }
      bank.lineTo(400,264);
      bank.close();
      c.drawPath(bank,p..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
        colors:[Colors.white,Color(0xffbdd7f4)]).createShader(const Rect.fromLTWH(0,120,400,144)));
      p.shader=null;
      for(int i=0;i<18;i++){
        final a=(t*2+i*.31)%1;
        c.drawCircle(dog+Offset(25+135*(i%4)/4+25*a,50+20*a-24*math.sin(math.pi*a)),3*(1-a)*depth,p..color=Colors.white);
      }
    }
    if(ball!=null){
      c.drawCircle(ball!,13,p..color=const Color(0xff9abddd));
      c.drawCircle(ball!+const Offset(-1,-2),11,p..color=Colors.white);
    }
    if(snow!=null){
      c.drawCircle(snow!,9,p..color=const Color(0xffc7e5ff));
      c.drawCircle(snow!+const Offset(0,-3),8,p..color=Colors.white);
      c.drawCircle(snow!+const Offset(-7,-1),5,p);
    }
    if(spray>0&&spray<1){
      final center=t<5?const Offset(209,69):dog+const Offset(48,51);
      for(int i=0;i<29;i++){
        final v=45+(i%6)*15.0;
        c.drawCircle(center+Offset(math.cos(i*2.4)*spray*v,math.sin(i*2.4)*spray*v+80*spray*spray),4*(1-spray),p..color=Colors.white);
      }
    }
  }
  @override
  bool shouldRepaint(_Powder old)=>old.t!=t;
}

class _Leaf extends CustomPainter{
  final Offset leaf;
  final double t;
  _Leaf(this.leaf,this.t);
  @override
  void paint(Canvas c,Size size){
    final p=Paint();
      c.save();
      c.translate(leaf.dx,leaf.dy);
      c.rotate(t<7.4?t*4:-.45);
      final shape=Path()..moveTo(-15,0)..quadraticBezierTo(-2,-19,16,0)
        ..quadraticBezierTo(0,17,-15,0);
      c.drawPath(shape,p..color=const Color(0xffff9e29));
      c.drawPath(Path()..moveTo(-15,0)..quadraticBezierTo(-2,-19,16,0)..close(),p..color=const Color(0xffd9501e));
      c.drawLine(const Offset(-19,1),const Offset(13,0),p..color=const Color(0xffffe297)..strokeWidth=1.7);
      c.restore();
  }
  @override
  bool shouldRepaint(_Leaf old)=>t!=old.t||leaf!=old.leaf;
}
