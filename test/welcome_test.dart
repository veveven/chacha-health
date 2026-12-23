import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/main.dart';


void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('pet, weight, sleep and steps are visible without scrolling',(t)async{
    t.view.physicalSize=const Size(320,640);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(Health(<String,RowData>{'profile':{}},(k,v)async{}));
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
