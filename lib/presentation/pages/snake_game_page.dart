import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/presentation/pages/game_frame.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum _Phase { ready, running, paused, over }

const _up = Point(0, -1);
const _down = Point(0, 1);
const _left = Point(-1, 0);
const _right = Point(1, 0);

/// The hidden game. It waits for the first key or swipe before moving.
class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  static const _grid = 20;
  static const _bestKey = 'snake_high_score';
  static final _random = Random();

  static final _keys = {
    LogicalKeyboardKey.arrowUp: _up,
    LogicalKeyboardKey.keyW: _up,
    LogicalKeyboardKey.arrowDown: _down,
    LogicalKeyboardKey.keyS: _down,
    LogicalKeyboardKey.arrowLeft: _left,
    LogicalKeyboardKey.keyA: _left,
    LogicalKeyboardKey.arrowRight: _right,
    LogicalKeyboardKey.keyD: _right,
  };

  var _phase = _Phase.ready;
  var _snake = <Point<int>>[];
  var _food = const Point(0, 0);
  var _heading = _right;
  var _next = _right;
  var _score = 0;
  var _best = 0;
  Offset _drag = Offset.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _reset();
    _loadBest();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) setState(() => _best = prefs.getInt(_bestKey) ?? 0);
    } catch (_) {
      // Storage blocked (private window): the best score lasts the visit.
    }
  }

  Future<void> _saveBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestKey, _best);
    } catch (_) {}
  }

  void _reset() {
    _timer?.cancel();
    const c = _grid ~/ 2;
    _snake = const [Point(c, c), Point(c - 1, c), Point(c - 2, c)];
    _heading = _next = _right;
    _score = 0;
    _food = _freeCell();
    _phase = _Phase.ready;
  }

  Point<int> _freeCell() {
    Point<int> cell;
    do {
      cell = Point(_random.nextInt(_grid), _random.nextInt(_grid));
    } while (_snake.contains(cell));
    return cell;
  }

  void _run() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 140), (_) => _tick());
    setState(() => _phase = _Phase.running);
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _phase = _Phase.paused);
  }

  void _tick() {
    setState(() {
      _heading = _next;
      final head = _snake.first + _heading;
      final eats = head == _food;
      // The tail moves out of the way unless this step grows the snake.
      final body = eats ? _snake : _snake.sublist(0, _snake.length - 1);
      final out =
          head.x < 0 || head.y < 0 || head.x >= _grid || head.y >= _grid;
      if (out || body.contains(head)) {
        _timer?.cancel();
        _phase = _Phase.over;
        if (_score > _best) {
          _best = _score;
          _saveBest();
        }
        return;
      }
      _snake = [head, ...body];
      if (eats) {
        _score++;
        _food = _freeCell();
      }
    });
  }

  void _steer(Point<int> to) {
    if (_phase == _Phase.over) return;
    // The snake can't turn back on itself.
    if (to + _heading != const Point(0, 0)) _next = to;
    if (_phase != _Phase.running) _run();
  }

  void _primary() {
    switch (_phase) {
      case _Phase.running:
        _pause();
      case _Phase.over:
        _reset();
        _run();
      case _Phase.ready || _Phase.paused:
        _run();
    }
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (event.logicalKey == LogicalKeyboardKey.space) {
      _primary();
      return true;
    }
    final to = _keys[event.logicalKey];
    if (to == null) return false;
    _steer(to);
    return true;
  }

  void _onDrag(DragUpdateDetails d) {
    _drag += d.delta;
    if (_drag.distance < 18) return;
    _steer(
      _drag.dx.abs() > _drag.dy.abs()
          ? (_drag.dx > 0 ? _right : _left)
          : (_drag.dy > 0 ? _down : _up),
    );
    _drag = Offset.zero;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GameFrame(
      title: 'Snake',
      stats: [('Score', '$_score'), ('Best', '$_best')],
      hint: 'Arrow keys, WASD or swipe to steer. Space to pause.',
      onRestart: () => setState(_reset),
      other: ('Try the memory game', '/memory'),
      board: GestureDetector(
        onPanStart: (_) => _drag = Offset.zero,
        onPanUpdate: _onDrag,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.borderStrong),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _BoardPainter(
                  snake: _snake,
                  food: _food,
                  grid: _grid,
                  body: p.accent,
                  foodColor: p.shipped,
                  line: p.border,
                ),
              ),
              switch (_phase) {
                _Phase.running => const SizedBox(),
                _Phase.ready => BoardMessage(
                    title: 'You found it',
                    detail: 'Press an arrow key or swipe to begin.',
                    action: 'Start',
                    onAction: _primary,
                  ),
                _Phase.paused => BoardMessage(
                    title: 'Paused',
                    action: 'Resume',
                    onAction: _primary,
                  ),
                _Phase.over => BoardMessage(
                    title: 'Game over',
                    detail: _score > 0 && _score == _best
                        ? 'You scored $_score, your best so far.'
                        : 'You scored $_score.',
                    action: 'Play again',
                    onAction: _primary,
                  ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final List<Point<int>> snake;
  final Point<int> food;
  final int grid;
  final Color body;
  final Color foodColor;
  final Color line;

  _BoardPainter({
    required this.snake,
    required this.food,
    required this.grid,
    required this.body,
    required this.foodColor,
    required this.line,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / grid;
    final lines = Paint()
      ..color = line
      ..strokeWidth = 0.5;
    for (var i = 1; i < grid; i++) {
      canvas
        ..drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), lines)
        ..drawLine(Offset(0, i * cell), Offset(size.width, i * cell), lines);
    }
    canvas.drawCircle(
      Offset((food.x + 0.5) * cell, (food.y + 0.5) * cell),
      cell * 0.34,
      Paint()..color = foodColor,
    );
    for (var i = 0; i < snake.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(snake[i].x * cell, snake[i].y * cell, cell, cell)
              .deflate(1),
          const Radius.circular(4),
        ),
        Paint()..color = i == 0 ? body : body.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.snake != snake || old.food != food;
}
