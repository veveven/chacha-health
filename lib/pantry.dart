part of 'recipes.dart';

// Recipes share prep techniques. Keep ingredients and instructions together
// so both shopping and the recipe sheet use the same measures.
typedef Prep=(String,Map<String,num>,String);
const toppings=<Prep>[
 ('梅しそ',{'梅干し（種なし）':5,'大葉':2},'梅をたたき、細切りの大葉と混ぜる。'),
 ('のりごま',{'焼きのり':1,'すりごま':3},'のりを細かくちぎり、すりごまと合わせる。'),
 ('ねぎ生姜',{'小ねぎ':6,'おろし生姜':2.5},'小ねぎを小口切りにして生姜と混ぜる。'),
 ('おかか醤油',{'かつお節':2,'しょうゆ':2.5},'かつお節にしょうゆを吸わせる。'),
 ('トマトレモン',{'トマト':40,'レモン汁':5},'トマトを1cm角に切り、レモン汁で和える。'),
];
const mornings=<Prep>[
 ('ふんわり卵丼',{'卵':1,'油':2.5},'油を熱し、溶き卵を弱めの中火で混ぜながら約2分、完全に固めてご飯にのせる。'),
 ('納豆丼',{'納豆':45},'納豆を箸でよく練り、ご飯にのせる。'),
 ('厚揚げステーキ',{'厚揚げ':80},'厚揚げを1cm厚に切り、中火で両面各3分、中まで熱くなるまで焼く。'),
 ('ツナおにぎり',{'ツナ水煮（汁切り）':50},'汁を切ったツナをご飯に混ぜ、ラップで小さめに握り、器に並べる。'),
 ('しらす冷ややっこ',{'絹豆腐':80,'釜揚げしらす':15},'冷ややっこ用豆腐の水気を切り、しらすをのせる。'),
 ('蒸し鶏茶漬け',{'市販の蒸し鶏':60,'水':120},'加熱済みの蒸し鶏を細く裂いてご飯にのせ、沸かした湯を注ぐ。'),
 ('鮭の混ぜご飯',{'焼き鮭ほぐし身':35},'温かいご飯に加熱済みの鮭をほぐして混ぜる。'),
];
const proteins=<Prep>[
 ('鶏むね肉',{'鶏むね肉':90},'1cm厚のそぎ切りにし、片面3分、返してふたをして弱火で約5分焼く。'),
 ('豚肉',{'豚薄切り肉':90},'4cm幅に切って重ならないよう広げ、両面を各2分ほど焼く。'),
 ('厚揚げ',{'厚揚げ':100},'キッチンペーパーで油を押さえ、1cm厚に切って両面を各3分焼く。'),
 ('鮭',{'生鮭':80},'骨を取り、水気を拭いて皮から4分焼き、返してふたをして弱火で5分焼く。'),
 ('牛肉',{'牛赤身薄切り肉':90},'大きければ4cm幅に切り、広げて両面を各2分ほど焼く。'),
 ('鶏もも肉',{'鶏もも肉':90},'厚みを1.5cmに開いて皮から4分焼き、返してふたをして弱火で約6分焼く。'),
 ('たら',{'生たら':90},'骨を取り、水気を拭いて両面各4分ほど、崩さないよう焼く。'),
 ('えび',{'むきえび':90},'背わたを除き水気を拭いて、両面を各2〜3分、中心まで火が通るよう焼く。'),
 ('ぶり',{'ぶり':80},'水気を拭き、両面を各4分焼いたらふたをして弱火でさらに2分焼く。'),
 ('豚ひき肉',{'豚ひき肉':90},'菜箸で細かくほぐしながら中火で約6分、全体に火が通るまで炒める。'),
];
const lunchStyles=<Prep>[
 ('キーマ風カレー',{'玉ねぎ':50,'カレー粉':2,'トマト':80,'水':60},'粗くほぐし、みじん切りの玉ねぎとカレー粉を加え約3分炒める。角切りのトマトと水を加え約6分煮てご飯にかける。'),
 ('卵とじ丼',{'卵':1,'玉ねぎ':40,'しょうゆ':5,'みりん':5,'水':60},'薄切りの玉ねぎと水、しょうゆ、みりんを加え3分煮る。溶き卵を回し入れ、ふたをして弱火で約3分、卵が固まったらご飯にのせる。'),
 ('和風きのこパスタ',{'しめじ':50,'しょうゆ':5,'バター':4,'スパゲッティ（乾麺）':80},'石づきを除いてほぐしたしめじを加え4分炒める。ゆでた麺を加えバターとしょうゆで和える。'),
 ('ごまだれうどん',{'すりごま':6,'酢':5,'しょうゆ':5,'ゆでうどん':200},'すりごまと酢、しょうゆを混ぜる。水気を切ったうどんに具をのせ、たれをかける。'),
 ('甘辛ねぎ丼',{'長ねぎ':40,'みりん':10,'しょうゆ':5},'斜め薄切りのねぎを加えて3分炒め、しょうゆとみりんを加えて2分煮絡め、ご飯にのせる。'),
 ('トマトリゾット',{'トマト':100,'水':100,'粉チーズ':5},'角切りのトマトと水を加え、沸いたらご飯を入れ弱火で5分煮る。粉チーズを振る。'),
 ('青のり焼きそば',{'キャベツ':60,'青のり':0.5,'しょうゆ':5,'蒸し中華麺':150,'水':30},'ざく切りのキャベツを3分炒め、麺と水を加え表示どおり加熱する。しょうゆを絡め、青のりを散らす。'),
];
const eveningStyles=<Prep>[
 ('おろしポン酢仕立て',{'大根':60,'しょうゆ':5,'酢':5},'大根をすりおろし軽く絞ってのせ、しょうゆと酢を合わせてかける。'),
 ('ごまみそ焼き',{'みそ':6,'すりごま':3,'みりん':10},'みそ、すりごま、みりんを混ぜ、弱火で2分ほど焦がさず絡める。'),
 ('きのこあんかけ',{'しめじ':50,'水':80,'片栗粉':3,'しょうゆ':5},'具を取り出す。ほぐしたしめじと水の半量、しょうゆを4分煮る。残りの水で溶いた片栗粉を混ぜて1分沸かし、具にかける。'),
 ('梅だれ和え',{'梅干し（種なし）':6,'大葉':2,'酢':5},'たたいた梅と酢で和え、細切りにした大葉を散らす。'),
 ('トマトチーズ煮',{'トマト':100,'ピザ用チーズ':15},'角切りのトマトを加えて約5分煮込み、チーズをのせふたをして溶けるまで加熱する。'),
 ('ねぎレモン炒め',{'長ねぎ':40,'レモン汁':5,'塩':0.5},'粗みじんにしたねぎを加えて3分炒め、塩を振り、火を止めてレモン汁を加える。'),
 ('和風カレー煮',{'玉ねぎ':50,'カレー粉':1,'しょうゆ':5,'水':80},'薄切りの玉ねぎと水、カレー粉、しょうゆを入れて中火で約6分、玉ねぎがやわらかくなるまで煮る。'),
 ('甘酢炒め',{'パプリカ':50,'酢':10,'砂糖':3,'しょうゆ':5},'パプリカの細切りを加え3分炒め、酢、砂糖、しょうゆを加え2分ほど煮詰める。'),
];
Iterable<MainDish> combinations(List<Prep> food,List<Prep> styles,{bool breakfast=false})sync*{
  for(int j=0;j<styles.length;j++){
    for(int i=0;i<food.length;i++){
      final (name,ingredients,prep)=food[i];
      final (flavor,extra,finish)=styles[(j+i)%styles.length];
      final title=breakfast?'${flavor}の$name':'${name}の$flavor';
      yield MainDish(title,{...ingredients,if(!breakfast)'油':2.5,...extra},breakfast?
        '$prep $finish 仕上げに上から添える。':
        '野菜は先に洗って切る。フライパンに油を熱し、中火で${name}を調理する。$prep 中心75℃で1分以上を確認してから仕上げる。$finish');
    }
  }
}
const specialLunch=[
 MainDish('親子丼',{'鶏もも肉':80,'卵':1,'玉ねぎ':40,'みりん':10,'しょうゆ':5,'水':80},'水と調味料を煮立て、薄切り玉ねぎと1.5cm角の肉を弱めの中火で約10分煮る。中心75℃で1分以上を確認し、溶き卵を加えふたをして約3分、完全に固めてご飯にのせる。'),
 MainDish('豚しゃぶうどん',{'豚薄切り肉':90,'ゆでうどん':200,'すりごま':6,'しょうゆ':5,'酢':5},'別鍋の熱湯で豚肉を一枚ずつ広げてゆでる。中心まで十分加熱し、湯を切ってうどんに盛り、すりごま、しょうゆ、酢を混ぜてかける。'),
 MainDish('ツナと大葉のパスタ',{'ツナ水煮（汁切り）':60,'スパゲッティ（乾麺）':80,'大葉':3,'しょうゆ':5},'ツナの汁を切り、温かいパスタとしょうゆで和える。細切りの大葉を散らす。'),
 MainDish('しらすと梅の混ぜうどん',{'釜揚げしらす':35,'梅干し（種なし）':6,'ゆでうどん':200},'梅をたたいてゆでたうどんに和え、しらすを散らす。'),
 MainDish('納豆キムチ丼',{'納豆':45,'キムチ':40,'焼きのり':1},'納豆を練り、刻んだキムチと混ぜてご飯にのせ、ちぎったのりを散らす。'),
 MainDish('豆腐のそぼろ丼',{'木綿豆腐':150,'おろし生姜':2.5,'みりん':5,'しょうゆ':5},'水切りした豆腐を崩しながら中火で5分乾煎りし、生姜、みりん、しょうゆを加えて2分炒めご飯にのせる。'),
 MainDish('鮭と卵の炒飯',{'焼き鮭ほぐし身':35,'卵':1,'油':5,'小ねぎ':8},'油を熱して溶き卵を入れ、温かいご飯、鮭、小口切りのねぎを加える。中火で約4分炒め、卵を完全に固める。'),
 MainDish('鶏のチーズドリア',{'市販の蒸し鶏':80,'トマト':80,'ピザ用チーズ':20},'耐熱皿に温かいご飯を広げ、裂いた加熱済みの蒸し鶏、角切りのトマト、チーズを重ね、予熱した200℃のオーブンで約12分焼く。'),
];
const specialDinner=[
 MainDish('和風おろしハンバーグ',{'豚ひき肉':100,'片栗粉':3,'大根':60,'しょうゆ':5,'油':5,'水':40},'肉と片栗粉を練り厚さ1.5cmの小判形にする。油を熱し中火で両面を各3分焼き、水を加えふたをして弱火で約8分蒸す。中心75℃で1分以上を確認し、大根おろしとしょうゆを添える。'),
 MainDish('豆腐グラタン',{'木綿豆腐':150,'みそ':6,'ピザ用チーズ':20,'トマト':60},'水切りした豆腐をみそと混ぜ耐熱皿に入れる。薄切りトマトとチーズをのせ、予熱した200℃のオーブンで約15分焼く。'),
 MainDish('回鍋肉',{'豚薄切り肉':90,'キャベツ':80,'みそ':6,'砂糖':3,'ごま油':5,'酒':10},'ごま油を熱し、肉を中火で両面各2分焼く。ざく切りキャベツを加えて3分炒め、みそと砂糖と酒を混ぜて加え、2分炒める。'),
];
const finishes=<Prep>[
 ('温野菜',{},''),
 ('ごま油和え',{'ごま油':2.5},'ごま油で和える。'),
 ('みそだれ和え',{'みそ':3,'水':5},'みそを分量の湯で溶き、和える。'),
 ('レモン和え',{'レモン汁':5},'レモン汁を振る。'),
 ('おかか和え',{'かつお節':2},'かつお節をまぶす。'),
];
const fruits=['バナナ','りんご','みかん','キウイ','いちご','梨','オレンジ','ブルーベリー','パイナップル','桃','マンゴー','ぶどう'];
Dish snackFor(int n){
  final i=n%12,f=fruits[i];
  final g=[100,150,150,100,100,150,150,80,100,120,100,100][i];
  final (suffix,item,amount,step)=n<12?('ヨーグルト','無糖ヨーグルト',100,'器にヨーグルトを盛り、果物をのせる。'):
    n<24?('ミルクスムージー','牛乳',120,'小さく切り、牛乳と一緒にミキサーで約30秒混ぜ、すぐに飲む。'):
    ('ナッツ添え','無塩アーモンド',10,'アーモンドを粗く刻み、一口大にした果物に添える。');
  return Dish('${f}の$suffix',{f:g,item:amount},['果物を洗い、必要に応じて皮・種・芯を除いて量る。',step],'$f ${g}g ・ $item ${quantity(item,amount)}');
}
const noodles=['スパゲッティ（乾麺）','ゆでうどん','蒸し中華麺'];
final fishPattern=RegExp('魚|鮭|さば|あじ|ぶり|たら|しらす|ツナ|かじき|えび|かつお');
final cheapPattern=RegExp('卵|納豆|豆腐|厚揚げ|鶏むね|ひき肉|ツナ');
final allFoods=<String>{
  'ご飯','牛乳','無塩アーモンド','無糖ヨーグルト',...fruits,
  for(final list in rotation)for(final m in list)...m.items.keys,
  for(final v in veg)...[v.$1,v.$2],
  for(final f in finishes)...f.$2.keys,
}..remove('水');
const filters=['魚介類','卵類','乳製品','大豆製品','豚肉','鶏肉','牛肉'];
bool avoided(String key,Set<String> skip){
  if(skip.contains(key))return true;
  for(final category in skip){
    if(switch(category){
      '魚介類'=>fishPattern.hasMatch(key),
      '卵類'=>key.contains('卵'),
      '乳製品'=>RegExp('牛乳|チーズ|ヨーグルト|バター').hasMatch(key),
      '大豆製品'=>RegExp('納豆|豆腐|厚揚げ|みそ|しょうゆ').hasMatch(key),
      '豚肉'=>key.contains('豚'),
      '鶏肉'=>key.contains('鶏'),
      '牛肉'=>key.contains('牛')&&key.contains('肉'),
      'ご飯'=>key=='おにぎり',
      _=>key=='市販の$category',
    })return true;
  }
  return false;
}
const missing='条件に合う献立がありません';
Dish unavailable()=>Dish(missing,{},['「献立の設定」で除外する食材や時短の条件を見直してください。'],missing);
const fishChoices=['おまかせ','少なめ','多め','魚介なし'];
class MenuRules{
  final Map prefs;
  final bool plus;
  MenuRules(this.prefs,this.plus);
  String get fish=>prefs['fish']??fishChoices.first;
  late final skip=<String>{...List<String>.from(prefs['avoid']??[]),if(fish=='魚介なし')'魚介類'};
  bool enabled(String key)=>plus&&prefs[key]==true;
  bool accepts(Dish d)=>!d.items.keys.any((k)=>avoided(k,skip))&&
    !(d.items.isEmpty&&skip.isNotEmpty);
  bool quick(MainDish m)=>mornings.any((p)=>m.name.endsWith(p.$1))||
    RegExp('冷ややっこ|納豆|しらす丼|混ぜご飯|ツナのり丼|鮭わかめご飯|ツナと大葉|梅の混ぜうどん|炒り卵|豚しゃぶ|豚肉の生姜焼き|豚肉の梅しそ|牛赤身の炒め物|豚肉のみそ炒め|ねぎ塩炒め|牛肉のバター|豚肉のおろし|牛肉のおろし|厚揚げのおろし|豚肉の梅だれ|牛肉の梅だれ|厚揚げの梅だれ|そぼろ丼|鮭と卵の炒飯').hasMatch(m.name);
  Dish choose(int day,int slot,int base,int swap,{int turn=0,String? except}){
    final omitMilk=avoided('牛乳',skip);
    if(swap>0&&swap<=4&&slot<3){
      final alt=menuFor(day,slot,base,swap,omitMilk:omitMilk);
      return accepts(alt)?alt:unavailable();
    }
    final date=DateTime.utc(2026,12,21+day);
    final season=(date.month%12)~/3;
    final week=(day/7).floor();
    final reuse=enabled('reuse'),fast=enabled('fast'),budget=enabled('budget');
    final seasonal=prefs['season']==true;
    final length=slot==3?30:rotation[slot].length;
    final origin=day+turn*13;
    if(slot==3){
      for(int j=0;j<length+4;j++){
        const seasonalFruit=[[2,1,6,3],[4,3,6,0],[9,7,8,10],[5,11,1,3]];
        final chosen=seasonalFruit[season][(origin+j)%4];
        final snack=snackFor(seasonal&&j<4?chosen+12*((origin+j)%(chosen<6?3:2)):(origin+j)%length);
        if(snack.title!=except&&accepts(snack))return snack;
      }
      return unavailable();
    }
    final sides=<int>[];
    final first=(origin+slot*2)%12;
    final style=(slot+(day/12).floor()+turn)%5;
    final inSeason=const [[3,8,4],[0,2,10],[6,1,11],[5,9,8]][season];
    final preferred=seasonal?inSeason:[for(int i=0;i<3;i++)(week*3+i)%12];
    final pool=reuse||seasonal?[for(int i=0;i<3;i++)preferred[(day+slot+i)%3]]:<int>[];
    for(final v in {...pool,for(int i=0;i<12;i++)(first+i)%12}){
      if(fast&&[5,8,11].contains(v))continue;
      final (a,b,_)=veg[v];
      if(avoided(a,skip)||avoided(b,skip))continue;
      for(int j=0;j<5;j++){
        final f=(style+j)%5;
        if(!finishes[f].$2.keys.any((k)=>avoided(k,skip))){
          sides.add(v+12*f);break;
        }
      }
      if(sides.isNotEmpty)break;
    }
    if(sides.isEmpty)return unavailable();
    final list=rotation[slot];
    final matches=<int>[];
    int score=-1000;
    final wantFish=fish=='多め'?slot==2||slot==1&&day%3==0:slot==2&&day%7==2;
    for(int j=0;j<length;j++){
      final idx=j;
      final m=list[idx];
      if(m.name==except||fast&&!quick(m))continue;
      if(m.items.keys.any((k)=>avoided(k,skip)))continue;
      if(skip.contains('ご飯')&&!m.items.keys.any(noodles.contains))continue;
      final food=m.items.keys.first;
      int rank=0;
      if(fish=='少なめ'||fish=='多め'){
        if(m.items.keys.any(fishPattern.hasMatch)==wantFish)rank+=400;
      }
      if(budget&&cheapPattern.hasMatch(food))rank+=105;
      if(reuse&&food==['鶏むね肉','豚薄切り肉','厚揚げ','卵','納豆','絹豆腐'][((week+day+slot)%3)+(slot==0?3:0)])rank+=110;
      if(rank>score){matches.clear();score=rank;}
      if(rank==score)matches.add(idx);
    }
    if(matches.isEmpty)return unavailable();
    final best=matches[(day+turn*(matches.length%13==0?1:13))%matches.length];
    return menuFor(day,slot,base,0,mainIndex:best,sideIndex:sides.first,omitMilk:omitMilk);
  }
}
