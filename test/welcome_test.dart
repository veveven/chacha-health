import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/main.dart';
import 'package:chacha_health/voice.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('voice varies by life stage and respects pauses',()async{
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final clips=<int>[];
    messenger.setMockMethodCallHandler(DogVoice.channel,(call)async{
      clips.add(call.arguments as int);
      return null;
    });
    addTearDown(()=>messenger.setMockMethodCallHandler(DogVoice.channel,null));
    for(int i=0;i<3;i++){
      final voice=DogVoice();
      final start=DateTime(2026);
      await voice.respond('pat',i,start);
      await voice.respond('pat',i,start.add(const Duration(seconds:3)));
      await voice.respond('walk',i,start.add(const Duration(seconds:4)));
      await voice.respond('play',i,start.add(const Duration(seconds:5)));
      await voice.respond('rough',i,start.add(const Duration(seconds:40)));
    }
    expect(clips,[0,1,2,3,4,5]);
  });
  testWidgets('pet, weight, sleep and steps are visible without scrolling',(t)async{
    t.view.physicalSize=const Size(320,640);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(Health(<String,RowData>{'profile':{'dogVoice':false}},(k,v)async{}));
    await t.pump();
    final dog=find.byWidgetPredicate((w)=>w is Semantics&&w.properties.label=='茶々をなでる。長押しでお昼寝');
    for(final f in [dog,find.text('＋ 記録する'),find.text('睡眠').first,find.text('歩数').first]){
      expect(t.getBottomRight(f).dy,lessThan(560));
    }
    await t.tap(dog);
    await t.pump();
    await t.tap(find.text('＋ 記録する'));
    await t.pump();
    await t.pump(const Duration(milliseconds:400));
    expect(find.byType(TextFormField),findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
