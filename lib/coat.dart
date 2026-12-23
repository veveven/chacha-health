import 'package:flutter/material.dart';

Widget coat(String path,{required bool senior,bool sick=false}){
  final original=Image.asset(path,fit:BoxFit.fill,gaplessPlayback:true);
  final sprite=original;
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

