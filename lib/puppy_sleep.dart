import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

// Normalized to a 560 x 560 view of tile 9 in puppy.webp.
// Keep the ear root fixed and let the two closed lids settle independently.
Offset puppyMotion(Offset p, double seconds) {
  double pulse(double start, double length) {
    final u = (seconds - start) / length;
    if (u <= 0 || u >= 1) return 0;
    final s = math.sin(u * math.pi);
    return s * s;
  }

  double falloff(double x, double y, double w, double h) {
    final dx = (p.dx - x) / w, dy = (p.dy - y) / h;
    final r = 1 - dx * dx - dy * dy;
    return r <= 0 ? 0 : r * r;
  }

  if (p.dx < 109 && p.dy < 345) {
    final curl = pulse(0, .24) + .46 * pulse(.29, .19);
    final weight = falloff(52, 269, 57, 76);
    final angle = .35 * curl * weight;
    const pivot = Offset(94, 310);
    final q = p - pivot;
    return pivot + Offset(
      q.dx * math.cos(angle) - q.dy * math.sin(angle),
      q.dx * math.sin(angle) + q.dy * math.cos(angle),
    );
  }
  final lids = falloff(163, 363, 36, 16) * pulse(.14, .32)
      + falloff(257, 330, 32, 17) * pulse(.17, .32);
  return p + Offset(0, 3.4 * lids);
}

class PuppySleep extends StatefulWidget {
  final double seconds;
  final Widget fallback;
  const PuppySleep(this.seconds, this.fallback, {super.key});

  @override
  State<PuppySleep> createState() => _PuppySleepState();
}

class _PuppySleepState extends State<PuppySleep> {
  ImageInfo? tile;
  late final ImageStream stream;
  late final ImageStreamListener listener;

  @override
  void initState() {
    super.initState();
    stream = const AssetImage('assets/puppy.webp').resolve(ImageConfiguration.empty);
    listener = ImageStreamListener((info, synchronous) {
      tile?.dispose();
      tile = info;
      if (!synchronous && mounted) setState(() {});
    });
    stream.addListener(listener);
  }

  @override
  void dispose() {
    stream.removeListener(listener);
    tile?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = tile?.image;
    if (image == null || widget.seconds >= .5) return widget.fallback;
    return CustomPaint(painter: _SleepPainter(image, widget.seconds));
  }
}

class _SleepPainter extends CustomPainter {
  final ui.Image image;
  final double time;
  _SleepPainter(this.image, this.time);

  // One continuous surface: no duplicate eye or ear is drawn over the fur.
  static final xs = <double>[0, for (var x = 4; x <= 300; x += 4) x.toDouble(), 560];
  static final ys = <double>[0, for (var y = 188; y <= 384; y += 4) y.toDouble(), 560];
  static final points = [for (final y in ys) for (final x in xs) Offset(x,y)];
  static final indices = <int>[
    for (int i = 0; i < points.length - xs.length; i++)
      if ((i + 1) % xs.length != 0)
        ...[i, i+1, i+xs.length, i+1, i+xs.length+1, i+xs.length],
  ];

  @override
  void paint(Canvas c, Size size) {
    final vertices = ui.Vertices(ui.VertexMode.triangles,
      [for (final p in points) puppyMotion(p,time)],
      textureCoordinates:[for(final p in points)
        Offset((1+p.dx/560)*image.width/4, (2+p.dy/560)*image.height/4)],
      indices:indices);
    final shader = ui.ImageShader(image, TileMode.clamp, TileMode.clamp,
      Matrix4.identity().storage, filterQuality:FilterQuality.low);
    c.scale(size.width/560, size.height/560);
    c.drawVertices(vertices,BlendMode.srcOver,Paint()..shader=shader);
    vertices.dispose();
    shader.dispose();
  }

  @override
  bool shouldRepaint(_SleepPainter old) => old.time != time || old.image != image;
}
