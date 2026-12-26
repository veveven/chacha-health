import 'dart:io';
import 'dart:ui' as ui;
import 'package:chacha_health/main.dart' as app;
import 'package:chacha_health/kitchen.dart';
import 'package:chacha_health/program.dart';
import 'package:chacha_health/motion.dart';
import 'package:chacha_health/wellness.dart' show dayOffset;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  testWidgets('Japanese listing images use fictional local entries',(t)async{
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Future<void> font(String family,String path)async{
      final bytes=await File(path).readAsBytes();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
    late Uint8List icon;
    await t.runAsync(()async{
      await font('StoreJP','/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc');
      await font('MaterialIcons','${Platform.environment["FLUTTER_ROOT"]}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
      icon=await File('store/icon.png').readAsBytes();
    });
    const key=ValueKey('store');
    Future<void> capture(String name,Widget child,{bool banner=false})async{
      t.view.physicalSize=banner?const Size(1024,500):const Size(384,768);
      await t.pumpWidget(RepaintBoundary(key:key,child:child));
      await t.pump();
      await t.runAsync(()async{await Future<void>.delayed(const Duration(milliseconds:500));});
      await t.pump(const Duration(milliseconds:320));
      await t.pump(const Duration(milliseconds:200));
      final view=t.renderObject<RenderRepaintBoundary>(find.byKey(key));
      await t.runAsync(()async{
        final img=await view.toImage(pixelRatio:banner?1:3);
        final bytes=await img.toByteData(format:ui.ImageByteFormat.png);
        await File('store/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
        img.dispose();
      });
      await t.pumpWidget(const SizedBox());
    }
    final today=app.date(DateTime.now());
    final profile=<String,dynamic>{'years':36,'height':168,'initial':68,'goal':62,'autoFood':true,'autoMove':true,'coachMode':'おまかせダイエット','tipAuto':false};
    final journal=<String,app.RowData>{'profile':profile,for(int i=0;i<18;i++)dayOffset(today,i):{'steps':6230+i*59,'sleep':7.5,'weight':(658+i+(i%3)*3)/10,'_meal0':true}};
    final plan=DailyProgram(profile,journal,today);
    Widget wrap(Widget home)=>MaterialApp(debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'StoreJP',colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff17624b)),scaffoldBackgroundColor:const Color(0xfff6f6ef)),home:home);
    await capture('feature',wrap(ColoredBox(color:const Color(0xff123f35),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
      ClipOval(child:Image.memory(icon,width:292,height:292)),const SizedBox(width:48),
      const DefaultTextStyle(style:TextStyle(fontFamily:'StoreJP',color:Colors.white,fontSize:44,height:1.45),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Chacha Health',style:TextStyle(fontSize:29,color:Color(0xff98edd0))),SizedBox(height:16),
        Text('茶々と続ける、\n毎日の健康記録。'),
        SizedBox(height:18),Text('体重  ・  習慣  ・  週間献立',style:TextStyle(fontSize:24,color:Color(0xffffdfae))),
      ])),
    ]))),banner:true);
    await capture('home',app.Health(journal,(k,v)async{}));
    await capture('meals',wrap(Kitchen(plan,(v)async=>true)));
    await capture('exercise',wrap(ExercisePlayer(plan)));
  },skip:!const bool.fromEnvironment('STORE_SHOTS'));
}
