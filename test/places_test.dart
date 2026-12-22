import 'package:chacha_health/places.dart';
import 'package:chacha_health/meal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
void main(){
 test('room by default, unlocked places only',(){
   expect(currentPlace(null,30),-1);
   for(final k in [0,5,15,30]){
     expect(currentPlace(k,requiredStamps[k]!),k);
     expect(currentPlace(k,requiredStamps[k]!-1),-1);
   }
 });
 testWidgets('meals and scenes at phone width',(t)async{
   for(final id in places.keys){
     await t.pumpWidget(MaterialApp(home:PlaceView(id)));
     await t.pump();
     expect(t.takeException(),isNull);
   }
   for(final kind in ['food','bone','jerky']){
     await t.pumpWidget(MaterialApp(home:Scaffold(body:SizedBox.square(dimension:155,child:Meal(kind,key:ValueKey(kind))))));
     await t.pump(const Duration(milliseconds:800));
     await t.pump(const Duration(milliseconds:2700));
     expect(find.text('満足♡'),findsOneWidget);
     expect(t.takeException(),isNull);
   }
 });
}
