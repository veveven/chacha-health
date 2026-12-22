import 'package:flutter/material.dart';

const places = <int,String>{
  -1:'茶々の部屋',
  0:'森の入口',
  5:'湖畔のキャンプ',
  15:'星空の高原',
  30:'雪山のロッジ',
};

int currentPlace(int? choice, int stamps) =>
    choice != null && places.containsKey(choice) && stamps >= choice ? choice : -1;

String scenery(int id) => id == 5 ? 'assets/lake.webp' : 'assets/place$id.webp';

class PlaceView extends StatelessWidget {
  final int id;
  final bool night;
  const PlaceView(this.id,{this.night=false,super.key});
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children:[
      Image.asset(scenery(id),fit:BoxFit.cover,alignment:Alignment.centerRight,
        color:night && id!=15 ? const Color(0xff797fb5) : null,
        colorBlendMode:BlendMode.modulate),
      if(id==5) const CustomPaint(painter:_Camp()),
    ],
  );
}

class _Camp extends CustomPainter {
  const _Camp();
  @override
  void paint(Canvas c,Size s){
    final w=s.width;
    c.translate(w*.48,s.height*.59);
    c.scale(w/400);
    void fabric(List<Offset> points,int color){
      c.drawPath(Path()..addPolygon(points,true),Paint()..color=Color(color));
    }
    c.drawOval(const Rect.fromLTWH(-10,35,104,10),Paint()..color=const Color(0x440b281a));
    fabric(const [Offset(0,40),Offset(24,-4),Offset(48,42)],0xffffce76);
    fabric(const [Offset(24,-4),Offset(63,0),Offset(88,37),Offset(48,42)],0xffc87538);
    fabric(const [Offset(10,40),Offset(24,9),Offset(38,41)],0xff503630);
    fabric(const [Offset(16,40),Offset(24,19),Offset(30,41)],0xffffb547);
    c.drawCircle(const Offset(24,4),2.5,Paint()..color=Colors.white);
  }
  @override
  bool shouldRepaint(_Camp old)=>false;
}
