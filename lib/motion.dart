import 'dart:math';
import 'package:flutter/material.dart';
import 'program.dart';

const moves=[
 ('壁腕立て伏せ','壁に向かい、胸の高さで肩幅より少し広く両手をつく。','足を動かさずに肘を曲げ、胸を壁へ近づける。','腰を反らさず壁を押して戻る。'),
 ('膝つき腕立て伏せ','マットに膝をつき、肩幅より少し広く手を置く。','頭から膝までをまっすぐに保ち、肘を曲げて胸を下ろす。','息を吐きながら床を押す。腰だけ先に上げない。'),
 ('腕立て伏せ','両手は肩幅よりやや広く。つま先で体を支え、視線は床へ。','腹部に力を入れ、頭からかかとまで一直線のまま胸を下ろす。','息を吐きながら床を押す。難しければ壁で試す。'),
 ('椅子スクワット','滑らない安定した椅子の前で足を腰幅に開き、両腕を前に伸ばす。','膝をつま先の方向へ。お尻を後ろに引き、ゆっくり座る。','少し前傾し、足裏全体で床を押して立つ。'),
 ('スクワット','足を肩幅に開き、両腕を前に伸ばす。','かかとは床につけ、膝とつま先を同じ方向に向け、お尻を後ろへ。','無理のない深さからゆっくり立ち上がる。'),
 ('椅子で片膝上げ','動かない椅子に座り、背筋を伸ばして足裏を床につける。','息を吐きながら片膝を少し上げる。上体は後ろに倒さない。','ゆっくり下ろす。反対側も同じように。'),
 ('椅子でかかと上げ','安定した椅子に座り、膝の下に足を置く。','つま先をつけたまま両かかとを上げる。','反動をつけずにかかとを床に戻す。'),
 ('椅子で肩甲骨寄せ','安定した椅子に座り、肩を下げて肘を曲げる。','肘を後ろに引いて肩甲骨をそっと寄せる。','腰を反らさず、肩の力を抜いて戻す。'),
 ('椅子で腕振り','動かない椅子で足裏を床につけ、肘を軽く曲げる。','肩の力を抜き、左右の腕を交互に振る。','上体を大きく揺らさず、ゆっくり続ける。'),
 ('足踏み','周りを片付け、背筋を伸ばす。','片足を軽く上げ、反対側の腕を前に振る。','静かに足を下ろし、左右を交代する。'),
];
int firstMove(DailyProgram p)=>switch(p.weekday){
  0||3=>p.gentle?7:p.trained?2:p.full&&p.plus?1:0,
  2||5=>p.gentle?8:9,
  _=>3,
};
class ExercisePlayer extends StatefulWidget{
  final DailyProgram plan;
  const ExercisePlayer(this.plan,{super.key});
  @override
  State<ExercisePlayer> createState()=>_PlayerState();
}
class _PlayerState extends State<ExercisePlayer> with SingleTickerProviderStateMixin{
  late int index=firstMove(widget.plan);
  late final AnimationController clock=AnimationController(vsync:this,animationBehavior:AnimationBehavior.preserve);
  bool slow=false,started=false;
  void play()=>clock.repeat(period:Duration(seconds:slow?8:4));
  @override
  void didChangeDependencies(){
    super.didChangeDependencies();
    if(MediaQuery.disableAnimationsOf(context)){clock.stop();}else if(!started){play();}
    started=true;
  }
  @override
  void dispose(){clock.dispose();super.dispose();}
  @override
  Widget build(BuildContext context){
    final m=moves[index];
    return Scaffold(appBar:AppBar(title:const Text('運動のお手本')),body:SafeArea(child:ListView(
      padding:const EdgeInsets.all(16),children:[
        DropdownButton<int>(isExpanded:true,value:index,items:[
          for(final (i,v) in moves.indexed)DropdownMenuItem(value:i,child:Text(v.$1))],
          onChanged:(i)=>setState((){
            final running=clock.isAnimating;
            index=i!;
            clock.reset();
            if(running)play();
          })),
        AnimatedBuilder(animation:clock,builder:(c,_){
          final t=clock.value;
          final phase=t<.1||t>.9?0:t<.55?1:2;
          return Column(children:[
            Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:AspectRatio(aspectRatio:1.7,
              child:ClipRRect(borderRadius:BorderRadius.circular(20),child:CustomPaint(painter:ExercisePose(index,t)))))),
            Row(children:[
              IconButton(tooltip:clock.isAnimating?'一時停止':'再生',onPressed:()=>setState((){
                if(clock.isAnimating){clock.stop();}else{play();}
              }),icon:Icon(clock.isAnimating?Icons.pause:Icons.play_arrow)),
              Expanded(child:Slider(value:t,onChanged:(v)=>setState((){clock.stop();clock.value=v;}))),
              ChoiceChip(label:const Text('0.5倍'),selected:slow,onSelected:(v)=>setState((){slow=v;if(clock.isAnimating)play();})),
            ]),
            for(final (i,line) in [m.$2,m.$3,m.$4].indexed)ListTile(
              selected:phase==i,selectedTileColor:const Color(0xffe6f3ec),leading:Text('${i+1}'),title:Text(line)),
          ]);
        }),
        const Divider(),
        Text('今日の予定　${widget.plan.exercise}'),
        const SizedBox(height:12),
        const Text('動きの確認用です。再生速度や繰り返し回数に合わせる必要はありません。息を止めず、痛みやめまいがあれば中止しましょう。'),
      ])));
  }
}

// Side view. Keep hands and support points fixed and solve elbows and knees
// as two segments instead of stretching a single flat figure.
class ExercisePose extends CustomPainter{
  final int index;
  final double time;
  const ExercisePose(this.index,this.time);
  Offset joint(Offset a,Offset b,double length,double sign){
    final d=b-a;
    return (a+b)/2+Offset(-d.dy,d.dx)*(sign*sqrt(max(0.0,length*length-d.distanceSquared/4))/d.distance);
  }
  @override
  void paint(Canvas c,Size size){
    c.save();
    c.scale(size.width/340,size.height/200);
    c.clipRect(const Rect.fromLTWH(0,0,340,200));
    const skin=Color(0xffe49a6e),shadow=Color(0xffad674b),navy=Color(0xff293c54),dark=Color(0xff1b293e),teal=Color(0xff147b73),white=Color(0xfffff9ec);
    void bar(Offset a,Offset b,double width,Color color)=>c.drawLine(a,b,Paint()..strokeCap=StrokeCap.round..strokeWidth=width..color=color);
    void dot(Offset a,double r,Color color)=>c.drawCircle(a,r,Paint()..color=color);
    c.drawColor(const Color(0xfff7f2e8),BlendMode.src);
    dot(const Offset(163,105),94,const Color(0xffe8eee3));
    c.drawRect(const Rect.fromLTWH(0,180,340,20),Paint()..color=const Color(0xffdec9aa));
    c.drawOval(const Rect.fromLTWH(60,177,215,9),Paint()..color=const Color(0x323c2822));
    final wave=sin(2*pi*time),u=(1-cos(2*pi*time))/2;
    final wall=index==0,floor=index==1||index==2,sit=index>=5&&index<=8;
    if(wall)bar(const Offset(256,0),const Offset(256,180),12,const Color(0xffa9b8ac));
    if(floor)bar(const Offset(20,180),const Offset(320,180),5,const Color(0xff85afa8));
    if(index==3||sit){
      const wood=Color(0xff916044);
      bar(const Offset(98,75),const Offset(98,177),6,wood);
      bar(const Offset(151,127),const Offset(151,177),6,wood);
      bar(const Offset(94,127),const Offset(157,127),9,wood);
      bar(const Offset(98,76),const Offset(98,94),10,wood);
    }
    Offset hip,shoulder,ankle;
    if(floor){
      final pivot=index==1?const Offset(116,170):const Offset(47,161);
      final angle=(index==1?0.59:.39)-u*(index==1?0.33:.25);
      final axis=Offset(cos(angle),-sin(angle));
      shoulder=pivot+axis*(index==1?119:185);
      hip=shoulder-axis*67;
      ankle=index==1?const Offset(68,151):pivot;
    }else if(wall){
      ankle=const Offset(136,169);
      final angle=.29+.29*u,axis=Offset(sin(angle),-cos(angle));
      hip=ankle+axis*81;
      shoulder=hip+axis*49;
    }else{
      ankle=const Offset(172,170);
      hip=sit?const Offset(128,113):index==9?const Offset(172,87):Offset(169-41*u,87+26*u);
      final lean=sit||index==9?0.04:.07+.40*u;
      shoulder=hip+Offset(sin(lean),-cos(lean))*49;
    }
    void leg(bool back){
      final shift=Offset(back?(floor?-5:7):0,0);
      final swing=wave*(back?-1:1);
      final rise=index==9?max(0.0,swing)*21:index==5&&!back?u*16:0.0;
      final heel=index==6?u*8:0.0;
      final foot=ankle+shift+Offset(rise*.26,-rise-heel);
      final knee=floor?(index==1?const Offset(116,170)+shift:(foot+hip)/2):
        wall?(hip+foot)/2:sit?Offset(172+shift.dx,113-rise-heel*.6):joint(hip,foot,42,-1);
      final color=back?dark:navy;
      bar(hip,knee,16,color);
      bar(knee,foot,11,color);
      bar(hip,Offset.lerp(hip,knee,.61)!,20,back?dark:const Color(0xff3b526e));
      final toe=foot+(floor?Offset(index==1?-5:4,index==1?16:12):Offset(16,5+heel));
      bar(foot,toe,10,white);
      bar(foot+Offset(floor?-5:-3,floor?0:7),toe+Offset(floor?-5:1,floor?1:2),3,teal);
    }
    void arm(bool back){
      final a=shoulder+Offset(back?4:0,0),s=wave*(back?-1:1);
      Offset hand,elbow;
      if(floor||wall){
        hand=wall?const Offset(245,57):Offset(index==1?218:222,173);
        elbow=joint(a,hand,floor?39:36,1);
      }else if(index==3||index==4){
        elbow=a+const Offset(30,1);
        hand=elbow+const Offset(29,1);
      }else if(index==7||index==8||index==9){
        final angle=index==7?-.65*u:.75*s;
        elbow=a+Offset(sin(angle),cos(angle))*30;
        hand=elbow+Offset(cos(angle),-sin(angle))*27;
      }else{
        elbow=a+const Offset(4,28);
        hand=Offset(155,103-riseForArm(back));
      }
      final color=back?shadow:skin;
      bar(a,elbow,10,color);
      bar(elbow,hand,8,color);
      bar(a,Offset.lerp(a,elbow,.48)!,15,back?const Color(0xff14554d):const Color(0xff29978a));
      bar(hand,hand+(wall?const Offset(0,-10):const Offset(8,0)),8,color);
    }
    leg(true);arm(true);leg(false);
    final up=(shoulder-hip)/(shoulder-hip).distance,forward=Offset(-up.dy,up.dx);
    bar(hip+up*7,shoulder,26,teal);
    bar(hip+up*9-forward*10,shoulder-forward*10,3,const Color(0xff459e92));
    final head=shoulder+up*23+forward*4;
    bar(shoulder+up*6,head,11,skin);
    dot(head,12,skin);
    dot(head+forward*11-up*2,2.2,skin);
    dot(head+up*5-forward*3,10.6,dark);
    bar(head+up*10,head+up*9+forward*9,6,dark);
    dot(head-forward*3,3,skin);
    dot(head+forward*8+up,1.3,dark);
    arm(false);
    c.restore();
  }
  double riseForArm(bool back)=>index==5&&!back?8*(1-cos(2*pi*time)):0;
  @override
  bool shouldRepaint(ExercisePose old)=>old.index!=index||old.time!=time;
}
