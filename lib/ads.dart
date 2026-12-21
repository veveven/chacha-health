import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';

Future<bool> watch() async {
  final result=Completer<bool>();
  await MobileAds.instance.initialize();
  final timeout=Timer(const Duration(seconds:30),(){
    if(!result.isCompleted)result.complete(false);
  });
  await RewardedAd.load(
    adUnitId:'ca-app-pub-3940256099942544/5224354917',
    request:const AdRequest(),
    rewardedAdLoadCallback:RewardedAdLoadCallback(
      onAdFailedToLoad:(_){
        timeout.cancel();
        if(!result.isCompleted)result.complete(false);
      },
      onAdLoaded:(ad) async {
        timeout.cancel();
        if(result.isCompleted){ad.dispose();return;}
        bool earned=false;
        void finish(){
          ad.dispose();
          if(!result.isCompleted)result.complete(earned);
        }
        ad.fullScreenContentCallback=FullScreenContentCallback(
          onAdDismissedFullScreenContent:(_)=>finish(),
          onAdFailedToShowFullScreenContent:(_,_)=>finish(),
        );
        try{
          await ad.show(onUserEarnedReward:(_,_)=>earned=true);
        }catch(_){finish();}
      },
    ),
  );
  return result.future;
}
