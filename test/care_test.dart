import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/care.dart';
void main(){
 final start=DateTime(2026,1,1,6);
 test('recovery thresholds',(){expect(List.generate(12,(i)=>recoveryGoal(i+1)),[1,2,3,3,3,4,4,4,6,6,6,6]);});
 Care later(Care c,int hours)=>Care({'care':c.v},start.add(Duration(hours:hours)));
 test('walk resets toilet but does not clean up',(){
  final dog=Care({},start);
  final before=later(dog,7);
  before.act('walk',start);
  expect(later(before,8).dirty,false);
  final after=later(dog,8);
  expect(after.dirty,true);
  after.act('walk',start);
  expect(after.dirty,true);
  after.act('clean',start);
  expect(after.dirty,false);
 });
 test('night, interrupted sleep and nap',(){
  final dog=Care({},start);
  final night=DateTime(2026,1,1,22);
  expect(dog.asleep(start),false);
  expect(dog.asleep(night),true);
  dog.act('wake',night);
  expect(dog.asleep(night),false);
  expect(dog.asleep(night.add(const Duration(minutes:6))),true);
  expect(dog.asleep(DateTime(2026,1,2,6)),true);
 });
 test('recovery spans days without duplicates',(){
  final dog=later(Care({},start),32);
  expect(dog.locked,true);
  final journal=<String,Data>{'01':{'a':true}};
  int run()=>dog.recovery(journal,journal.keys.last,['a','b','c','d','e','f','g','h','i']);
  expect(run(),0);
  journal['01']!['b']=true;
  expect(run(),1);expect(run(),1);
  for(final d in ['02','03']){journal[d]={'a':true,'b':true};}
  expect(run(),5);
  journal['04']={'a':true};expect(run(),6);
  expect(dog.locked,false);
 });
 test('rewards persist',(){
  final dog=Care({},start)..reward('bone')..reward('bed')..reward('jerky');
  expect(dog.n('bone'),0);
  final next=later(dog,1)..reward('bone');
  expect(next.n('bone'),1);expect(next.bed,true);expect(next.n('jerky'),1);
 });
}
