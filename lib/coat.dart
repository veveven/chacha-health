import 'dart:typed_data' show Float32List;
import 'dart:ui' as ui;
import 'dart:math' as math;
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
    final x0=((i%n+box.left/110)*w/n).floor(),y0=((i~/n+box.top/110)*h/n).floor();
    final width=(box.width*w/n/110).ceil(),height=(box.height*h/n/110).ceil();
    final mask=Float32List(width*height);
    double smooth(double v){
      final t=v.clamp(0.0,1.0);
      return t*t*(3-2*t);
    }
    double distance(Offset point,Offset a,Offset b){
      final v=b-a,delta=point-a;
      final t=((v.dx*delta.dx+v.dy*delta.dy)/v.distanceSquared).clamp(0.0,1.0);
      return (delta-v*t).distance;
    }
    for(int y=0;y<height;y++){
      for(int x=0;x<width;x++){
        final k=((y+y0)*w+x+x0)*4;
        final red=pixels[k],g=pixels[k+1],b=pixels[k+2];
        final point=Offset((x+x0)*n*110/w-i%n*110,(y+y0)*n*110/h-i~/n*110);
        final dist=math.min(distance(point,r.left,r.mid),distance(point,r.mid,r.right));
        final neck=smooth(((meal?6:4.8)-dist)/2);
        final redBias=red-2*g+b;
        mask[y*width+x]=neck*smooth((redBias-(pup?6:13))/(pup?17:31))*
          smooth((red-g*(pup?1.08:1.38))/(pup?20:38));
      }
    }
    // Feather only the leather mask. Keep the underlying hair and stitches sharp.
    final blur=Float32List(mask.length);
    for(int j=1;j<mask.length-1;j++){
      blur[j]=(mask[j-1]+2*mask[j]+mask[j+1])/4;
    }
    for(int y=2;y<height-2;y++){
      for(int x=2;x<width-2;x++){
        final j=y*width+x,k=((y+y0)*w+x+x0)*4;
        final coverage=(blur[j-2*width]+4*blur[j-width]+6*blur[j]+4*blur[j+width]+blur[j+2*width])/16;
        final strength=smooth(coverage*1.45);
        if(strength==0||pixels[k+3]<248)continue;
        final red=pixels[k],g=pixels[k+1],b=pixels[k+2];
        final light=.299*red+.587*g+.114*b;
        final chroma=(red-g)*.58;
        final targets=band==1?[light-.68*chroma,light+.31*chroma,light+.22*chroma]:
          [light-.19*chroma,light-.055*chroma,light+.78*chroma];
        for(int c=0;c<3;c++){
          pixels[k+c]=(pixels[k+c]*(1-strength)+targets[c]*strength).round().clamp(0,255);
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
