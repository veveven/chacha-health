import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:chacha_health/tip_feed.dart';

void main(){
  final raw=File('assets/tips.json').readAsStringSync();
  final book=parseBook(raw);
  test('season boundaries and rotation',(){
    expect(book.values.expand((v)=>v).toSet().length,greaterThanOrEqualTo(64));
    for(int m=1;m<=12;m++){
      final key=m<3||m==12?'winter':m<6?'spring':m<9?'summer':'autumn';
      final tips=dailyTips(book,DateTime(2026,m));
      expect(tips.toSet(),{...book[key]!,...book['all']!});
      expect(tips.first,isNot(dailyTips(book,DateTime(2026,m,2)).first));
    }
  });
  test('one successful refresh per day, bad payload retains last good copy',()async{
    int requests=0,writes=0;
    final feed=TipFeed({},(d,s)async{writes++;},download:()async=>++requests==1?raw:'{}');
    await feed.refresh('2026-12-01');
    await feed.refresh('2026-12-01');
    expect(requests,1);
    await feed.refresh('2026-12-02');
    expect(requests,2);
    expect(writes,1);
    expect(feed.checked,'2026-12-01');
    expect(feed.book,book);
    expect(feed.retry,isNotNull);
  });
  test('offline fallback',()async{
    final feed=TipFeed(book,(d,s)async{},download:()async=>throw const SocketException('offline'));
    await feed.refresh('2026-12-01');
    expect(feed.book,book);
    expect(feed.checked,isNull);
  });
}
