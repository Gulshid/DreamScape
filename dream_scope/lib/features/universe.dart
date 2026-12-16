import 'dart:math' as m;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../domain/dream.dart';
import 'detail.dart';

class Universe extends StatefulWidget {
  final List<Dream> dreams;
  const Universe({super.key, required this.dreams});
  @override
  State<Universe> createState() => _UniverseState();
}

class _UniverseState extends State<Universe>
    with SingleTickerProviderStateMixin {
  late final AnimationController anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  )..repeat();
  double rotation = 0, tilt = .2, zoom = 1;
  bool flat = false;
  double startZoom = 1;
  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  List<Offset> positions(Size s) {
    final n = widget.dreams.length;
    return List.generate(n, (i) {
      final a = i * 2.399963 + rotation;
      final rad = .36 * m.sqrt((i + .7) / (n == 0 ? 1 : n));
      final z = flat ? 0.0 : m.sin(i * 1.7 + rotation) * .24;
      final perspective = flat ? 1.0 : 1 / (1 + z);
      final point = Offset(
        s.width / 2 + m.cos(a) * s.shortestSide * rad * zoom * perspective,
        s.height / 2 +
            (m.sin(a) * rad * (flat ? 1 : m.cos(tilt)) + z * m.sin(tilt)) *
                s.shortestSide *
                zoom *
                perspective,
      );
      final margin = m.min(30.0, s.shortestSide / 2);
      return Offset(point.dx.clamp(margin, s.width - margin).toDouble(), point.dy.clamp(margin, s.height - margin).toDouble());
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                flat ? 'Constellation' : 'Dream universe',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: 'Switch view',
              onPressed: () => setState(() => flat = !flat),
              icon: Icon(flat ? Icons.public : Icons.hub_outlined),
            ),
            IconButton(
              tooltip: 'Reset view',
              onPressed: () => setState(() {
                rotation = 0;
                tilt = .2;
                zoom = 1;
              }),
              icon: const Icon(Icons.restart_alt),
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text('Drag to orbit · pinch to zoom · tap a memory', style: TextStyle(color: muted)),
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, c) {
            final size = Size(c.maxWidth, c.maxHeight);
            final pts = positions(size);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (_) => startZoom = zoom,
              onScaleUpdate: (d) => setState(() {
                if (d.pointerCount > 1) {
                  zoom = (startZoom * d.scale).clamp(.6, 1.7).toDouble();
                } else {
                  rotation = (rotation + d.focalPointDelta.dx * .008) % (2 * m.pi);
                  tilt = (tilt + d.focalPointDelta.dy * .006).clamp(-1.2, 1.2).toDouble();
                }
              }),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedBuilder(
                    animation: anim,
                    builder: (_, __) => CustomPaint(
                      painter: _Stars(anim.value, pts, widget.dreams),
                    ),
                  ),
                  if (widget.dreams.isEmpty)
                    const Center(
                      child: Text('Your universe awaits its first dream.'),
                    ),
                  for (var i = 0; i < pts.length; i++)
                    Positioned(
                      left: pts[i].dx - 24,
                      top: pts[i].dy - 24,
                      child: Semantics(
                        button: true,
                        label: widget.dreams[i].title,
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DreamDetail(id: widget.dreams[i].id),
                            ),
                          ),
                          child: Tooltip(
                            message: widget.dreams[i].title,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    realmColor(widget.dreams[i].realm),
                                    realmColor(widget.dreams[i].realm)
                                        .withValues(alpha: .18),
                                    Colors.transparent,
                                  ],
                                ),
                                border: Border.all(
                                  color: realmColor(widget.dreams[i].realm)
                                      .withValues(alpha: .7),
                                ),
                              ),
                              child: Icon(realmIcon(widget.dreams[i].realm), size: 18),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          Expanded(child: Text('${widget.dreams.length} memories · ${widget.dreams.fold<int>(0, (n,d) => n+d.portals.length) ~/ 2} portals', style: const TextStyle(color: muted, fontSize: 12))),
          Text('${(zoom * 100).round()}%', style: const TextStyle(color: aurora)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            const Icon(Icons.zoom_out),
            Expanded(
              child: Slider(
                value: zoom.clamp(.6, 1.7).toDouble(),
                min: .6,
                max: 1.7,
                onChanged: (v) =>
                    setState(() => zoom = v.clamp(.6, 1.7).toDouble()),
              ),
            ),
            const Icon(Icons.zoom_in),
          ],
        ),
      ),
    ],
  );
}

class _Stars extends CustomPainter {
  final double t;
  final List<Offset> points;
  final List<Dream> dreams;
  _Stars(this.t, this.points, this.dreams);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint();
    final r = m.Random(12);
    if (s.isEmpty) return;
    final center = Offset(s.width / 2, s.height / 2);
    c.drawRect(Offset.zero & s, p..shader = RadialGradient(colors: [lavender.withValues(alpha: .13), ink]).createShader(Offset.zero & s));
    p.shader = null;
    for (var i = 1; i <= 4; i++) {
      c.drawOval(Rect.fromCenter(center: center, width: s.shortestSide * i / 4, height: s.shortestSide * i / 5), p..style = PaintingStyle.stroke..strokeWidth = .7..color = lavender.withValues(alpha: .12));
    }
    p.style = PaintingStyle.fill;
    for (int i = 0; i < 130; i++) {
      final pos = Offset(r.nextDouble() * s.width, r.nextDouble() * s.height);
      c.drawCircle(
        pos,
        .5 + r.nextDouble(),
        p
          ..color = Colors.white.withValues(
            alpha: .15 + .45 * (.5 + .5 * m.sin(t * 2 * m.pi + i)),
          ),
      );
    }
    for (int i = 0; i < points.length; i++) {
      for (final link in dreams[i].portals) {
        final j = dreams.indexWhere((d) => d.id == link);
        if (j <= i) continue;
        final a = points[i], b = points[j];
        final path = Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(
            (a.dx + b.dx) / 2 + 20,
            (a.dy + b.dy) / 2 - 30,
            b.dx,
            b.dy,
          );
        c.drawPath(
          path,
          p
            ..color = aurora.withValues(alpha: .45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        p.style = PaintingStyle.fill;
        final metrics = path.computeMetrics();
        if (metrics.isEmpty) continue;
        final metric = metrics.first;
        final pos = metric.getTangentForOffset(metric.length * t)?.position;
        if (pos != null) c.drawCircle(pos, 3, p..color = aurora);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Stars old) => true;
}
