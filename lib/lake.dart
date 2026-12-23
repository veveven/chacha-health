import 'coat.dart';
import 'puppy_sleep.dart';
import 'places.dart';
import 'meal.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

const green = Color(0xff115837);

class Lake extends StatefulWidget {
  final Widget? stats;
  final int style, done;
  final bool sleeping,locked,bed;
  final ValueChanged<String>? care;
  final int place;
  final String? meal;
  final bool puppy,senior,sick,afraid,lonely;
  final bool premium,luxury;
  const Lake({this.lonely=false,this.senior=false,this.sick=false,this.afraid=false,this.premium=false,this.luxury=false,this.puppy=false,this.place=-1,this.meal,this.sleeping=false,this.locked=false,this.bed=false,this.care,super.key, this.stats, required this.style, required this.done});
  @override
  State<Lake> createState() => _Lake();
}

class _Lake extends State<Lake> with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  )..repeat();
  double start = -100, last = -100;
  int taps = 0, action = 0;
  double get time => (clock.lastElapsedDuration?.inMilliseconds ?? 0) / 1000;
  void play(int a) {
    start = time;
    action = a;
  }

  void ball(){
    if(widget.sick)return;
    if(widget.sleeping){touch();return;}
    widget.care?.call('play');
    play(widget.locked?2:3);
  }
  double caress = -100;
  bool napping = false;
  void touch() {
    if(widget.afraid&&!widget.sleeping){play(2);widget.care?.call('rough');return;}
    if (widget.puppy && (widget.sleeping || napping)) {
      caress = time;
      if (!widget.sleeping) return;
    }
    if(widget.sleeping){
      taps=time-last<2?taps+1:1;
      last=time;
      play(5);
      if(taps>=5){taps=0;play(2);widget.care?.call('wake');}
      return;
    }

    taps = time - last < .9 ? taps + 1 : 1;
    last = time;
    play(widget.locked||taps>=3?2:1);
    if(taps>=3){taps=0;widget.care?.call('rough');}
  }

  @override
  void didUpdateWidget(Lake old) {
    super.didUpdateWidget(old);
    if(widget.sick!=old.sick||widget.senior!=old.senior||widget.afraid!=old.afraid){action=0;start=-100;taps=0;}
    if (!widget.locked && widget.done > old.done) play(1);
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final night = DateTime.now().hour >= 22 || DateTime.now().hour < 6;
    final wide = widget.stats == null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: PlaceView(widget.place,night:night),
          ),
          if (!wide)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xffe1f5e4),
                      Color(0xf5e1f5e4),
                      Color(0x00ffffff),
                    ],
                    stops: [0, .36, .7],
                  ),
                ),
              ),
            ),
          Row(
            children: [
              if (!wide)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 15, 0, 14),
                    child: widget.stats,
                  ),
                ),
              Expanded(
                child: Semantics(
                  label: '茶々をなでる。長押しでお昼寝',
                  button: true,
                  child: IgnorePointer(ignoring:widget.meal!=null,child:GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: touch,
                    onDoubleTap: widget.premium && !widget.afraid && !widget.sick && !widget.senior && !widget.sleeping && !widget.locked && !napping
                      ? ()=>play(6) : null,
                    onLongPress: widget.sleeping||widget.locked||widget.afraid||widget.sick?touch:() => play(4),
                    onHorizontalDragEnd: (_) => ball(),
                    child: widget.meal!=null?AspectRatio(aspectRatio:wide?1.65:1,child:Meal(widget.meal!,puppy:widget.puppy,senior:widget.senior,sick:widget.sick,afraid:widget.afraid)):AspectRatio(
                      aspectRatio: wide ? 1.65 : 1,
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: clock,
                          builder: (_, child) {
                            final t = time, dt = t - start, p = t % 36;
                            int f = 4;
                            double dx = 0, dy = 0;
                            bool mirror = false;
                            String note = '';
                            if(widget.afraid&&!widget.sleeping){
                              f=11;
                              dx=.065+.006*math.sin(t*31);
                              dy=.015+.004*math.sin(t*22);
                              note=dt<2?'こわい…':'…';
                            }else if(widget.sick){
                              f=widget.sleeping||t%11>3?9:8;
                              dy=.018+.009*math.sin(t*3.6);
                              note=dt<2?'つらい…':'はぁ…';
                            }else if(widget.sleeping){
                              f=9;
                              dy=widget.puppy ? 0 : .006*math.sin(t*2);
                              note=action==5&&dt<1?'ぴくっ':'Zzz';
                            }else if (action == 2 && dt < 3) {
                              f = dt < 1 ? 10 : 11;
                              note = dt < 1 ? 'むっ！' : 'ぷいっ';
                            } else if(widget.lonely&&dt>2){
                              f=t%8<5?8:10;
                              dy=.01*math.sin(t*1.6);
                              note='さみしいな…';
                            } else if(widget.locked){
                              f=11;
                            } else if(widget.senior){
                              final u=t%26;
                              if(dt<3&&action==1){
                                f=5;note='ふぅ…';
                              }else if(action==4&&dt<8||u>18){
                                f=9;note='Zzz';
                              }else if(u<7){
                                f=8;
                              }else if(u<15){
                                final a=(u-7)/8;
                                f=(a*20).floor()%4;
                                dx=.07*math.cos(a*math.pi*2);
                                mirror=a>.5;
                                dy=-.005*math.sin(a*20*math.pi).abs();
                              }else{f=5;}
                            } else if (action == 6 && dt < 2.1) {
                              final phase=(dt%.7)/.7;
                              f=phase<.2?12:phase<.8?7:6;
                              mirror=dt>=.7&&dt<1.4;
                              dy=-.14*math.sin(math.pi*phase);
                              note='大好き！';
                            } else if (action == 1 && dt < 1.8) {
                              f = dt < .45
                                  ? 7
                                  : dt < 1.4
                                  ? 6
                                  : 5;
                              dy = dt < .45
                                  ? -.12 * math.sin(math.pi * dt / .45)
                                  : 0;
                              note = '♡';
                            } else if (action == 4 && dt < 8) {
                              f = dt < .6 ? 8 : 9;
                              note = 'Zzz';
                            } else if (action == 3 && dt < 5 ||
                                p >= 16 && p < 20 && dt > 5) {
                              final b = action == 3 && dt < 5 ? dt : p - 16;
                              f = b < .6
                                  ? 12
                                  : b < 1.1
                                  ? 13
                                  : b < 2.5
                                  ? 14
                                  : 15;
                              dy = f == 13
                                  ? -.12 * math.sin((b - .6) * math.pi * 2)
                                  : 0;
                            } else if (p >= 5 && p < 11) {
                              final a = (p - 5) / 6;
                              mirror = a > .5;
                              dx =
                                  (wide ? 0.2 : .085) *
                                  math.cos(2 * math.pi * a);
                              f = (a * 48).floor() % 4;
                              dy = -.013 * math.sin(48 * math.pi * a).abs();
                            } else if (p >= 24 && p < 27) {
                              f = p >= 24 && p < 25 ? 8 : 9;
                              note = 'Zzz';
                            } else if (t % 3.7 > 3.54) {
                              f = 5;
                            }
                            napping = f == 9;
                            final puppyRest = widget.puppy && napping;
                            final size = wide ? 0.79 : .83;
                            return Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                Align(
                                  alignment: Alignment(dx * 2, .76),
                                  child: Container(
                                    width: wide ? 130 : 90,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.rectangle,
                                      borderRadius: BorderRadius.all(
                                        Radius.elliptical(60, 8),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0x50352512),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if((widget.bed||widget.luxury) && f==9)
                                  Align(alignment:const Alignment(0,.8),child:FractionallySizedBox(
                                    widthFactor:wide ? 0.55 : 0.93,heightFactor:.32,
                                    child:DecoratedBox(decoration:BoxDecoration(
                                      color:widget.luxury?const Color(0xff9594df):const Color(0xffffe5ba),
                                      border:Border.all(color:widget.luxury?const Color(0xff3f477c):const Color(0xffb8734f),width:7),
                                      borderRadius:BorderRadius.circular(80),
                                      boxShadow:const [BoxShadow(color:Colors.black26,offset:Offset(0,4),blurRadius:4)],
                                    )),
                                  )),
                                FractionallySizedBox(
                                  heightFactor: size,
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: FractionalTranslation(
                                      translation: Offset(
                                        dx * (wide ? 1.9 : 1),
                                        .047 + dy,
                                      ),
                                      child: Transform.scale(
                                        alignment:Alignment.bottomCenter,
                                        scaleY:widget.sick?1+.025*math.sin(3.6*t):widget.senior ? .94+.012*math.sin(1.65*t):1,
                                        child: Transform.flip(
                                        flipX: mirror,
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: LayoutBuilder(
                                                builder: (_, box) => ClipRect(
                                                  child: Stack(fit:StackFit.expand,children:[
                                                    if(puppyRest)
                                                      PuppySleep(time-caress,
                                                        FractionallySizedBox(widthFactor:4,heightFactor:4,
                                                          alignment:const Alignment(-1/3,1/3),child:child))
                                                    else
                                                    OverflowBox(
                                                    alignment: Alignment(
                                                      (f % 4) * 2 / 3 - 1,
                                                      (f ~/ 4) * 2 / 3 - 1,
                                                    ),
                                                    minWidth: box.maxWidth * 4,
                                                    maxWidth: box.maxWidth * 4,
                                                    minHeight: box.maxWidth * 4,
                                                    maxHeight: box.maxWidth * 4,
                                                    child: child,
                                                    ),
                                                    if(!widget.puppy&&f==9&&action==5&&dt<.8)
                                                      Transform.translate(
                                                        offset:Offset(0,-box.maxWidth*.025*math.sin(dt*math.pi*5).abs()),
                                                        child:ClipPath(clipper:_Ear(),child:OverflowBox(
                                                          alignment:const Alignment(-1/3,1/3),
                                                          minWidth:box.maxWidth*4,maxWidth:box.maxWidth*4,
                                                          minHeight:box.maxWidth*4,maxHeight:box.maxWidth*4,
                                                          child:coat(widget.puppy?'assets/puppy.webp':'assets/pet.webp',senior:widget.senior,sick:widget.sick),
                                                        )),
                                                      ),
                                                  ]),
                                                ),
                                              ),
                                            ),
                                            if(!widget.puppy && f==9 && action==5 && dt<.9)
                                              Positioned.fill(child:CustomPaint(painter:_Blink(dt))),
                                            if (widget.style > 0 && f != 9)
                                              Align(
                                                alignment: widget.puppy?puppyTags[f]:tags[f],
                                                child: Icon(
                                                  widget.style==3?Icons.diamond:widget.style == 1
                                                      ? Icons.local_florist
                                                      : Icons.star_rounded,
                                                  color: widget.style==3?Colors.cyanAccent:widget.style == 1
                                                      ? Colors.pinkAccent
                                                      : Colors.amber,
                                                  size: wide ? 24 : 18,
                                                  shadows: const [
                                                    Shadow(
                                                      color: Colors.black45,
                                                      blurRadius: 3,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                )),
                                if (note.isNotEmpty)
                                  Positioned(
                                    right: 14,
                                    top: 7,
                                    child: Text(
                                      note,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontSize: 19,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black54,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                          child: coat(widget.puppy?'assets/puppy.webp':'assets/pet.webp',senior:widget.senior,sick:widget.sick),
                        ),
                      ),
                    ),
                  )),
                ),
              ),
            ],
          ),
          Positioned(
            right: 4,
            bottom: 0,
            child: IconButton.filledTonal(
              tooltip: 'ボールで遊ぶ',
              onPressed: widget.meal==null&&!widget.sick?ball:null,
              icon: const Icon(Icons.sports_tennis, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  static const puppyTags=[
    Alignment(-.24,.08),Alignment(-.24,.08),Alignment(-.24,.08),Alignment(-.24,.08),
    Alignment(0,.05),Alignment(0,.05),Alignment(0,.05),Alignment(-.28,-.16),
    Alignment(-.22,.35),Alignment.center,Alignment(0,.06),Alignment(.05,-.25),
    Alignment(-.2,.44),Alignment(-.1,-.25),Alignment(-.2,.33),Alignment(-.25,.33),
  ];
  static const tags = [
    Alignment(-.4, .04),
    Alignment(-.4, .04),
    Alignment(-.4, .04),
    Alignment(-.4, .04),
    Alignment(-.36, -.05),
    Alignment(-.36, -.05),
    Alignment(-.36, -.05),
    Alignment(-.38, -.26),
    Alignment(-.28, .27),
    Alignment(-.12, .38),
    Alignment(-.36, -.05),
    Alignment(.12, -.22),
    Alignment(-.25, .38),
    Alignment(-.38, -.34),
    Alignment(-.25, .12),
    Alignment(-.25, .28),
  ];
}

class Trend extends CustomPainter {
  final List<double?> values;
  Trend(this.values);
  @override
  void paint(Canvas c, Size s) {
    final valid = values.whereType<double>();
    if (valid.isEmpty) return;
    final lo = valid.reduce(math.min) - .5, hi = valid.reduce(math.max) + .5;
    final pen = Paint()
      ..strokeWidth = 1
      ..color = const Color(0xffdfebe3);
    for (int i = 0; i < 3; i++) {
      final y = s.height * i / 2;
      c.drawLine(Offset(40, y), Offset(s.width, y), pen);
      final label = TextPainter(
        text: TextSpan(
          text: (hi - (hi - lo) * i / 2).toStringAsFixed(1),
          style: const TextStyle(color: green, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(c, Offset(0, y - 7));
    }
    pen
      ..color = green
      ..strokeWidth = 2.4;
    Offset? previous;
    for (int i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) {
        previous = null;
        continue;
      }
      final pt = Offset(
        42 + (s.width - 46) * i / (values.length - 1),
        s.height * (hi - v) / (hi - lo),
      );
      if (previous != null) c.drawLine(previous, pt, pen);
      c.drawCircle(pt, values.length > 7 ? 2.5 : 4, pen);
      previous = pt;
    }
  }

  @override
  bool shouldRepaint(Trend old) => true;
}


class _Blink extends CustomPainter{
  final double t;
  _Blink(this.t);
  @override
  void paint(Canvas c, Size size){
    final a=math.sin(t*math.pi*4/.9).abs();
    c.scale(size.width/300,size.height/300);
    for(final eye in [const Offset(100,187),const Offset(135,179)]){
      c.save();
      c.translate(eye.dx,eye.dy);
      c.rotate(-.24);
      c.drawOval(Rect.fromCenter(center:Offset.zero,width:12,height:8*a),Paint()..color=const Color(0xff301a10));
      if(a>.55)c.drawCircle(const Offset(2,-1),1.3,Paint()..color=Colors.white);
      c.restore();
    }
  }
  @override
  bool shouldRepaint(_Blink old)=>t!=old.t;
}

class _Ear extends CustomClipper<Path>{
  @override
  Path getClip(Size s)=>Path()..addOval(Rect.fromLTWH(.15*s.width,.36*s.height,.16*s.width,.2*s.height));
  @override
  bool shouldReclip(_Ear old)=>false;
}
