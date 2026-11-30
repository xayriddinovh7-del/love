import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoveEdgesApp());
}

class LoveEdgesApp extends StatefulWidget {
  const LoveEdgesApp({super.key});

  @override
  State<LoveEdgesApp> createState() => _LoveEdgesAppState();
}

class _LoveEdgesAppState extends State<LoveEdgesApp> {
  int _activeScene = 0;
  bool _showControls = true;
  Key _sceneKey = UniqueKey();
  final ScrollController _menuScrollController = ScrollController();
  final List<GlobalKey> _menuKeys = [GlobalKey(), GlobalKey(), GlobalKey()];

  @override
  void dispose() {
    _menuScrollController.dispose();
    super.dispose();
  }

  void _restartCurrentScene() {
    setState(() {
      _sceneKey = UniqueKey();
    });
  }

  void _selectScene(int index) {
    if (_activeScene != index) {
      setState(() {
        _activeScene = index;
        _sceneKey = UniqueKey();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final targetIndex = index == 1 ? 2 : index;
        final ctx = _menuKeys[targetIndex].currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: 0.5,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ikki Sevishgan & Urayotgan Qor Yuragi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF08050F),
      ),
      home: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        autofocus: true,
        onKeyEvent: (event) {
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.digit1) {
              _selectScene(0);
            } else if (event.logicalKey == LogicalKeyboardKey.digit2) {
              _selectScene(1);
            } else if (event.logicalKey == LogicalKeyboardKey.digit3) {
              _selectScene(2);
            } else if (event.logicalKey == LogicalKeyboardKey.keyR ||
                event.logicalKey == LogicalKeyboardKey.space) {
              _restartCurrentScene();
            } else if (event.logicalKey == LogicalKeyboardKey.keyH) {
              setState(() => _showControls = !_showControls);
            }
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: KeyedSubtree(
                  key: _sceneKey,
                  child: _buildCurrentScene(),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                top: _showControls ? 16 : -80,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xCC120F24),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        controller: _menuScrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _menuButton(
                              index: 0,
                              icon: Icons.favorite,
                              label: 'Urayotgan Qor Yuragi',
                              active: _activeScene == 0,
                            ),
                            const SizedBox(width: 6),
                            _menuButton(
                              index: 1,
                              icon: Icons.favorite_border,
                              label: 'Ikki Sevishgan',
                              active: _activeScene == 1,
                            ),
                            const SizedBox(width: 6),
                            _menuButton(
                              index: 2,
                              icon: Icons.auto_awesome,
                              label: 'Qor Bo\'roni (Ikki Sevishgan)',
                              active: _activeScene == 2,
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              width: 1,
                              height: 22,
                              color: Colors.white24,
                            ),
                            IconButton(
                              tooltip: 'Qayta boshlash (R / Space / Bosish)',
                              icon: const Icon(Icons.refresh,
                                  size: 20, color: Colors.white70),
                              onPressed: _restartCurrentScene,
                            ),
                            IconButton(
                              tooltip: 'Menyuni yashirish (H)',
                              icon: const Icon(Icons.visibility_off_outlined,
                                  size: 19, color: Colors.white70),
                              onPressed: () =>
                                  setState(() => _showControls = false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!_showControls)
                Positioned(
                  top: 14,
                  right: 14,
                  child: FloatingActionButton.small(
                    tooltip: 'Menyuni ko\'rsatish (H)',
                    backgroundColor: const Color(0x991A1433),
                    foregroundColor: Colors.white70,
                    elevation: 2,
                    onPressed: () => setState(() => _showControls = true),
                    child: const Icon(Icons.tune, size: 18),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuButton({
    required int index,
    required IconData icon,
    required String label,
    required bool active,
  }) {
    return InkWell(
      key: _menuKeys[index],
      borderRadius: BorderRadius.circular(20),
      onTap: () => _selectScene(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFE9A93B).withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? const Color(0xFFE9A93B) : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? const Color(0xFFFFD580) : Colors.white60,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? Colors.white : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentScene() {
    switch (_activeScene) {
      case 0:
        return const LoveScreen();
      case 1:
        return const LoversSparkleScene();
      case 2:
      default:
        return const LoversVortexScene();
    }
  }
}

const bg = Color.fromRGBO(8, 5, 15, 1);
const double kW = 720;
const double kH = 1280;

const List<List<int>> palette = [
  [255, 165, 205],
  [205, 165, 255],
  [145, 210, 255],
  [255, 215, 175],
  [255, 190, 225],
];

Color _col(List<int> c, double a) =>
    Color.fromRGBO(c[0], c[1], c[2], a.clamp(0.0, 1.0).toDouble());

void _drawSparkle(Canvas canvas, double x, double y, List<int> color,
    double size, double alpha) {
  final line = Paint()
    ..color = _col(color, alpha)
    ..strokeWidth = 1.3
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(x - size, y), Offset(x + size, y), line);
  canvas.drawLine(Offset(x, y - size), Offset(x, y + size), line);
  final d = size * 0.6;
  canvas.drawLine(
      Offset(x - d, y - d), Offset(x + d, y + d), line..strokeWidth = 0.9);
  canvas.drawLine(Offset(x - d, y + d), Offset(x + d, y - d), line);
  canvas.drawCircle(Offset(x, y), size * 0.28,
      Paint()..color = Color.fromRGBO(255, 255, 255, alpha));
}

double _heartbeatPulse(double t) {
  const period = 0.88;
  final tau = (t % period) / period;

  if (tau < 0.14) {
    return sin(tau / 0.14 * pi) * 0.75;
  }
  if (tau < 0.18) {
    return 0.0;
  }
  if (tau < 0.34) {
    return sin((tau - 0.18) / 0.16 * pi) * 1.0;
  }
  return 0.0;
}

void _paintSparkleHeart(
  Canvas canvas,
  double cx,
  double cy,
  double scale,
  double t,
  double alpha,
  int colorOffset,
  double pulse, {
  int steps = 48,
}) {
  final glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4.2;

  final dotPaint = Paint()..style = PaintingStyle.fill;

  for (var i = 0; i < steps; i++) {
    final a = (i / steps) * 2 * pi;
    final hx = 16 * pow(sin(a), 3);
    final hy = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a));
    final px = cx + hx * scale;
    final py = cy + hy * scale;

    final c = palette[(i + colorOffset) % 5];
    final twinkle = (0.75 + 0.25 * sin(t * 3.5 + a * 3.0)).clamp(0.2, 1.0);
    final aTot = (alpha * twinkle).clamp(0.05, 1.0);

    glowPaint.color = _col(c, 0.14 * aTot);
    canvas.drawCircle(Offset(px, py), 4.2, glowPaint);

    dotPaint.color = _col(c, 0.95 * aTot);
    canvas.drawCircle(Offset(px, py), 1.25, dotPaint);

    if ((i == 0 ||
            i == steps ~/ 4 ||
            i == steps ~/ 2 ||
            i == (3 * steps) ~/ 4) &&
        (pulse > 0.4 || twinkle > 0.85)) {
      _drawSparkle(canvas, px, py, c, 3.6 + 1.2 * pulse, aTot);
    }
  }
}

void _drawFloatingSideHearts(
    Canvas canvas, double t, double alpha, double pulse) {
  final leftHearts = [
    _SideHeartDef(x: 95, y: 360, scale: 2.8, speed: 1.8, phase: 0.0),
    _SideHeartDef(x: 140, y: 520, scale: 2.2, speed: 2.3, phase: 1.2),
    _SideHeartDef(x: 85, y: 680, scale: 3.2, speed: 1.6, phase: 2.4),
    _SideHeartDef(x: 130, y: 840, scale: 2.0, speed: 2.0, phase: 3.6),
  ];

  final rightHearts = [
    _SideHeartDef(x: 625, y: 340, scale: 3.0, speed: 1.9, phase: 0.8),
    _SideHeartDef(x: 580, y: 500, scale: 2.4, speed: 2.4, phase: 1.9),
    _SideHeartDef(x: 635, y: 660, scale: 3.4, speed: 1.7, phase: 2.7),
    _SideHeartDef(x: 590, y: 820, scale: 2.2, speed: 2.1, phase: 0.5),
  ];

  for (final sh in [...leftHearts, ...rightHearts]) {
    final floatY = sin(t * sh.speed + sh.phase) * 8.0;
    final floatX = cos(t * sh.speed * 0.7 + sh.phase) * 3.0;

    final sideScale = sh.scale * (1.0 + 0.14 * pulse);

    _paintSparkleHeart(
      canvas,
      sh.x + floatX,
      sh.y + floatY,
      sideScale,
      t,
      alpha,
      (sh.x > 300) ? 1 : 3,
      pulse,
      steps: 32,
    );
    _paintSparkleHeart(
      canvas,
      sh.x + floatX,
      sh.y + floatY,
      sideScale * 0.58,
      t,
      alpha * 0.9,
      (sh.x > 300) ? 2 : 4,
      pulse,
      steps: 24,
    );
  }
}

class _SideHeartDef {
  final double x, y, scale, speed, phase;
  const _SideHeartDef({
    required this.x,
    required this.y,
    required this.scale,
    required this.speed,
    required this.phase,
  });
}

class _HeartDustParticle {
  final double angle;
  final double dist;
  final double speed;
  final double size;
  final int colorIndex;
  final double phase;

  _HeartDustParticle({
    required this.angle,
    required this.dist,
    required this.speed,
    required this.size,
    required this.colorIndex,
    required this.phase,
  });
}

class LoveScreen extends StatefulWidget {
  const LoveScreen({super.key});

  @override
  State<LoveScreen> createState() => _LoveScreenState();
}

class _LoveScreenState extends State<LoveScreen>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  final List<_HeartDustParticle> _dustParticles = [];

  @override
  void initState() {
    super.initState();
    final r = Random(42);
    for (var i = 0; i < 90; i++) {
      _dustParticles.add(_HeartDustParticle(
        angle: r.nextDouble() * 2 * pi,
        dist: 50 + r.nextDouble() * 300,
        speed: 0.6 + r.nextDouble() * 1.8,
        size: 1.1 + r.nextDouble() * 2.5,
        colorIndex: r.nextInt(5),
        phase: r.nextDouble() * 2 * pi,
      ));
    }

    _ticker = createTicker((d) {
      _time.value = d.inMicroseconds / 1e6;
    })
      ..start();
  }

  void _restart() {
    _time.value = 0;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _restart,
      behavior: HitTestBehavior.opaque,
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _BeatingHeartsPainter(_time, _dustParticles),
        ),
      ),
    );
  }
}

class _BeatingHeartsPainter extends CustomPainter {
  final ValueListenable<double> time;
  final List<_HeartDustParticle> dustParticles;
  _BeatingHeartsPainter(this.time, this.dustParticles) : super(repaint: time);

  static const String kQuote = 'May Your Love Never End.';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final s = min(size.width / kW, size.height / kH);
    canvas.save();
    canvas.translate((size.width - kW * s) / 2, (size.height - kH * s) / 2);
    canvas.scale(s);

    final t = time.value;
    final pulse = _heartbeatPulse(t);

    const cx = kW / 2;
    const cy = 520.0;

    const waveCount = 6;
    for (var i = 0; i < waveCount; i++) {
      final wavePhase = ((t * 0.45 + i / waveCount) % 1.0);
      final easeP = Curves.easeOutCubic.transform(wavePhase);
      final waveScale = ui.lerpDouble(2.8, 25.5, easeP)! * (1.0 + 0.15 * pulse);

      double waveAlpha;
      if (wavePhase < 0.12) {
        waveAlpha = wavePhase / 0.12;
      } else if (wavePhase > 0.65) {
        waveAlpha = (1.0 - (wavePhase - 0.65) / 0.35).clamp(0.0, 1.0);
      } else {
        waveAlpha = 1.0;
      }

      final colorOffset = (i + (t * 0.6).floor()) % 5;
      _paintSparkleHeart(
        canvas,
        cx,
        cy,
        waveScale,
        t,
        waveAlpha * 0.95,
        colorOffset,
        pulse,
        steps: 48,
      );
    }

    final coreScale = 4.6 * (1.0 + 0.22 * pulse);

    _paintSparkleHeart(canvas, cx, cy, coreScale, t, 1.0, 0, pulse, steps: 44);
    _paintSparkleHeart(canvas, cx, cy, coreScale * 0.68, t, 0.95, 2, pulse,
        steps: 36);
    _paintSparkleHeart(canvas, cx, cy, coreScale * 0.38, t, 0.9, 4, pulse,
        steps: 24);

    final centerAura = Paint()
      ..color = const Color(0xFFFFA5CD).withValues(alpha: 0.18 + 0.18 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(const Offset(cx, cy - 8), coreScale * 14.0, centerAura);

    _drawFloatingSideHearts(canvas, t, 0.95, pulse);

    final dustPaint = Paint()..style = PaintingStyle.fill;
    for (final d in dustParticles) {
      final curDist = d.dist + (pulse * 25.0 * (1 - d.dist / 350));
      final px = cx + cos(d.angle) * curDist;
      final py = cy + sin(d.angle) * curDist * 1.15;

      final twinkle =
          (0.6 + 0.4 * sin(t * 3.0 * d.speed + d.phase)).clamp(0.1, 1.0);
      final c = palette[d.colorIndex];

      dustPaint.color = _col(c, twinkle * 0.85);
      canvas.drawCircle(Offset(px, py), d.size, dustPaint);

      if (twinkle > 0.88 && pulse > 0.5) {
        _drawSparkle(canvas, px, py, c, 3.0, twinkle);
      }
    }

    final e = (0.82 + 0.18 * pulse).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: kQuote,
        style: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: const ['Times New Roman', 'serif'],
          fontStyle: FontStyle.italic,
          fontSize: 34,
          color: Color.fromRGBO(255, 235, 245, e),
          shadows: [
            Shadow(
              color: const Color(0xFFFFA5CD).withValues(alpha: 0.75 * e),
              blurRadius: 18 + 8 * pulse,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((kW - tp.width) / 2, kH - 105));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BeatingHeartsPainter old) => true;
}

class _ContourPoint {
  final double x, y;
  final int colorIndex;
  final double phase;
  final bool hasSparkle;

  _ContourPoint({
    required this.x,
    required this.y,
    required this.colorIndex,
    required this.phase,
    required this.hasSparkle,
  });
}

List<_ContourPoint> _generateLoversContourPoints(Random r) {
  final pts = <_ContourPoint>[];

  void addCubic(Offset p0, Offset p1, Offset p2, Offset p3,
      {int count = 45, double wobble = 0.5}) {
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final x = pow(1 - t, 3) * p0.dx +
          3 * pow(1 - t, 2) * t * p1.dx +
          3 * (1 - t) * pow(t, 2) * p2.dx +
          pow(t, 3) * p3.dx +
          (r.nextDouble() - 0.5) * wobble;
      final y = pow(1 - t, 3) * p0.dy +
          3 * pow(1 - t, 2) * t * p1.dy +
          3 * (1 - t) * pow(t, 2) * p2.dy +
          pow(t, 3) * p3.dy +
          (r.nextDouble() - 0.5) * wobble;
      pts.add(_ContourPoint(
        x: x,
        y: y,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(14) == 0,
      ));
    }
  }

  void addQuad(Offset p0, Offset p1, Offset p2,
      {int count = 30, double wobble = 0.5}) {
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final x = pow(1 - t, 2) * p0.dx +
          2 * (1 - t) * t * p1.dx +
          pow(t, 2) * p2.dx +
          (r.nextDouble() - 0.5) * wobble;
      final y = pow(1 - t, 2) * p0.dy +
          2 * (1 - t) * t * p1.dy +
          pow(t, 2) * p2.dy +
          (r.nextDouble() - 0.5) * wobble;
      pts.add(_ContourPoint(
        x: x,
        y: y,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(14) == 0,
      ));
    }
  }

  void addLine(Offset p0, Offset p1, {int count = 12}) {
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      pts.add(_ContourPoint(
        x: ui.lerpDouble(p0.dx, p1.dx, t)! + (r.nextDouble() - 0.5) * 0.4,
        y: ui.lerpDouble(p0.dy, p1.dy, t)! + (r.nextDouble() - 0.5) * 0.4,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(18) == 0,
      ));
    }
  }

  // --- LEFT LOVER (Woman, facing right) ---
  // Forehead -> brow -> nose bridge -> nose tip -> philtrum -> lips -> chin -> jaw
  addCubic(
    const Offset(310, 292),
    const Offset(324, 306),
    const Offset(334, 326),
    const Offset(338, 338),
    count: 26,
  );
  addCubic(
    const Offset(338, 338),
    const Offset(343, 346),
    const Offset(351, 353),
    const Offset(345, 359),
    count: 20,
  );
  addQuad(
    const Offset(345, 359),
    const Offset(340, 362),
    const Offset(341, 366),
    count: 12,
  );
  addCubic(
    const Offset(341, 366),
    const Offset(348, 369),
    const Offset(347, 374),
    const Offset(340, 377),
    count: 16,
  );
  addCubic(
    const Offset(340, 377),
    const Offset(346, 381),
    const Offset(343, 386),
    const Offset(337, 388),
    count: 16,
  );
  addCubic(
    const Offset(337, 388),
    const Offset(342, 396),
    const Offset(336, 405),
    const Offset(324, 408),
    count: 20,
  );
  // Jawline & cheek
  addCubic(
    const Offset(324, 408),
    const Offset(306, 402),
    const Offset(288, 386),
    const Offset(278, 362),
    count: 28,
  );
  // Eye, eyelashes & eyebrow
  addQuad(
    const Offset(322, 334),
    const Offset(331, 339),
    const Offset(337, 342),
    count: 16,
  );
  addLine(const Offset(328, 338), const Offset(331, 344), count: 6);
  addLine(const Offset(332, 340), const Offset(335, 346), count: 6);
  addQuad(
    const Offset(316, 324),
    const Offset(327, 326),
    const Offset(336, 331),
    count: 18,
  );
  // Neck & collarbone
  addCubic(
    const Offset(322, 408),
    const Offset(316, 424),
    const Offset(314, 438),
    const Offset(320, 452),
    count: 22,
  );

  // Multi-layered flowing hair (left lover)
  addCubic(
    const Offset(310, 292),
    const Offset(274, 268),
    const Offset(224, 282),
    const Offset(196, 330),
    count: 50,
  );
  addCubic(
    const Offset(196, 330),
    const Offset(176, 386),
    const Offset(172, 454),
    const Offset(184, 528),
    count: 50,
  );
  addCubic(
    const Offset(284, 282),
    const Offset(240, 294),
    const Offset(212, 346),
    const Offset(206, 420),
    count: 42,
  );
  addCubic(
    const Offset(206, 420),
    const Offset(200, 488),
    const Offset(212, 548),
    const Offset(224, 602),
    count: 40,
  );
  addCubic(
    const Offset(260, 296),
    const Offset(228, 330),
    const Offset(222, 390),
    const Offset(234, 452),
    count: 35,
  );

  // Left shoulder, back & flowing dress
  addCubic(
    const Offset(286, 424),
    const Offset(254, 452),
    const Offset(236, 506),
    const Offset(230, 578),
    count: 45,
  );
  addCubic(
    const Offset(230, 578),
    const Offset(214, 668),
    const Offset(194, 768),
    const Offset(178, 875),
    count: 60,
  );
  addQuad(
    const Offset(178, 875),
    const Offset(252, 896),
    const Offset(326, 875),
    count: 36,
  );
  // Dress folds
  addCubic(
    const Offset(256, 610),
    const Offset(246, 700),
    const Offset(236, 790),
    const Offset(224, 880),
    count: 40,
  );
  addCubic(
    const Offset(290, 620),
    const Offset(288, 705),
    const Offset(284, 795),
    const Offset(280, 882),
    count: 40,
  );
  // Feet
  addQuad(
    const Offset(238, 882),
    const Offset(246, 912),
    const Offset(262, 918),
    count: 16,
  );
  addQuad(
    const Offset(292, 882),
    const Offset(300, 912),
    const Offset(316, 918),
    count: 16,
  );

  // Front torso (bust, waist, skirt)
  addCubic(
    const Offset(320, 452),
    const Offset(338, 496),
    const Offset(334, 555),
    const Offset(320, 618),
    count: 45,
  );
  addCubic(
    const Offset(320, 618),
    const Offset(334, 705),
    const Offset(334, 795),
    const Offset(326, 875),
    count: 55,
  );

  // Left lover's arm reaching to hold hands + fingers
  addCubic(
    const Offset(274, 462),
    const Offset(304, 496),
    const Offset(334, 518),
    const Offset(356, 526),
    count: 32,
  );
  addCubic(
    const Offset(270, 486),
    const Offset(300, 514),
    const Offset(330, 534),
    const Offset(354, 540),
    count: 30,
  );

  // --- RIGHT LOVER (Man, slightly taller, facing left) ---
  // Forehead -> brow -> nose -> lips -> chin -> jaw
  addCubic(
    const Offset(410, 268),
    const Offset(396, 284),
    const Offset(386, 304),
    const Offset(382, 316),
    count: 26,
  );
  addCubic(
    const Offset(382, 316),
    const Offset(376, 325),
    const Offset(368, 332),
    const Offset(375, 338),
    count: 20,
  );
  addQuad(
    const Offset(375, 338),
    const Offset(380, 341),
    const Offset(379, 345),
    count: 12,
  );
  addCubic(
    const Offset(379, 345),
    const Offset(372, 348),
    const Offset(373, 353),
    const Offset(380, 356),
    count: 16,
  );
  addCubic(
    const Offset(380, 356),
    const Offset(374, 360),
    const Offset(377, 365),
    const Offset(383, 367),
    count: 16,
  );
  addCubic(
    const Offset(383, 367),
    const Offset(378, 375),
    const Offset(384, 384),
    const Offset(396, 388),
    count: 20,
  );
  // Jawline & ear
  addCubic(
    const Offset(396, 388),
    const Offset(416, 382),
    const Offset(436, 366),
    const Offset(446, 342),
    count: 28,
  );
  addCubic(
    const Offset(446, 326),
    const Offset(456, 332),
    const Offset(456, 348),
    const Offset(446, 354),
    count: 16,
  );
  // Eye & eyebrow
  addQuad(
    const Offset(398, 312),
    const Offset(389, 317),
    const Offset(383, 320),
    count: 16,
  );
  addQuad(
    const Offset(404, 302),
    const Offset(393, 304),
    const Offset(384, 309),
    count: 18,
  );
  // Neck
  addCubic(
    const Offset(398, 388),
    const Offset(404, 404),
    const Offset(406, 420),
    const Offset(400, 440),
    count: 22,
  );

  // Hair on top & back (right lover)
  addCubic(
    const Offset(410, 268),
    const Offset(438, 246),
    const Offset(478, 256),
    const Offset(496, 296),
    count: 42,
  );
  addCubic(
    const Offset(496, 296),
    const Offset(506, 334),
    const Offset(488, 372),
    const Offset(456, 392),
    count: 36,
  );
  addCubic(
    const Offset(426, 272),
    const Offset(452, 268),
    const Offset(474, 288),
    const Offset(478, 322),
    count: 28,
  );

  // Right shoulder, back & coat
  addCubic(
    const Offset(446, 398),
    const Offset(482, 428),
    const Offset(500, 486),
    const Offset(504, 560),
    count: 45,
  );
  addCubic(
    const Offset(504, 560),
    const Offset(508, 665),
    const Offset(504, 775),
    const Offset(494, 875),
    count: 60,
  );
  addQuad(
    const Offset(494, 875),
    const Offset(444, 892),
    const Offset(396, 875),
    count: 32,
  );
  // Coat / trouser center line & feet
  addCubic(
    const Offset(448, 620),
    const Offset(448, 705),
    const Offset(446, 795),
    const Offset(444, 882),
    count: 40,
  );
  addQuad(
    const Offset(416, 880),
    const Offset(408, 912),
    const Offset(394, 918),
    count: 16,
  );
  addQuad(
    const Offset(468, 880),
    const Offset(460, 912),
    const Offset(446, 918),
    count: 16,
  );

  // Front torso
  addCubic(
    const Offset(400, 440),
    const Offset(386, 490),
    const Offset(390, 555),
    const Offset(396, 625),
    count: 45,
  );
  addCubic(
    const Offset(396, 625),
    const Offset(392, 710),
    const Offset(394, 795),
    const Offset(396, 875),
    count: 55,
  );

  // Right lover's arm reaching to hold hands
  addCubic(
    const Offset(450, 446),
    const Offset(420, 488),
    const Offset(390, 512),
    const Offset(364, 526),
    count: 32,
  );
  addCubic(
    const Offset(454, 472),
    const Offset(422, 506),
    const Offset(392, 528),
    const Offset(366, 540),
    count: 30,
  );
  // Clasped hands & fingers
  addQuad(
    const Offset(352, 522),
    const Offset(360, 516),
    const Offset(368, 524),
    count: 14,
  );
  addQuad(
    const Offset(352, 540),
    const Offset(360, 548),
    const Offset(368, 540),
    count: 14,
  );

  // Glowing heart between them
  const hx = 360.0;
  const hy = 460.0;
  for (double a = 0; a < 2 * pi; a += 0.08) {
    final x = 16 * pow(sin(a), 3);
    final y = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a));
    pts.add(_ContourPoint(
      x: hx + x * 2.0 + (r.nextDouble() - 0.5) * 1.0,
      y: hy + y * 2.0 + (r.nextDouble() - 0.5) * 1.0,
      colorIndex: pts.length % 5,
      phase: r.nextDouble() * 2 * pi,
      hasSparkle: r.nextInt(8) == 0,
    ));
  }

  // Ambient snowflake dust around the couple
  for (var i = 0; i < 95; i++) {
    final ang = r.nextDouble() * 2 * pi;
    final dist = 90 + r.nextDouble() * 270;
    pts.add(_ContourPoint(
      x: 360 + cos(ang) * dist,
      y: 520 + sin(ang) * dist * 1.25,
      colorIndex: r.nextInt(5),
      phase: r.nextDouble() * 2 * pi,
      hasSparkle: r.nextInt(4) == 0,
    ));
  }

  return pts;
}

class LoversSparkleScene extends StatefulWidget {
  const LoversSparkleScene({super.key});

  @override
  State<LoversSparkleScene> createState() => _LoversSparkleSceneState();
}

class _LoversSparkleSceneState extends State<LoversSparkleScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_ContourPoint> _points;

  @override
  void initState() {
    super.initState();
    _points = _generateLoversContourPoints(Random(42));
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _c.reset();
        _c.repeat();
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _LoversSparklePainter(_c, _points),
        ),
      ),
    );
  }
}

class _LoversSparklePainter extends CustomPainter {
  final Animation<double> anim;
  final List<_ContourPoint> points;
  _LoversSparklePainter(this.anim, this.points) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final s = min(size.width / kW, size.height / kH);
    canvas.save();
    canvas.translate((size.width - kW * s) / 2, (size.height - kH * s) / 2);
    canvas.scale(s);

    final t = anim.value;
    final pulse = _heartbeatPulse(t * 8);

    const waveCount = 4;
    for (var i = 0; i < waveCount; i++) {
      final p = ((t * 2.0 + i / waveCount) % 1.0);
      final scale =
          ui.lerpDouble(5.0, 22.0, Curves.easeOutCubic.transform(p))! *
              (1.0 + 0.12 * pulse);
      final alpha = (p < 0.15 ? p / 0.15 : (p > 0.7 ? (1.0 - p) / 0.3 : 1.0))
          .clamp(0.0, 1.0);
      _paintSparkleHeart(
        canvas,
        kW / 2,
        520,
        scale,
        t * 8,
        alpha * 0.9,
        i,
        pulse,
        steps: 44,
      );
    }

    _drawFloatingSideHearts(canvas, t * 8, 0.95, pulse);
    _paintSparkleHeart(
      canvas,
      360,
      460,
      2.8 * (1.0 + 0.15 * pulse),
      t * 8,
      0.95,
      2,
      pulse,
      steps: 32,
    );
    _paintSparkleHeart(
      canvas,
      360,
      230,
      1.8 * (1.0 + 0.12 * pulse),
      t * 8,
      0.9,
      3,
      pulse,
      steps: 24,
    );

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.8;

    final dot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    for (final p in points) {
      final shimmer = sin(t * 2 * pi * 3 + p.phase);
      final alpha =
          (0.72 + 0.28 * shimmer).clamp(0.2, 1.0) * (0.88 + 0.12 * pulse);
      final c = palette[p.colorIndex];

      glow.color = _col(c, 0.12 * alpha);
      canvas.drawCircle(Offset(p.x, p.y), 4.2, glow);

      dot.color = _col(c, 0.95 * alpha);
      canvas.drawCircle(Offset(p.x, p.y), 1.15, dot);

      if (p.hasSparkle && alpha > 0.6) {
        _drawSparkle(canvas, p.x, p.y, c, 3.4, alpha);
      }
    }

    final tp = TextPainter(
      text: const TextSpan(
        text: 'Two Souls, One Heart.',
        style: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: ['Times New Roman', 'serif'],
          fontStyle: FontStyle.italic,
          fontSize: 32,
          color: Color(0xFFFDE8F2),
          shadows: [Shadow(color: Color(0xCCFFA5CD), blurRadius: 16)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((kW - tp.width) / 2, kH - 110));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LoversSparklePainter old) => false;
}

class _VortexParticle {
  final double targetX, targetY;
  final int colorIndex;
  final double a0, r0, speed, wob, phase, delay;
  final bool hasSparkle;

  _VortexParticle({
    required this.targetX,
    required this.targetY,
    required this.colorIndex,
    required this.a0,
    required this.r0,
    required this.speed,
    required this.wob,
    required this.phase,
    required this.delay,
    required this.hasSparkle,
  });
}

class LoversVortexScene extends StatefulWidget {
  const LoversVortexScene({super.key});

  @override
  State<LoversVortexScene> createState() => _LoversVortexSceneState();
}

class _LoversVortexSceneState extends State<LoversVortexScene>
    with TickerProviderStateMixin {
  late final AnimationController _swirl;
  late final AnimationController _gatherCtrl;
  late final Animation<double> _gather;
  late final List<_VortexParticle> _particles;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final r = Random(42);
    final contours = _generateLoversContourPoints(r);

    _particles = contours.map((cp) {
      return _VortexParticle(
        targetX: cp.x,
        targetY: cp.y,
        colorIndex: cp.colorIndex,
        a0: r.nextDouble() * 2 * pi,
        r0: 0.15 + r.nextDouble() * 0.9,
        speed: 1.0 + r.nextInt(3),
        wob: 1.0 + r.nextInt(3),
        phase: cp.phase,
        delay: r.nextDouble() * 0.35,
        hasSparkle: cp.hasSparkle,
      );
    }).toList();

    _swirl =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat();

    _gatherCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 6));
    _gather =
        CurvedAnimation(parent: _gatherCtrl, curve: Curves.easeInOutCubic);

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) _gatherCtrl.forward();
    });
  }

  void _restart() {
    _gatherCtrl.value = 0;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _swirl.dispose();
    _gatherCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _restart,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          SizedBox.expand(
            child: CustomPaint(
              painter: _LoversVortexPainter(_swirl, _gather, _particles),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 600),
                opacity: _gatherCtrl.value > 0.8 ? 1.0 : 0.0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: const Text(
                    '✨ Qor parchalari qayta sochilib shakllanishi uchun ekranga bosing',
                    style: TextStyle(
                      color: Color(0xFFF4F8FF),
                      fontSize: 13,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoversVortexPainter extends CustomPainter {
  final Animation<double> swirl;
  final Animation<double> gather;
  final List<_VortexParticle> particles;

  _LoversVortexPainter(this.swirl, this.gather, this.particles)
      : super(repaint: Listenable.merge([swirl, gather]));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final s = min(size.width / kW, size.height / kH);
    canvas.save();
    canvas.translate((size.width - kW * s) / 2, (size.height - kH * s) / 2);
    canvas.scale(s);

    final t = swirl.value;
    final g = gather.value;
    final pulse = _heartbeatPulse(t * 12);

    const cx = kW / 2;
    const cy = 520.0;

    if (g > 0.2) {
      final hAlpha = ((g - 0.2) / 0.8).clamp(0.0, 1.0);
      const waveCount = 4;
      for (var i = 0; i < waveCount; i++) {
        final p = ((t * 2.5 + i / waveCount) % 1.0);
        final scale =
            ui.lerpDouble(4.5, 22.0, Curves.easeOutCubic.transform(p))! *
                (1.0 + 0.12 * pulse);
        final a = (p < 0.15 ? p / 0.15 : (p > 0.7 ? (1.0 - p) / 0.3 : 1.0))
            .clamp(0.0, 1.0);
        _paintSparkleHeart(
          canvas,
          cx,
          cy,
          scale,
          t * 12,
          a * hAlpha * 0.9,
          i,
          pulse,
          steps: 44,
        );
      }
      _drawFloatingSideHearts(canvas, t * 12, hAlpha * 0.9, pulse);
      _paintSparkleHeart(
        canvas,
        360,
        460,
        2.8 * (1.0 + 0.14 * pulse),
        t * 12,
        hAlpha * 0.95,
        2,
        pulse,
        steps: 32,
      );
      _paintSparkleHeart(
        canvas,
        360,
        230,
        1.8 * (1.0 + 0.12 * pulse),
        t * 12,
        hAlpha * 0.95,
        1,
        pulse,
        steps: 24,
      );
    }

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.5;
    final dot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    for (final p in particles) {
      final ang = p.a0 + t * 2 * pi * p.speed;
      final rr = p.r0 * (1 + 0.08 * sin(t * 2 * pi * p.wob + p.phase));
      final swirlX = cx + cos(ang) * rr * (kW * 0.7);
      final swirlY = cy + sin(ang) * rr * (kH * 0.42);

      final localG = ((g - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      final easeG = Curves.easeInOutCubic.transform(localG);

      final spiralX = (1.0 - easeG) * sin(easeG * pi * 3.5 + p.phase) * 32.0;
      final spiralY = (1.0 - easeG) * cos(easeG * pi * 3.0 + p.phase) * 22.0;

      final shimmerX = easeG * sin(t * 2 * pi * 2.5 + p.phase) * 0.8;
      final shimmerY = easeG * cos(t * 2 * pi * 2.0 + p.phase) * 0.8;

      final currentX =
          ui.lerpDouble(swirlX, p.targetX, easeG)! + spiralX + shimmerX;
      final currentY =
          ui.lerpDouble(swirlY, p.targetY, easeG)! + spiralY + shimmerY;

      final c = palette[p.colorIndex];
      final alpha = (0.6 + 0.4 * easeG + 0.15 * sin(t * 2 * pi * 3 + p.phase))
          .clamp(0.2, 1.0);

      glow.color = _col(c, 0.12 * alpha);
      canvas.drawCircle(Offset(currentX, currentY), 4.0, glow);

      dot.color = _col(c, 0.95 * alpha);
      canvas.drawCircle(Offset(currentX, currentY), 1.2, dot);

      if (p.hasSparkle && easeG > 0.4 && alpha > 0.6) {
        _drawSparkle(canvas, currentX, currentY, c, 3.2 * easeG, alpha);
      }
    }

    if (g > 0.35) {
      final tAlpha = ((g - 0.35) / 0.65).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: 'Two Souls, One Heart.',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontFamilyFallback: const ['Times New Roman', 'serif'],
            fontStyle: FontStyle.italic,
            fontSize: 32,
            color: Color.fromRGBO(253, 232, 242, tAlpha),
            shadows: [
              Shadow(
                color: Color.fromRGBO(255, 165, 205, 0.75 * tAlpha),
                blurRadius: 18 + 6 * pulse,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((kW - tp.width) / 2, kH - 110));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LoversVortexPainter old) => true;
}
