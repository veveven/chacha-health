import 'package:chacha_health/journey.dart';
import 'package:chacha_health/care.dart';
import 'package:chacha_health/life.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final start=DateTime(2026,1,1,6);
  test('absence produces hunger and loneliness without fear',(){
    final dog=Care({'care':Care({},start).v},start.add(const Duration(hours:12)));
    expect(dog.loneliness,100);
    expect(dog.hunger,100);
    expect(dog.line(start),contains('さみし'));
    dog.act('stay',start);
    expect(dog.lonely,false);
    expect(dog.hunger,100);
    dog.act('food',start);
    expect(dog.hunger,0);
  });
  test('mixed snacks have a rolling four hour window and free recovery',(){
    final dog=Care({},start)..reward('jerky')..reward('jerky')..reward('bone')..reward('bone');
    final l=Life({},'2026-01-01');
    for(final item in ['bone','jerky','jerky']){
      dog.act(item,start);
      l.snack(dog.recent(start).length);
    }
    expect(l.sick,true);
    expect(l.gone,false);
    expect(dog.recent(start.add(const Duration(hours:4))),isEmpty);
    l.treat();
    expect(l.sick,false);
  });
  test('two activities, one stamp per day, no streak loss',(){
    final trip=Journey('2026-02-01',{}, {'weight':70,'sleep':8},1,0,8000);
    expect(trip.ready,true);
    final p={'journey':trip.collect};
    expect(Journey(trip.today,p,{'sleep':7},1,8000,8000).ready,false);
    final later=Journey('2026-03-02',p,{},1,8000,8000);
    expect(later.unlocked,1);
    expect(later.collect.length,2);
    expect(Journey(trip.today,{}, {'weight':70,'sleep':8},0,0,8000).ready,false);
  });
}
