import 'benefits.dart';
import 'program.dart' show mealPeriods;
import 'package:flutter/services.dart';
const habitStore=MethodChannel('chacha/habits');
const periods=['朝','昼','晩','いつでも'];
int habitLimit(Map profile)=>premiumAccess(profile)?12:profile['adSlot']==true?6:5;
String periodOf(Map p,String id)=>mealPeriods[id]??p['periods']?[id]??'いつでも';
bool sameHabit(Map<String,String> items,Map p,String? id,String name,String period)=>
  items.entries.any((e)=>e.key!=id&&e.value.trim()==name.trim()&&periodOf(p,e.key)==period);

const worldTips=[
  '英国のNHSでは冷凍野菜も野菜の一皿に数えるよ。忙しい朝は冷凍ブロッコリーを使ってみよう。',
  '米国のCDCでは、起きる時刻と寝る時刻を毎日そろえることを勧めているよ。明日の起床時間を決めてみよう。',
  'カナダの食事ガイドには「誰かと食べる」という提案があるよ。今度のお昼は誰を誘おうか？',
  'WHOが挙げる身体活動には遊びも入っているよ。公園で家族とボールを追うのもいいね。',
  '英国の「5 A Day」では、ひよこ豆やレンズ豆も数えられるよ。スープに加えてみる？',
  '米国のCDCでは、寝る30分以上前に電子機器をオフにすることを勧めているよ。夜の記録は少し早めに済ませよう。',
  'カナダの食事ガイドをヒントに、週に一度、誰かと一緒に食卓を囲む日を決めてみよう。',
  '英国のNHSは、果物の缶詰ならシロップ漬けよりも果汁や水に入ったものを勧めているよ。',
  '米国のCDCが勧める寝室は、静かで少し涼しく、くつろげる場所。今夜は音と室温を確認してみてね。',
  'WHOは自転車での移動も身体活動に挙げているよ。歩数に出なくても、体を動かした時間だよ。',
  '英国の「5 A Day」では豆を何種類食べても豆の分は1日1品分。違う野菜も組み合わせる工夫なんだね。',
  '米国のCDCは午後や夕方のカフェインを控えるよう勧めているよ。夕方の一杯は麦茶にしてみる？',
  '英国のNHSでは、生の野菜や果物なら80gが1品分の目安。国によって数え方が違うんだね。',
  'WHOが挙げる身体活動のひとつは歩くこと。今日は遠くまで行かず、近くをのんびり散歩するのもいいね。',
  '英国のNHSは、野菜の缶詰を選ぶとき、砂糖や塩が加えられていないものを勧めているよ。',
];


(int,int) recordedRate(Map journal, Iterable<String> dates, String id) {
  int done=0, tracked=0;
  for(final day in dates){
    final row=journal[day];
    if(row==null || !((row['targets'] as List?)?.contains(id)??row.containsKey(id)))continue;
    tracked++;
    if(row[id]==true)done++;
  }
  return (done,tracked);
}
