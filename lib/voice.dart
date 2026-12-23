import 'package:flutter/services.dart';

class DogVoice {
  static const channel=MethodChannel('chacha/voice');
  DateTime? _last;
  bool _excited=false;

  Future<void> _send(int? clip)async{
    try{
      await channel.invokeMethod<void>(clip==null?'stop':'play',clip);
    }on PlatformException{
      // A muted or unavailable audio device must never interrupt care.
    }on MissingPluginException{
      // The clips are bundled with the Android build.
    }
  }

  Future<void> stop()=>_send(null);
  Future<void> preview(int age)=>_send(age*2);

  Future<void> respond(String action,int age,DateTime now)async{
    if(!const {'pat','walk','play'}.contains(action))return;
    final excited=action!='pat';
    final delay=excited?(_excited?5:1):12;
    if(_last!=null&&now.difference(_last!).inSeconds<delay)return;
    _last=now;
    _excited=excited;
    await _send(age*2+(excited?1:0));
  }
}
