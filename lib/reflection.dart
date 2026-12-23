import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReflectionScene extends StatefulWidget {
  final bool gone, sound;
  final VoidCallback close;
  const ReflectionScene({super.key,required this.gone,required this.sound,required this.close});
  @override
  State<ReflectionScene> createState()=>_ReflectionScene();
}

class _ReflectionScene extends State<ReflectionScene> with SingleTickerProviderStateMixin,WidgetsBindingObserver {
  static const audio=MethodChannel('chacha/night');
  late bool sound=widget.sound;
  late final AnimationController clock=AnimationController(vsync:this,duration:const Duration(seconds:14))..forward();
  Future<void> music(bool on)async{
    try{await audio.invokeMethod<void>(on?'start':'stop');}catch(_){}
  }
  @override
  void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if(sound)music(true);
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state){
    if(state!=AppLifecycleState.resumed)music(false);
  }
  @override
  void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    music(false);
    clock.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context){
    final reduce=MediaQuery.disableAnimationsOf(context);
    return Scaffold(backgroundColor:const Color(0xff080a0c),body:SafeArea(child:AnimatedBuilder(
      animation:clock,builder:(_,child){
        final s=clock.value*14;
        final text=s<3?'やめてって、言ったのに。':s<5&&!reduce?'縺薙ｏ縺…　きこえ、てた？':
          s<9?'その手が、ずっと怖かった。':widget.gone?'もう、呼ばれても戻れないよ。':'今は、そっとしておいて。';
        return Stack(fit:StackFit.expand,children:[
          CustomPaint(painter:_Hall(s,!reduce)),
          Column(children:[
            Row(children:[
              IconButton(color:Colors.white70,tooltip:sound?'音を止める':'音を流す',
                onPressed:(){setState(()=>sound=!sound);music(sound);},
                icon:Icon(sound?Icons.volume_up:Icons.volume_off)),
              const Spacer(),
              TextButton(onPressed:widget.close,child:const Text('演出を閉じる',style:TextStyle(color:Colors.white70))),
            ]),
            Expanded(child:Align(alignment:Alignment.bottomCenter,child:SingleChildScrollView(
              padding:const EdgeInsets.all(22),child:Column(children:[
                const Text('茶々からのひとこと',style:TextStyle(color:Color(0xffd4827a),letterSpacing:3)),
                const SizedBox(height:12),
                Text(text,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xffefe4d8),fontFamily:'serif',fontSize:23,height:1.6)),
                const SizedBox(height:20),
                const Text('嫌がるしぐさは、やめてほしいという合図です。\n手を止めて、安心できる距離をとってください。',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70,height:1.6)),
                const SizedBox(height:18),
                OutlinedButton(onPressed:widget.close,child:Text(widget.gone?'お別れに戻る':'今はそっとしておく',style:const TextStyle(color:Colors.white))),
              ])))),
          ])
        ]);
      })));
  }
}

class _Hall extends CustomPainter{
  final double s;
  final bool animate;
  _Hall(this.s,this.animate);
  @override
  void paint(Canvas c,Size size){
    c.translate(size.width/2,size.height*.34);
    final k=math.min(size.width/370,size.height/720);
    c.scale(k);
    final p=Paint();
    final bounds=Rect.fromCenter(center:Offset.zero,width:600,height:560);
    c.drawRect(bounds,p..shader=const RadialGradient(colors:[Color(0xff612f31),Color(0xff080a0c)]).createShader(bounds));
    p.shader=null;
    c.drawRect(const Rect.fromLTWH(-62,-146,124,241),p..color=const Color(0xff050506));
    c.drawLine(const Offset(60,-145),const Offset(60,96),p..color=const Color(0xffaf6955)..strokeWidth=2);
    for(final side in [-1.0,1.0]){
      for(final y in [-145.0,95.0]){
        c.drawLine(Offset(side*62,y),Offset(side*270,y*2.4),p..color=Colors.black54);
      }
    }
    if(animate&&s>5.3&&s<6.05){
      c.save();
      c.rotate(-.27);
      c.drawOval(const Rect.fromLTWH(-37,-97,76,115),p..color=const Color(0xff9f9887));
      for(final x in [-16.0,17.0]){
        c.drawOval(Rect.fromCenter(center:Offset(x,-55),width:27,height:18),p..color=Colors.black);
        c.drawCircle(Offset(x+2,-54),1.7,p..color=Colors.white);
        c.drawLine(Offset(x,-50),Offset(x-3,-22),p..color=Colors.black45);
      }
      c.drawArc(const Rect.fromLTWH(-24,-37,47,34),0,math.pi,false,p..style=PaintingStyle.stroke..strokeWidth=3..color=Colors.black);
      p.style=PaintingStyle.fill;
      c.restore();
    }
    final random=math.Random(animate?(s*6).floor():0);
    for(int i=0;i<130;i++){
      c.drawCircle(Offset(random.nextDouble()*370-185,random.nextDouble()*340-190),.75,p..color=Colors.white12);
    }
  }
  @override
  bool shouldRepaint(_Hall old)=>animate||old.animate!=animate;
}
