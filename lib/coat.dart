import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'outfit.dart';
import 'package:flutter/material.dart';

Widget coat(String path,{required bool senior,int band=0,bool sick=false}){
  final original=Image.asset(path,fit:BoxFit.fill,gaplessPlayback:true);
  final cached=_ready[(path,band)];
  final sprite=band==0?original:cached!=null?RawImage(image:cached,fit:BoxFit.fill):FutureBuilder<ui.Image>(key:ValueKey((path,band)),future:tinted(path,band),builder:(_,snap)=>snap.hasData?RawImage(image:snap.data,fit:BoxFit.fill):original);
  if(!senior&&!sick)return sprite;
  return ColorFiltered(colorFilter:ColorFilter.matrix(senior?const [
    .57,.37,.06,0,0,
    .28,.63,.09,0,0,
    .25,.47,.28,0,0,
    0,0,0,1,0,
  ]:const [
    .65,.18,.07,0,0,
    .1,.73,.08,0,0,
    .1,.2,.66,0,0,
    0,0,0,1,0,
  ]),child:sprite);
}

// Only modify the original red leather inside the neck region. Preserve
// opacity, shading and occlusion by the fur, even when the sprite moves.
final _ready=<(String,int),ui.Image>{};
final _cache=<(String,int),Future<ui.Image>>{};
Future<ui.Image> tinted(String path,int band)=>
  _cache.putIfAbsent((path,band),()=>_decode(path,band));

Future<ui.Image> _decode(String path,int band)async{
  final asset=await rootBundle.load(path);
  final codec=await ui.instantiateImageCodec(Uint8List.sublistView(asset));
  final original=(await codec.getNextFrame()).image;
  codec.dispose();
  final w=original.width,h=original.height;
  final bytes=(await original.toByteData(format:ui.ImageByteFormat.rawRgba))!;
  original.dispose();
  final pixels=Uint8List.sublistView(bytes);
  final pup=path.contains('puppy'),meal=path.contains('meal');
  final n=meal?2:4;
  for(int i=0;i<n*n;i++){
    final f=meal?16+i:i;
    if(hiddenBand(pup,f))continue;
    final r=rig(pup,f);
    final box=Rect.fromPoints(r.left,r.right).expandToInclude(Rect.fromCircle(center:r.mid,radius:1)).inflate(5);
    for(int y=((i~/n+box.top/110)*h/n).floor();y<(i~/n+box.bottom/110)*h/n;y++){
      for(int x=((i%n+box.left/110)*w/n).floor();x<(i%n+box.right/110)*w/n;x++){
        final k=(y*w+x)*4;
        final red=pixels[k],g=pixels[k+1],b=pixels[k+2];
        if(!pup&&g*1.7>red)continue;
        final point=Offset(x*n*110/w-i%n*110,y*n*110/h-i~/n*110);
        bool near(Offset a,Offset b){
          final v=b-a,delta=point-a;
          final t=((v.dx*delta.dx+v.dy*delta.dy)/v.distanceSquared).clamp(0.0,1.0);
          return (delta-v*t).distanceSquared<(meal?28:17);
        }
        if(!near(r.left,r.mid)&&!near(r.mid,r.right))continue;
        final strength=((red-2*g+b-(pup?10:24))/(pup?18:32)).clamp(0.0,1.0);
        if(strength==0||red<g+15||pixels[k+3]<248)continue;
        final light=red*.68+g*.32;
        final targets=band==1?[light*.18,light,light*.87]:[light*.44,light*.53,light*1.16];
        for(int j=0;j<3;j++){
          pixels[k+j]=(pixels[k+j]*(1-strength)+targets[j]*strength).round().clamp(0,255);
        }
      }
    }
  }
  final buffer=await ui.ImmutableBuffer.fromUint8List(pixels);
  final desc=ui.ImageDescriptor.raw(buffer,width:w,height:h,pixelFormat:ui.PixelFormat.rgba8888);
  final out=await desc.instantiateCodec();
  final image=(await out.getNextFrame()).image;
  out.dispose();
  desc.dispose();
  buffer.dispose();
  _ready[(path,band)]=image;
  return image;
}
