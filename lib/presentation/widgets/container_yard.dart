import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/freight.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/widgets/effects.dart';
import 'package:portfolio/presentation/widgets/project_sheet.dart';

/// The products as a stack of shipping containers, with the lead project on
/// the crane. Pointing at one lifts it (and whatever rests on it); selecting
/// it opens the product.
class ContainerYard extends StatefulWidget {
  const ContainerYard({super.key});

  @override
  State<ContainerYard> createState() => _ContainerYardState();
}

/// Where a container sits: column along the stack, and layer up.
class _Slot {
  final ProjectEntry project;
  final String stencil;
  final int column;
  final int layer;

  const _Slot(this.project, this.stencil, this.column, this.layer);

  bool get onCrane => layer == 3;
}

class _ContainerYardState extends State<ContainerYard>
    with TickerProviderStateMixin {
  static final List<_Slot> _slots = () {
    const shipped = PortfolioContent.projects;
    ProjectEntry named(String start) =>
        shipped.firstWhere((p) => p.title.startsWith(start));
    // Bottom layer first, so later containers paint over earlier ones.
    return [
      _Slot(named('APKMaker'), 'APKMAKER', 0, 0),
      _Slot(named('Grape'), 'GRAPE', 1, 0),
      _Slot(named('Bird'), 'BIRD', 2, 0),
      _Slot(named('PortfolioHub'), 'PORTFOLIOHUB', 0, 1),
      _Slot(named('MindMark'), 'MINDMARK', 1, 1),
      _Slot(named('Vorizon'), 'VORIZON', 2, 1),
      _Slot(named('CodeContext'), 'CODECONTEXT', 0, 2),
      const _Slot(PortfolioContent.flagship, 'CONTROL LAYER', 1, 3),
    ];
  }();

  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final List<AnimationController> _lift = [
    for (final _ in _slots)
      AnimationController(vsync: this, duration: AppMotion.base),
  ];
  int? _active;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduce(context)) {
      _arrive.value = 1;
    } else if (!_started) {
      _arrive.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _arrive.dispose();
    for (final c in _lift) {
      c.dispose();
    }
    super.dispose();
  }

  void _point(int? index) {
    if (index == _active) return;
    setState(() => _active = index);
    for (var i = 0; i < _slots.length; i++) {
      final target = _lifted(i) ? 1.0 : 0.0;
      if (AppMotion.reduce(context)) {
        _lift[i].value = target;
      } else {
        _lift[i].animateTo(target, curve: AppMotion.enter);
      }
    }
  }

  /// The active container goes up with everything stacked on it.
  bool _lifted(int i) {
    final active = _active;
    if (active == null) return false;
    final a = _slots[active], s = _slots[i];
    if (a.onCrane || s.onCrane) return i == active;
    return s.column == a.column && s.layer >= a.layer;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final active = _active == null ? null : _slots[_active!].project;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final yard = _Yard(constraints.biggest);
              return CursorTilt(
                child: MouseRegion(
                  cursor:
                      active == null
                          ? MouseCursor.defer
                          : SystemMouseCursors.click,
                  onHover: (e) => _point(yard.hit(e.localPosition, _slots)),
                  onExit: (_) => _point(null),
                  child: GestureDetector(
                    onTapUp: (d) {
                      final i = yard.hit(d.localPosition, _slots);
                      if (i != null) {
                        showProjectSheet(context, _slots[i].project);
                      }
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _YardPainter(
                          yard: yard,
                          slots: _slots,
                          arrive: _arrive,
                          lift: _lift,
                          ground: p.text,
                          onOpen:
                              (project) => showProjectSheet(context, project),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Fixed height, so reading one label never moves the next.
        SizedBox(
          height: 40,
          child: Text.rich(
            TextSpan(
              text: active?.title ?? 'Eight products, one container each',
              style: AppText.ui(
                size: 14,
                weight: FontWeight.w600,
                color: p.text,
              ),
              children: [
                TextSpan(
                  text:
                      active == null
                          ? '\nPick one up to see what is inside'
                          : '\n${active.status}${active.period == null ? '' : ', ${active.period}'}',
                  style: AppText.ui(size: 13, color: p.textMuted),
                ),
              ],
            ),
            maxLines: 2,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// Isometric geometry shared by painting and pointing.
class _Yard {
  static const length = 104.0, width = 44.0, height = 44.0, gap = 5.0;
  static const _pitch = length + gap;
  static const _raise = 12.0;

  /// The crane holds its load this far above the layer below.
  static const _craneZ = height * 2 + 30;
  static const _bounds = Rect.fromLTRB(-58, -152, 294, 196);

  final double scale;
  final Offset origin;

  factory _Yard(Size size) {
    final scale = math.min(
      size.width / _bounds.width,
      size.height / _bounds.height,
    );
    return _Yard._(
      scale,
      Offset(size.width / 2, size.height / 2) - _bounds.center * scale,
    );
  }

  const _Yard._(this.scale, this.origin);

  static Offset iso(double x, double y, double z) =>
      Offset((x - y) * 0.866, (x + y) * 0.5 - z);

  static double xOf(_Slot s) => s.column * _pitch;
  static double zOf(_Slot s) => s.onCrane ? _craneZ : s.layer * height;

  static Path _quad(Offset a, Offset b, Offset c, Offset d) =>
      Path()..addPolygon([a, b, c, d], true);

  static Path top(double x, double z) => _quad(
    iso(x, 0, z + height),
    iso(x + length, 0, z + height),
    iso(x + length, width, z + height),
    iso(x, width, z + height),
  );

  static Path side(double x, double z) => _quad(
    iso(x, width, z),
    iso(x + length, width, z),
    iso(x + length, width, z + height),
    iso(x, width, z + height),
  );

  static Path end(double x, double z) => _quad(
    iso(x + length, 0, z),
    iso(x + length, width, z),
    iso(x + length, width, z + height),
    iso(x + length, 0, z + height),
  );

  /// Tested against the resting pose, so a lifted container can't slip out
  /// from under the pointer and flicker.
  int? hit(Offset local, List<_Slot> slots) {
    final p = (local - origin) / scale;
    for (var i = slots.length - 1; i >= 0; i--) {
      final x = xOf(slots[i]), z = zOf(slots[i]);
      if (top(x, z).contains(p) ||
          side(x, z).contains(p) ||
          end(x, z).contains(p)) {
        return i;
      }
    }
    return null;
  }

  Rect rectOf(_Slot s) {
    final x = xOf(s), z = zOf(s);
    final r = top(x, z)
        .getBounds()
        .expandToInclude(side(x, z).getBounds())
        .expandToInclude(end(x, z).getBounds());
    return Rect.fromLTRB(
      r.left * scale + origin.dx,
      r.top * scale + origin.dy,
      r.right * scale + origin.dx,
      r.bottom * scale + origin.dy,
    );
  }
}

class _YardPainter extends CustomPainter {
  final _Yard yard;
  final List<_Slot> slots;
  final Animation<double> arrive;
  final List<Animation<double>> lift;
  final Color ground;
  final void Function(ProjectEntry) onOpen;

  _YardPainter({
    required this.yard,
    required this.slots,
    required this.arrive,
    required this.lift,
    required this.ground,
    required this.onOpen,
  }) : super(repaint: Listenable.merge([arrive, ...lift]));

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      // The cable comes in from the top edge, not through what's above it.
      ..clipRect(Offset.zero & size)
      ..translate(yard.origin.dx, yard.origin.dy)
      ..scale(yard.scale);

    _paintGround(canvas);
    for (var i = 0; i < slots.length; i++) {
      // Each container lands a beat after the one before it.
      final start = i * 0.085;
      final t = AppMotion.enter.transform(
        ((arrive.value - start) / 0.4).clamp(0.0, 1.0),
      );
      if (t == 0) continue;
      final z =
          _Yard.zOf(slots[i]) + (1 - t) * 46 + lift[i].value * _Yard._raise;
      if (t < 1) {
        canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, t));
      }
      _paintContainer(canvas, slots[i], _Yard.xOf(slots[i]), z);
      if (t < 1) canvas.restore();
    }
    canvas.restore();
  }

  void _paintGround(Canvas canvas) {
    const l = _Yard._pitch * 3 - _Yard.gap, w = _Yard.width;
    Path slab(double grow) => _Yard._quad(
      _Yard.iso(-grow, -grow, 0),
      _Yard.iso(l + grow, -grow, 0),
      _Yard.iso(l + grow, w + grow, 0),
      _Yard.iso(-grow, w + grow, 0),
    );
    canvas.drawPath(slab(18), Paint()..color = ground.withValues(alpha: 0.06));
    // Painted bay markings, and the shade under the stack.
    canvas.drawPath(
      slab(12),
      Paint()
        ..color = ground.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawPath(
      slab(3),
      Paint()
        ..color = ground.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }

  void _paintContainer(Canvas canvas, _Slot slot, double x, double z) {
    const l = _Yard.length, w = _Yard.width, h = _Yard.height;
    final paint = Freight.of(slot.project);
    Color shade(double t) => Color.lerp(paint, const Color(0xFF0E1116), t)!;
    final edge =
        Paint()
          ..color = shade(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..strokeJoin = StrokeJoin.round;
    final rib =
        Paint()
          ..color = shade(0.2)
          ..strokeWidth = 1.1;

    canvas
      ..drawPath(
        _Yard.top(x, z),
        Paint()..color = Color.lerp(paint, Colors.white, 0.22)!,
      )
      ..drawPath(_Yard.side(x, z), Paint()..color = paint)
      ..drawPath(_Yard.end(x, z), Paint()..color = shade(0.24));

    // Corrugated side, stopping short of the rails top and bottom.
    for (var r = 6.0; r < l - 3; r += 6.5) {
      canvas.drawLine(
        _Yard.iso(x + r, w, z + 5),
        _Yard.iso(x + r, w, z + h - 5),
        rib,
      );
    }
    // Doors: the centre seam and two lock rods.
    final rod =
        Paint()
          ..color = shade(0.5)
          ..strokeWidth = 1;
    for (final y in const [10.0, 22.0, 34.0]) {
      canvas.drawLine(
        _Yard.iso(x + l, y, z + (y == 22 ? 0 : 4)),
        _Yard.iso(x + l, y, z + h - (y == 22 ? 0 : 4)),
        rod,
      );
    }
    _paintStencil(canvas, slot.stencil, paint, x, z);

    for (final face in [_Yard.top(x, z), _Yard.side(x, z), _Yard.end(x, z)]) {
      canvas.drawPath(face, edge);
    }
    if (slot.onCrane) _paintCables(canvas, x, z);
  }

  /// The name painted along the side, sheared into the container's plane.
  void _paintStencil(
    Canvas canvas,
    String text,
    Color paint,
    double x,
    double z,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.display(
          size: 17,
          color: Freight.lettering(paint),
          letterSpacing: 0,
          height: 1,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    final fit = math.min(1.0, (_Yard.length - 18) / painter.width);
    final at = _Yard.iso(x + 9, _Yard.width, z + _Yard.height / 2);
    canvas
      ..save()
      ..transform(
        (Matrix4.identity()
              ..setEntry(0, 0, 0.866 * fit)
              ..setEntry(1, 0, 0.5 * fit)
              ..setEntry(1, 1, fit)
              ..setEntry(0, 3, at.dx)
              ..setEntry(1, 3, at.dy))
            .storage,
      );
    // A plain patch behind the letters, the way real containers are marked.
    canvas.drawRect(
      Rect.fromLTWH(
        -3,
        -painter.height / 2 - 3,
        painter.width + 6,
        painter.height + 6,
      ),
      Paint()..color = paint,
    );
    painter.paint(canvas, Offset(0, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  void _paintCables(Canvas canvas, double x, double z) {
    const l = _Yard.length, w = _Yard.width, h = _Yard.height;
    final cable =
        Paint()
          ..color = ground.withValues(alpha: 0.55)
          ..strokeWidth = 1.1;
    final hook = _Yard.iso(x + l / 2, w / 2, z + h + 44);
    for (final (cx, cy) in const [
      (6.0, 4.0),
      (l - 6, 4.0),
      (6.0, w - 4),
      (l - 6, w - 4),
    ]) {
      canvas.drawLine(hook, _Yard.iso(x + cx, cy, z + h), cable);
    }
    canvas
      ..drawLine(hook, hook.translate(0, -400), cable..strokeWidth = 1.6)
      ..drawCircle(hook, 3, Paint()..color = ground);
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final s in slots)
          CustomPainterSemantics(
            rect: yard.rectOf(s),
            properties: SemanticsProperties(
              button: true,
              label: 'Open ${s.project.title}',
              textDirection: ui.TextDirection.ltr,
              onTap: () => onOpen(s.project),
            ),
          ),
      ];

  @override
  bool shouldRepaint(_YardPainter old) =>
      old.yard.scale != yard.scale ||
      old.yard.origin != yard.origin ||
      old.ground != ground;

  @override
  bool shouldRebuildSemantics(_YardPainter old) => shouldRepaint(old);
}
