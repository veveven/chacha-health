import 'package:chacha_health/motion.dart';
import 'package:chacha_health/ink.dart';
import 'package:chacha_health/coat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/lake.dart';
import 'package:chacha_health/walk.dart';
import 'package:chacha_health/threshold.dart';
import 'package:chacha_health/outfit.dart';

void main(){
  testWidgets('render fitting and doorway reference frames',(t)async{
    t.view.physicalSize=const Size(1020,1208);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    const key=ValueKey('board');
    await t.pumpWidget(const MaterialApp(home:Scaffold(body:SizedBox())));
    final context=t.element(find.byType(Scaffold));
    await t.runAsync(()async{
      for(final name in ['hall','pet','puppy','place-1','charm1','charm2','charm3','nest1','nest2']){
        await precacheImage(AssetImage('assets/$name.webp'),context);
      }
    });
    Future<void> render(String name,List<Widget> widgets)async{
      await t.pumpWidget(MaterialApp(home:Scaffold(body:RepaintBoundary(key:key,child:ColoredBox(
        color:const Color(0xffebe4d6),child:Wrap(children:widgets))))));
      await t.pump();
      await t.pump(const Duration(milliseconds:100));
      await expectLater(find.byKey(key),matchesGoldenFile('boards/$name.png'));
    }
    await render('ink',[const ColoredBox(color:Colors.black,child:SizedBox(width:1020,height:380,child:Center(child:InkWord(width:600))))]);
    for(int k=0;k<6;k++)await render('move$k',[for(int j=0;j<18;j++)SizedBox(width:340,height:200,child:CustomPaint(painter:ExercisePose(k<3?2:3,((k%3)*18+j)/54)))]);
    for(int k=0;k<2;k++)await render('poses$k',[for(int i=5*k;i<5*k+5;i++)for(final t in [0.0,.25,.5])SizedBox(width:340,height:200,child:CustomPaint(painter:ExercisePose(i,t)))]);
    await render('sheets',[
      for(final name in ['pet','puppy','meal','puppy-meal'])
        SizedBox(width:510,height:510,child:coat('assets/$name.webp',senior:false))
    ]);
    await render('outfit',[
      for(final pup in [true,false])
        for(int i=1;i<=3;i++)SizedBox(width:340,child:Lake(puppy:pup,outfit:const Outfit(),style:i,done:0)),
      for(final pup in [true,false])
        for(int i=1;i<=2;i++)SizedBox(width:510,height:264,child:Center(child:SizedBox(width:400,height:264,child:WalkFrame(0,1.84,i==2?3:1,const ColoredBox(color:Color(0xffece3d5)),outfit:const Outfit(),puppy:pup)))),
      for(final pup in [true,false])
        for(int i=1;i<=2;i++)SizedBox(width:255,child:Lake(sleeping:true,puppy:pup,outfit:Outfit(i),style:3,done:0)),
    ]);
    Widget crop(Widget view,double width,double height,double zoom)=>SizedBox(
      width:width,height:height,child:ClipRect(child:OverflowBox(
        minWidth:zoom,maxWidth:zoom,minHeight:zoom*.66,maxHeight:zoom*.66,
        child:Center(child:view))));
    await render('collection',[
      for(final pup in [true,false])
        for(int i=1;i<=3;i++)crop(Lake(puppy:pup,outfit:const Outfit(),style:i,done:0),340,276,460),
      for(final pup in [true,false])
        for(int i=1;i<=2;i++)SizedBox(width:510,height:190,child:ClipRect(child:FittedBox(fit:BoxFit.cover,
          alignment:const Alignment(0,.72),child:SizedBox(width:400,height:264,child:WalkFrame(0,1.84,i==2?3:1,const ColoredBox(color:Color(0xffebe4d6)),outfit:const Outfit(),puppy:pup))))),
      for(final pup in [true,false])
        for(int i=1;i<=2;i++)SizedBox(width:255,height:160,child:ClipRect(child:OverflowBox(
          alignment:Alignment.bottomCenter,minWidth:376,maxWidth:376,minHeight:228,maxHeight:228,
          child:Lake(sleeping:true,puppy:pup,outfit:Outfit(i),style:3,done:0)))),
    ]);
    await render('hallway',[for(final t in [2.0,4.0,6.8,8.4,9.6,11.5])
      SizedBox(width:340,height:604,child:ThresholdScene(t,false))]);
    await t.pumpWidget(const SizedBox());
  },skip:!const bool.fromEnvironment('RENDER_ATELIER'));
}
