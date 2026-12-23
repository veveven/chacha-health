import 'dart:convert';
import 'dart:io';

typedef TipBook=Map<String,List<String>>;
const groups=['winter','spring','summer','autumn'];
const feedLimit=128*1024;
TipBook parseBook(String raw){
  final obj=jsonDecode(raw);
  if(obj is! Map||obj.length!=5)throw const FormatException();
  final book=<String,List<String>>{};
  for(final key in [...groups,'all']){
    final rows=obj[key];
    if(rows is! List||rows.isEmpty||rows.length>500)throw const FormatException();
    final values=<String>{};
    for(final s in rows){
      if(s is! String||s.trim().isEmpty||s.length>160||RegExp(r'[\x00-\x1f\u202a-\u202e]').hasMatch(s))throw const FormatException();
      values.add(s.trim());
    }
    book[key]=values.toList();
  }
  return book;
}

List<String> dailyTips(TipBook book,DateTime day){
  final season=book[groups[(day.month%12)~/3]]??[];
  final common=book['all']??[];
  final n=DateTime.utc(day.year,day.month,day.day).millisecondsSinceEpoch~/86400000;
  return [
    for(int i=0;i<season.length||i<common.length;i++)...[
      if(i<season.length)season[(i+n)%season.length],
      if(i<common.length)common[(i+n)%common.length],
    ]
  ];
}

Future<String> fetchBook()async{
  final client=HttpClient()..userAgent='ChachaHealth';
  try{
    Future<String> read()async{
      final req=await client.getUrl(Uri.https('raw.githubusercontent.com','/veveven/chacha-health/main/assets/tips.json'));
      req.followRedirects=false;
      final res=await req.close();
      if(res.statusCode!=200||res.contentLength>feedLimit)throw const FormatException();
      final bytes=<int>[];
      await for(final part in res){
        if(bytes.length+part.length>feedLimit)throw const FormatException();
        bytes.addAll(part);
      }
      return utf8.decode(bytes);
    }
    return await read().timeout(const Duration(seconds:10));
  }finally{client.close(force:true);}
}

class TipFeed {
  TipBook book;
  String? checked;
  final Future<void> Function(String,String) store;
  final Future<String> Function() download;
  bool loading=false;
  DateTime? retry;
  TipFeed(this.book,this.store,{this.checked,this.download=fetchBook});
  Future<void> refresh(String day,{bool force=false})async{
    if(loading||(!force&&(checked==day||retry?.isAfter(DateTime.now())==true)))return;
    loading=true;
    try{
      final raw=await download();
      final next=parseBook(raw);
      await store(day,raw);
      book=next;
      checked=day;
      retry=null;
    }catch(_){
      retry=DateTime.now().add(const Duration(hours:1));
    }finally{loading=false;}
  }
}
