import 'dart:math' as math;
import 'package:flutter/material.dart';

const green = Color(0xff115837);

class Lake extends StatefulWidget {
  final Widget? stats;
  final int style, done;
  const Lake({super.key, this.stats, required this.style, required this.done});
  @override
  State<Lake> createState() => _Lake();
}

class _Lake extends State<Lake> with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  )..repeat();
  double start = -100, last = -100;
  int taps = 0, action = 0;
  double get time => (clock.lastElapsedDuration?.inMilliseconds ?? 0) / 1000;
  void play(int a) {
    start = time;
    action = a;
  }

  void touch() {
    taps = time - last < .9 ? taps + 1 : 1;
    last = time;
    play(taps >= 3 ? 2 : 1);
    if (taps >= 3) taps = 0;
  }

  @override
  void didUpdateWidget(Lake old) {
    super.didUpdateWidget(old);
    if (widget.done > old.done) play(1);
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final night = DateTime.now().hour >= 21 || DateTime.now().hour < 6;
    final wide = widget.stats == null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/lake.webp',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              color: night ? const Color(0xff6b76ae) : null,
              colorBlendMode: BlendMode.modulate,
            ),
          ),
          if (!wide)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xffe1f5e4),
                      Color(0xf5e1f5e4),
                      Color(0x00ffffff),
                    ],
                    stops: [0, .36, .7],
                  ),
                ),
              ),
            ),
          Row(
            children: [
              if (!wide)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 15, 0, 14),
                    child: widget.stats,
                  ),
                ),
              Expanded(
                child: Semantics(
                  label: '茶々をなでる。長押しでお昼寝',
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: touch,
                    onLongPress: () => play(4),
                    onHorizontalDragEnd: (_) => play(3),
                    child: AspectRatio(
                      aspectRatio: wide ? 1.65 : 1,
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: clock,
                          builder: (_, child) {
                            final t = time, dt = t - start, p = t % 36;
                            int f = 4;
                            double dx = 0, dy = 0;
                            bool mirror = false;
                            String note = '';
                            if (action == 2 && dt < 3) {
                              f = dt < 1 ? 10 : 11;
                              note = dt < 1 ? 'むっ！' : 'ぷいっ';
                            } else if (action == 1 && dt < 1.8) {
                              f = dt < .45
                                  ? 7
                                  : dt < 1.4
                                  ? 6
                                  : 5;
                              dy = dt < .45
                                  ? -.12 * math.sin(math.pi * dt / .45)
                                  : 0;
                              note = '♡';
                            } else if (action == 4 && dt < 8) {
                              f = dt < .6 ? 8 : 9;
                              note = 'Zzz';
                            } else if (action == 3 && dt < 5 ||
                                p >= 16 && p < 20 && dt > 5) {
                              final b = action == 3 && dt < 5 ? dt : p - 16;
                              f = b < .6
                                  ? 12
                                  : b < 1.1
                                  ? 13
                                  : b < 2.5
                                  ? 14
                                  : 15;
                              dy = f == 13
                                  ? -.12 * math.sin((b - .6) * math.pi * 2)
                                  : 0;
                            } else if (p >= 5 && p < 11) {
                              final a = (p - 5) / 6;
                              mirror = a > .5;
                              dx =
                                  (wide ? 0.2 : .085) *
                                  math.cos(2 * math.pi * a);
                              f = (a * 48).floor() % 4;
                              dy = -.013 * math.sin(48 * math.pi * a).abs();
                            } else if (p >= 24 && p < 34 ||
                                night && p >= 11 && p < 15) {
                              f = p >= 24 && p < 25 ? 8 : 9;
                              note = 'Zzz';
                            } else if (t % 3.7 > 3.54) {
                              f = 5;
                            }
                            final size = wide ? 0.79 : .83;
                            return Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                Align(
                                  alignment: Alignment(dx * 2, .76),
                                  child: Container(
                                    width: wide ? 130 : 90,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.rectangle,
                                      borderRadius: BorderRadius.all(
                                        Radius.elliptical(60, 8),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0x50352512),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                FractionallySizedBox(
                                  heightFactor: size,
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: FractionalTranslation(
                                      translation: Offset(
                                        dx * (wide ? 1.9 : 1),
                                        .047 + dy,
                                      ),
                                      child: Transform.flip(
                                        flipX: mirror,
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: LayoutBuilder(
                                                builder: (_, box) => ClipRect(
                                                  child: OverflowBox(
                                                    alignment: Alignment(
                                                      (f % 4) * 2 / 3 - 1,
                                                      (f ~/ 4) * 2 / 3 - 1,
                                                    ),
                                                    minWidth: box.maxWidth * 4,
                                                    maxWidth: box.maxWidth * 4,
                                                    minHeight: box.maxWidth * 4,
                                                    maxHeight: box.maxWidth * 4,
                                                    child: child,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (widget.style > 0 && f != 9)
                                              Align(
                                                alignment: tags[f],
                                                child: Icon(
                                                  widget.style == 1
                                                      ? Icons.local_florist
                                                      : Icons.star_rounded,
                                                  color: widget.style == 1
                                                      ? Colors.pinkAccent
                                                      : Colors.amber,
                                                  size: wide ? 24 : 18,
                                                  shadows: const [
                                                    Shadow(
                                                      color: Colors.black45,
                                                      blurRadius: 3,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (note.isNotEmpty)
                                  Positioned(
                                    right: 14,
                                    top: 7,
                                    child: Text(
                                      note,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontSize: 19,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black54,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                          child: Image.asset(
                            'assets/pet.webp',
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 4,
            bottom: 0,
            child: IconButton.filledTonal(
              tooltip: 'ボールで遊ぶ',
              onPressed: () => play(3),
              icon: const Icon(Icons.sports_tennis, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  static const tags = [
    Alignment(-.4, .04),
    Alignment(-.4, .04),
    Alignment(-.4, .04),
    Alignment(-.4, .04),
    Alignment(-.36, -.05),
    Alignment(-.36, -.05),
    Alignment(-.36, -.05),
    Alignment(-.38, -.26),
    Alignment(-.28, .27),
    Alignment(-.12, .38),
    Alignment(-.36, -.05),
    Alignment(.12, -.22),
    Alignment(-.25, .38),
    Alignment(-.38, -.34),
    Alignment(-.25, .12),
    Alignment(-.25, .28),
  ];
}

class Trend extends CustomPainter {
  final List<double?> values;
  Trend(this.values);
  @override
  void paint(Canvas c, Size s) {
    final valid = values.whereType<double>();
    if (valid.isEmpty) return;
    final lo = valid.reduce(math.min) - .5, hi = valid.reduce(math.max) + .5;
    final pen = Paint()
      ..strokeWidth = 1
      ..color = const Color(0xffdfebe3);
    for (int i = 0; i < 3; i++) {
      final y = s.height * i / 2;
      c.drawLine(Offset(40, y), Offset(s.width, y), pen);
      final label = TextPainter(
        text: TextSpan(
          text: (hi - (hi - lo) * i / 2).toStringAsFixed(1),
          style: const TextStyle(color: green, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(c, Offset(0, y - 7));
    }
    pen
      ..color = green
      ..strokeWidth = 2.4;
    Offset? previous;
    for (int i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) {
        previous = null;
        continue;
      }
      final pt = Offset(
        42 + (s.width - 46) * i / (values.length - 1),
        s.height * (hi - v) / (hi - lo),
      );
      if (previous != null) c.drawLine(previous, pt, pen);
      c.drawCircle(pt, values.length > 7 ? 2.5 : 4, pen);
      previous = pt;
    }
  }

  @override
  bool shouldRepaint(Trend old) => true;
}
