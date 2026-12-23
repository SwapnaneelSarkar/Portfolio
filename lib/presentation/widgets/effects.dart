import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/assets.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/presentation/ui/primitives.dart';

/// Tilts [child] in 3D toward the cursor, so a flat drawing reads as an
/// object with depth. Still under reduced motion and on touch.
class CursorTilt extends StatefulWidget {
  final Widget child;

  /// Largest rotation, in radians, at the edge of the child.
  final double maxAngle;

  const CursorTilt({super.key, required this.child, this.maxAngle = 0.16});

  @override
  State<CursorTilt> createState() => _CursorTiltState();
}

class _CursorTiltState extends State<CursorTilt> {
  /// Cursor position from -1 to 1 on each axis; zero when it is away.
  Offset _lean = Offset.zero;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduce(context)) return widget.child;
    return MouseRegion(
      opaque: false,
      onHover: (e) {
        final size = context.size;
        if (size == null || size.isEmpty) return;
        setState(() {
          _lean = Offset(
            (e.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
            (e.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
          );
        });
      },
      onExit: (_) => setState(() => _lean = Offset.zero),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _lean),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        child: widget.child,
        builder: (context, lean, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0011)
            ..rotateX(-lean.dy * widget.maxAngle * 0.7)
            ..rotateY(lean.dx * widget.maxAngle),
          child: child,
        ),
      ),
    );
  }
}

/// The avatar drawn as a cloud of dots, one per sampled pixel. The dots fly
/// in on load, scatter away from the cursor and settle back.
///
/// Shows the plain [Avatar] until the image is decoded, and always under
/// reduced motion.
class ParticlePortrait extends StatefulWidget {
  final double size;
  final double radius;

  const ParticlePortrait({super.key, required this.size, required this.radius});

  @override
  State<ParticlePortrait> createState() => _ParticlePortraitState();
}

class _ParticlePortraitState extends State<ParticlePortrait>
    with SingleTickerProviderStateMixin {
  /// Dots per side. Each dot is one pixel of the downsampled avatar.
  static const _grid = 46;
  static const _reach = 44.0;

  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);

  // Positions are in grid units, so the cloud scales with [size].
  Float32List? _home, _at, _speed;
  Int32List? _colors;
  Offset? _cursor;
  Duration _last = Duration.zero;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await rootBundle.load(Assets.avatarCutout);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: _grid,
        targetHeight: _grid,
      );
      final image = (await codec.getNextFrame()).image;
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      if (bytes == null || !mounted) return;

      final home = <double>[], colors = <int>[];
      for (var y = 0; y < _grid; y++) {
        for (var x = 0; x < _grid; x++) {
          final i = (y * _grid + x) * 4;
          final a = bytes.getUint8(i + 3);
          if (a < 90) continue;
          // Stored premultiplied; the dots are drawn opaque.
          int straight(int c) => (c * 255 ~/ a).clamp(0, 255);
          home..add(x + 0.5)..add(y + 0.5);
          colors.add(Color.fromARGB(
            255,
            straight(bytes.getUint8(i)),
            straight(bytes.getUint8(i + 1)),
            straight(bytes.getUint8(i + 2)),
          ).toARGB32());
        }
      }

      final random = math.Random(7);
      final at = Float32List(home.length);
      for (var i = 0; i < home.length; i += 2) {
        final angle = random.nextDouble() * math.pi * 2;
        final far = 14 + random.nextDouble() * 34;
        at[i] = home[i] + math.cos(angle) * far;
        at[i + 1] = home[i + 1] + math.sin(angle) * far;
      }
      setState(() {
        _home = Float32List.fromList(home);
        _at = at;
        _speed = Float32List(home.length);
        _colors = Int32List.fromList(colors);
        _loaded = true;
      });
      _wake();
    } catch (_) {
      // Decoding failed: the plain avatar stays.
    }
  }

  void _wake() {
    if (!_ticker.isActive && mounted) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final home = _home, at = _at, speed = _speed;
    if (home == null || at == null || speed == null) return;
    final dt = _last == Duration.zero
        ? 1 / 60
        : math.min((elapsed - _last).inMicroseconds / 1e6, 1 / 30);
    _last = elapsed;

    final unit = widget.size / _grid;
    final cursor = _cursor;
    final cx = cursor == null ? 0.0 : cursor.dx / unit;
    final cy = cursor == null ? 0.0 : cursor.dy / unit;
    final reach = _reach / unit;
    var moving = 0.0;

    for (var i = 0; i < home.length; i += 2) {
      var ax = (home[i] - at[i]) * 70 - speed[i] * 11;
      var ay = (home[i + 1] - at[i + 1]) * 70 - speed[i + 1] * 11;
      if (cursor != null) {
        final dx = at[i] - cx, dy = at[i + 1] - cy;
        final d = math.sqrt(dx * dx + dy * dy);
        if (d < reach && d > 0.001) {
          final push = math.pow(1 - d / reach, 2) * 2600;
          ax += dx / d * push;
          ay += dy / d * push;
        }
      }
      speed[i] += ax * dt;
      speed[i + 1] += ay * dt;
      at[i] += speed[i] * dt;
      at[i + 1] += speed[i + 1] * dt;
      moving += speed[i].abs() +
          speed[i + 1].abs() +
          (home[i] - at[i]).abs() +
          (home[i + 1] - at[i + 1]).abs();
    }
    _frame.value++;
    if (cursor == null && moving / home.length < 0.004) {
      at.setAll(0, home);
      speed.fillRange(0, speed.length, 0);
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plain = Avatar(size: widget.size, radius: widget.radius);
    if (!_loaded || AppMotion.reduce(context)) return plain;
    return Semantics(
      image: true,
      label: 'Swapnaneel Sarkar',
      child: MouseRegion(
        onHover: (e) {
          _cursor = e.localPosition;
          _wake();
        },
        onExit: (_) => _cursor = null,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _PortraitPainter(
              at: _at!,
              colors: _colors!,
              unit: widget.size / _grid,
              radius: widget.radius,
              repaint: _frame,
            ),
          ),
        ),
      ),
    );
  }
}

class _PortraitPainter extends CustomPainter {
  final Float32List at;
  final Int32List colors;
  final double unit;
  final double radius;

  _PortraitPainter({
    required this.at,
    required this.colors,
    required this.unit,
    required this.radius,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      Paint()..color = Avatar.tile,
    );
    final paint = Paint();
    final dot = unit * 0.47;
    for (var i = 0, c = 0; i < at.length; i += 2, c++) {
      paint.color = Color(colors[c]);
      canvas.drawCircle(Offset(at[i] * unit, at[i + 1] * unit), dot, paint);
    }
  }

  @override
  bool shouldRepaint(_PortraitPainter old) =>
      old.unit != unit || old.radius != radius || old.at != at;
}

/// Wraps a button so it reaches for the cursor: tendrils of the button's own
/// [color] stretch out from its nearest edge as the pointer comes close, and
/// the button leans the same way. Nothing happens on touch or under reduced
/// motion.
class VenomButton extends StatefulWidget {
  final Widget child;
  final Color color;

  /// How near the pointer has to be, in pixels from the button's edge.
  final double range;

  const VenomButton({
    super.key,
    required this.child,
    required this.color,
    this.range = 120,
  });

  @override
  State<VenomButton> createState() => _VenomButtonState();
}

class _VenomButtonState extends State<VenomButton>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);

  Offset _target = Offset.zero;
  Offset _cursor = Offset.zero;
  double _pull = 0;
  double _wanted = 0;
  double _time = 0;
  Size _size = Size.zero;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onPointer(PointerEvent event) {
    if (!mounted || event.kind != PointerDeviceKind.mouse) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    if (AppMotion.reduce(context)) return;

    final local = box.globalToLocal(event.position);
    _size = box.size;
    final rect = Offset.zero & box.size;
    final nearest = Offset(
      local.dx.clamp(rect.left, rect.right),
      local.dy.clamp(rect.top, rect.bottom),
    );
    final distance = (local - nearest).distance;
    _target = local;
    _wanted = event is PointerRemovedEvent
        ? 0
        : (1 - distance / widget.range).clamp(0.0, 1.0);
    if (_pull == 0 && _wanted > 0) _cursor = local;
    if ((_wanted > 0 || _pull > 0) && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 1 / 60
        : math.min((elapsed - _last).inMicroseconds / 1e6, 1 / 30);
    _last = elapsed;
    _time += dt;
    final ease = 1 - math.exp(-dt * 12);
    _cursor = Offset.lerp(_cursor, _target, ease)!;
    _pull += (_wanted - _pull) * (1 - math.exp(-dt * 9));
    if (_wanted == 0 && _pull < 0.004) {
      _pull = 0;
      _ticker.stop();
    }
    _frame.value++;
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _VenomPainter(state: this, color: widget.color, repaint: _frame),
      child: ValueListenableBuilder(
        valueListenable: _frame,
        child: widget.child,
        builder: (context, _, child) {
          final lean = _pull == 0
              ? Offset.zero
              : (_cursor - _size.center(Offset.zero)) * 0.05 * _pull;
          return Transform.translate(
            offset: Offset(lean.dx.clamp(-5.0, 5.0), lean.dy.clamp(-5.0, 5.0)),
            child: child,
          );
        },
      ),
    );
  }
}

class _VenomPainter extends CustomPainter {
  final _VenomButtonState state;
  final Color color;

  _VenomPainter({
    required this.state,
    required this.color,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final pull = state._pull;
    if (pull < 0.01) return;
    final rect = Offset.zero & size;
    final cursor = state._cursor;
    final edge = Offset(
      cursor.dx.clamp(rect.left + 6, rect.right - 6),
      cursor.dy.clamp(rect.top + 6, rect.bottom - 6),
    );
    final away = cursor - edge;
    final distance = away.distance;
    if (distance < 8) return;
    final dir = away / distance;
    final side = Offset(-dir.dy, dir.dx);
    final strength = Curves.easeOutCubic.transform(pull);
    final length = math.min(distance - 4, 92.0) * strength;
    final paint = Paint()..color = color;

    // One thick strand aimed at the cursor and thinner ones fanned beside it,
    // each swaying a little so the edge feels alive.
    const strands = [
      (offset: 0.0, width: 9.0, reach: 1.0, phase: 0.0),
      (offset: -15.0, width: 5.5, reach: 0.62, phase: 1.7),
      (offset: 15.0, width: 5.5, reach: 0.7, phase: 3.1),
      (offset: -28.0, width: 3.5, reach: 0.36, phase: 4.4),
      (offset: 28.0, width: 3.5, reach: 0.42, phase: 5.6),
    ];
    for (final s in strands) {
      final sway = math.sin(state._time * 3.2 + s.phase) * 3.5 * strength;
      final base = edge + side * s.offset - dir * 3;
      // Keep every root inside the button, so strands grow out of it.
      final root = Offset(
        base.dx.clamp(rect.left + 4, rect.right - 4),
        base.dy.clamp(rect.top + 4, rect.bottom - 4),
      );
      final reach = length * s.reach;
      if (reach < 3) continue;
      final tip = root +
          dir * reach +
          side * (sway - s.offset * 0.35 * s.reach * strength);
      final tipWidth = 1.6 + s.width * 0.12;
      final mid = root + dir * reach * 0.45 + side * sway * 0.4;
      final path = Path()
        ..moveTo(root.dx - side.dx * s.width, root.dy - side.dy * s.width)
        ..quadraticBezierTo(
          mid.dx - side.dx * s.width * 0.3,
          mid.dy - side.dy * s.width * 0.3,
          tip.dx - side.dx * tipWidth,
          tip.dy - side.dy * tipWidth,
        )
        ..quadraticBezierTo(
          tip.dx + dir.dx * tipWidth * 2.2,
          tip.dy + dir.dy * tipWidth * 2.2,
          tip.dx + side.dx * tipWidth,
          tip.dy + side.dy * tipWidth,
        )
        ..quadraticBezierTo(
          mid.dx + side.dx * s.width * 0.3,
          mid.dy + side.dy * s.width * 0.3,
          root.dx + side.dx * s.width,
          root.dy + side.dy * s.width,
        )
        ..close();
      canvas.drawPath(path, paint);
      canvas.drawCircle(tip, tipWidth * 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(_VenomPainter old) => old.color != color;
}
