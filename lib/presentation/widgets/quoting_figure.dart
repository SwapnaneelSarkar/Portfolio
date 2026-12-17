import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';

/// Cover drawing for the AI quoting case study: a quote on a track, passing
/// through the six checks that gate it. At rest it has cleared four; when
/// [active] it runs through the last two.
///
/// A single-weight isometric line figure with no labels or colour. Checks
/// the quote has cleared are drawn in ink, the rest stay faint.
class QuotingFigure extends StatefulWidget {
  final bool active;

  /// What the figure sits on; hidden lines are covered with it. Always light,
  /// like the logo covers it sits beside.
  final Color paper;

  const QuotingFigure({super.key, required this.active, required this.paper});

  @override
  State<QuotingFigure> createState() => _QuotingFigureState();
}

class _QuotingFigureState extends State<QuotingFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _travel = AnimationController(
    vsync: this,
    value: widget.active ? 1 : 0,
  );

  @override
  void didUpdateWidget(QuotingFigure old) {
    super.didUpdateWidget(old);
    if (old.active == widget.active) return;
    final target = widget.active ? 1.0 : 0.0;
    if (AppMotion.reduce(context)) {
      _travel.value = target;
      return;
    }
    // animateTo starts from wherever the quote is, so leaving mid-run turns
    // it around instead of restarting.
    _travel.animateTo(
      target,
      duration: widget.active
          ? const Duration(milliseconds: 520)
          : AppMotion.reveal,
      curve: AppMotion.enter,
    );
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Line drawing of a quote passing through six checks',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _QuotingPainter(
            travel: _travel,
            ink: Palette.light.text,
            faint: Color.lerp(widget.paper, Palette.light.text, 0.24)!,
            paper: widget.paper,
          ),
        ),
      ),
    );
  }
}

class _QuotingPainter extends CustomPainter {
  final Animation<double> travel;
  final Color ink;
  final Color faint;
  final Color paper;

  _QuotingPainter({
    required this.travel,
    required this.ink,
    required this.faint,
    required this.paper,
  }) : super(repaint: travel);

  // World units: x runs along the track, y across it, z up.
  static const _checks = 6;
  static const _firstCheck = 30.0;
  static const _spacing = 39.0;
  static const _trackEnd = 276.0;
  static const _quoteLength = 29.0;
  static const _quoteZ = 8.0;

  // Extents of the projected figure, used to centre and scale it.
  static const _bounds = Rect.fromLTRB(-8, -30, 268, 68);

  static Offset _iso(double x, double y, double z) =>
      Offset((x - y) * 0.95, (x + y) * 0.24 - z);

  static double _checkX(int i) => _firstCheck + i * _spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width * 0.86 / _bounds.width,
      size.height * 0.8 / _bounds.height,
    );
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-_bounds.center.dx, -_bounds.center.dy);

    final fill = Paint()..color = paper;
    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 / scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final y in const [-8.0, 8.0]) {
      canvas.drawLine(_iso(0, y, 0), _iso(_trackEnd, y, 0), line(faint));
    }

    // Front edge of the quote: waiting between checks four and five, then
    // clear of check six.
    const clear = _quoteLength + 5;
    final rest = _checkX(3) + clear;
    final end = _checkX(_checks - 1) + clear;
    final front = rest + (end - rest) * travel.value;

    // Far to near, so each check hides what stands behind it.
    var from = -40.0;
    for (var i = 0; i < _checks; i++) {
      final x = _checkX(i);
      _paintQuote(canvas, front, from, x, fill, line(ink));
      final cleared = ((front - x) / 10).clamp(0.0, 1.0);
      _paintCheck(canvas, x, fill, line(Color.lerp(faint, ink, cleared)!));
      from = x;
    }
    _paintQuote(canvas, front, from, _trackEnd + 60, fill, line(ink));
    canvas.restore();
  }

  /// The part of the quote between [from] and [to] along the track.
  void _paintQuote(
    Canvas canvas,
    double front,
    double from,
    double to,
    Paint fill,
    Paint stroke,
  ) {
    final back = front - _quoteLength;
    if (front <= from || back >= to) return;

    canvas.save();
    canvas.clipPath(
      Path()
        ..addPolygon([
          _iso(from, -60, _quoteZ),
          _iso(to, -60, _quoteZ),
          _iso(to, 60, _quoteZ),
          _iso(from, 60, _quoteZ),
        ], true),
    );
    for (final z in const [_quoteZ - 1.8, _quoteZ]) {
      final sheet = _roundedQuad(
        (u, v) => _iso(back + u * _quoteLength, -9 + v * 18, z),
        _quoteLength,
        18,
        3,
      );
      canvas
        ..drawPath(sheet, fill)
        ..drawPath(sheet, stroke);
    }
    // Line items, then a shorter one for the total.
    for (final (offset, width) in const [(7.0, 11.0), (12.5, 11.0), (22.0, 6.0)]) {
      final x = back + offset;
      canvas.drawLine(
        _iso(x, 5.5, _quoteZ),
        _iso(x, 5.5 - width, _quoteZ),
        stroke,
      );
    }
    canvas.restore();
  }

  /// One check: a rounded arch standing across the track.
  void _paintCheck(Canvas canvas, double x, Paint fill, Paint stroke) {
    const depth = 4.0;
    final far = _arch(x - depth / 2);
    final near = _arch(x + depth / 2);
    canvas
      ..drawPath(far, fill)
      ..drawPath(far, stroke);
    for (var d = 1.0; d < depth; d++) {
      canvas.drawPath(_arch(x - depth / 2 + d), fill);
    }
    canvas
      ..drawPath(near, fill)
      ..drawPath(near, stroke)
      ..drawLine(
        _iso(x - depth / 2, 17, 0),
        _iso(x + depth / 2, 17, 0),
        stroke,
      );
  }

  static Path _arch(double x) {
    const outer = 17.0, inner = 12.5, top = 34.0, under = 29.5;
    const r = 7.0, ri = 3.0;
    Offset at(double y, double z) => _iso(x, y, z);
    final path = Path();
    void move(Offset o) => path.moveTo(o.dx, o.dy);
    void to(Offset o) => path.lineTo(o.dx, o.dy);
    void corner(Offset c, Offset o) =>
        path.conicTo(c.dx, c.dy, o.dx, o.dy, math.sqrt1_2);
    move(at(outer, 0));
    to(at(outer, top - r));
    corner(at(outer, top), at(outer - r, top));
    to(at(-outer + r, top));
    corner(at(-outer, top), at(-outer, top - r));
    to(at(-outer, 0));
    to(at(-inner, 0));
    to(at(-inner, under - ri));
    corner(at(-inner, under), at(-inner + ri, under));
    to(at(inner - ri, under));
    corner(at(inner, under), at(inner, under - ri));
    to(at(inner, 0));
    path.close();
    return path;
  }

  /// A [w] × [h] rounded rectangle drawn through [map], which takes 0–1
  /// coordinates to the page.
  static Path _roundedQuad(
    Offset Function(double u, double v) map,
    double w,
    double h,
    double r,
  ) {
    final ru = r / w, rv = r / h;
    final path = Path();
    final start = map(ru, 0);
    path.moveTo(start.dx, start.dy);
    void side(Offset end, Offset c, Offset turn) {
      path
        ..lineTo(end.dx, end.dy)
        ..conicTo(c.dx, c.dy, turn.dx, turn.dy, math.sqrt1_2);
    }

    side(map(1 - ru, 0), map(1, 0), map(1, rv));
    side(map(1, 1 - rv), map(1, 1), map(1 - ru, 1));
    side(map(ru, 1), map(0, 1), map(0, 1 - rv));
    side(map(0, rv), map(0, 0), map(ru, 0));
    return path..close();
  }

  @override
  bool shouldRepaint(_QuotingPainter old) =>
      old.ink != ink || old.faint != faint || old.paper != paper;
}
