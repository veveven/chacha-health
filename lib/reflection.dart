import 'ink.dart';
import 'threshold.dart';
import 'dart:async';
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
  late final AnimationController clock=AnimationController(vsync:this,duration:const Duration(seconds:20))..forward();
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
    return Material(color:Colors.black,child:AnimatedBuilder(
      animation:clock,builder:(_,child){
        final t=clock.value*20;
        if(widget.gone&&t>=16){
          return Stack(fit:StackFit.expand,children:[AbsorbPointer(child:t<20?
            const Center(child:InkWord()):
            const EchoWall()),
            SafeArea(child:Align(alignment:Alignment.topRight,child:FilledButton(onPressed:widget.close,child:const Text('演出を閉じる')))),
          ]);
        }
        double fade(double start,double duration)=>((t-start)/duration).clamp(0.0,1.0);
        final face=reduce?0.0:fade(11.9,1.6)*(1-fade(14.6,.55));
        final message=t<2?'':t<5?'……まだ、そこにいるの？':t<7.4?'……開けないで。':
          t<9.5?'やめてって、言ったのに。':t<10.6?'':t<12.8?'縺薙ｏ縺…　こ わ い':t<15?'みつけた。':
          widget.gone?'':'もう、近づかないで。';
        return Stack(fit:StackFit.expand,children:[
          ThresholdScene(t,reduce),
          Opacity(opacity:face,child:Image.asset('assets/visitor.webp',fit:BoxFit.cover)),
          if(!reduce)CustomPaint(painter:_Damage((t*9).floor(),t>11&&t<14)),
          SafeArea(child:Column(children:[
            Row(children:[
              IconButton(color:Colors.white60,tooltip:sound?'音を止める':'音を流す',
                onPressed:(){setState(()=>sound=!sound);music(sound);},
                icon:Icon(sound?Icons.volume_up:Icons.volume_off)),
              const Spacer(),
              TextButton(onPressed:widget.close,child:const Text('演出を閉じる',style:TextStyle(color:Colors.white60))),
            ]),
            Expanded(child:Align(alignment:const Alignment(0,.74),child:Padding(
              padding:const EdgeInsets.all(20),child:Text(message,textAlign:TextAlign.center,
                style:TextStyle(fontFamily:'serif',fontSize:21,letterSpacing:2,
                  color:t<10?const Color(0xffeee2d4):const Color(0xffdb3035),
                  shadows:const [Shadow(blurRadius:8,color:Colors.black)]))))),
            if(!widget.gone&&t>=16)Padding(padding:const EdgeInsets.all(16),
              child:OutlinedButton(onPressed:widget.close,child:const Text('今はそっとしておく',style:TextStyle(color:Colors.white70)))),
          ])),
        ]);
      }));
  }
}

class _Damage extends CustomPainter{
  final int tick;
  final bool close;
  _Damage(this.tick,this.close);
  @override
  void paint(Canvas c,Size size){
    final r=math.Random(tick);
    final p=Paint();
    for(int i=0;i<170;i++){
      c.drawCircle(Offset(r.nextDouble()*size.width,r.nextDouble()*size.height),.7,p..color=Colors.white10);
    }
    if(close){
      for(int i=0;i<6;i++){
        c.drawRect(Rect.fromLTWH(0,size.height*r.nextDouble(),size.width,1+r.nextDouble()*5),p..color=Colors.black38);
      }
    }
  }
  @override
  bool shouldRepaint(_Damage old)=>tick!=old.tick;
}

class EchoWall extends StatefulWidget{
  const EchoWall({super.key});
  @override
  State<EchoWall> createState()=>_EchoWall();
}

class _EchoWall extends State<EchoWall>{
  late final Timer timer;
  int tick=0;
  @override
  void initState(){
    super.initState();
    timer=Timer.periodic(const Duration(milliseconds:180),(timer){
      if(TickerMode.of(context))setState(()=>tick++);
    });
  }
  @override
  void dispose(){timer.cancel();super.dispose();}
  @override
  Widget build(BuildContext context){
    final slow=MediaQuery.disableAnimationsOf(context);
    return Semantics(label:'どうして',child:RepaintBoundary(child:CustomPaint(
      painter:_Writing(slow?tick~/5:tick))));
  }
}

// Redraw only a fixed window. Old marks fade under the next layer.
class _Writing extends CustomPainter{
  final int tick;
  _Writing(this.tick);
  @override
  void paint(Canvas c,Size size){
    final count=tick<20?tick+1:21+(tick-20)*3;
    for(int i=math.max(0,count-240);i<count;i++){
      final r=math.Random(i*7919);
      final style=i==0?8:r.nextInt(r.nextInt(6)==0?15:9);
      final width=math.min(size.width,const [56.0,78.0,112.0,148.0,218.0][style~/3]);
      final x=i==0?size.width/2:r.nextDouble()*(size.width-width)+width/2;
      final y=i==0?size.height/2:r.nextDouble()*size.height;
      c.save();
      c.translate(x,y);
      if(i>0)c.rotate((r.nextDouble()-.5)*.44);
      c.translate(-width/2,-width*.16);
      drawWord(c,width,style%3);
      c.restore();
    }

  }
  @override
  bool shouldRepaint(_Writing old)=>tick!=old.tick;
}
