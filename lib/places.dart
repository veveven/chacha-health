import 'package:flutter/material.dart';

const places = <int,String>{
  -1:'茶々の部屋',
  0:'森の入口',
  5:'湖畔のキャンプ',
  15:'星空の高原',
  30:'雪山のロッジ',
};

const requiredStamps = {-1:0,0:0,5:40,15:120,30:240};

int currentPlace(int? choice, int stamps) =>
    choice != null && places.containsKey(choice) && stamps >= requiredStamps[choice]! ? choice : -1;

String scenery(int id) => id == 5 ? 'assets/lake.webp' : 'assets/place$id.webp';

class PlaceView extends StatelessWidget {
  final int id;
  final bool night;
  const PlaceView(this.id,{this.night=false,super.key});
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children:[
      Image.asset(scenery(id),fit:BoxFit.cover,alignment:id==5 ? const Alignment(.5,.12) : Alignment.centerRight,
        color:night && id!=15 ? const Color(0xff797fb5) : null,
        colorBlendMode:BlendMode.modulate),
    ],
  );
}

