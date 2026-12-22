import 'package:chacha_health/places.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('湖畔のテント全体と足元の道が表示範囲内にある', (tester) async {
    // Bounds measured on the 1080 x 720 campsite artwork, including guy ropes.
    const source = Size(1080, 720);
    const tent = Rect.fromLTRB(666, 261, 954, 392);
    for (final size in const [Size(400,264), Size(328,210), Size(62,46),
      Size(288,300), Size(398,200), Size(344,208)]) {
      await tester.pumpWidget(MaterialApp(home:Center(child:SizedBox.fromSize(
        size:size, child:const PlaceView(5)))));
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, 'assets/lake.webp');
      final crop = image.alignment.resolve(TextDirection.ltr).inscribe(
        applyBoxFit(image.fit!, source, size).source, Offset.zero & source);
      expect(crop.contains(tent.topLeft), isTrue);
      expect(crop.contains(tent.bottomRight), isTrue);
      for(final height in [.78,.85]) {
        final foot = crop.top + crop.height * height;
        expect(foot, inInclusiveRange(510.0,640.0));
      }
    }
  });
}
