import 'package:chacha_health/lake.dart';
import 'package:chacha_health/puppy_sleep.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('sleeping puppy has an anchored forehead, ear base and muzzle',(){
    for(int i=0;i<=60;i++){
      for(final p in const [Offset(160,280),Offset(94,310),Offset(219,401),Offset(278,220)]){
        expect((puppyMotion(p,i/100)-p).distance,lessThan(.001));
      }
    }
    const tip=Offset(52,269);
    expect((puppyMotion(tip,.12)-tip).distance,greaterThan(10));
    expect(puppyMotion(tip,.52),tip);
    for(final eye in const [Offset(163,363),Offset(257,330)]){
      expect((puppyMotion(eye,.31)-eye).distance,inInclusiveRange(2.0,3.5));
      expect(puppyMotion(eye,.52),eye);
    }
  });
  testWidgets('puppy sleep reaction, settling and waking', (tester) async {
    int wakes=0;
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:SizedBox(width:340,
      child:Lake(style:2,done:0,sleeping:true,puppy:true,care:(key){if(key=='wake')wakes++;})))));
    final dog=find.byType(PuppySleep);
    await tester.runAsync(()async{await precacheImage(const AssetImage("assets/puppy.webp"),tester.element(dog));});
    await tester.pump();
    expect(dog,findsOneWidget);
    await tester.tap(dog);
    await tester.pump();
    await tester.pump(const Duration(milliseconds:120));
    expect(tester.widget<PuppySleep>(dog).seconds,lessThan(.5));
    await tester.pump(const Duration(milliseconds:500));
    expect(tester.widget<PuppySleep>(dog).seconds,greaterThan(.5));
    for(int i=0;i<4;i++){
      await tester.tap(dog);
      await tester.pump(const Duration(milliseconds:100));
    }
    expect(wakes,1);
    await tester.pumpWidget(const SizedBox());
  });
}
