import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/presentation/pages/game_frame.dart';
import 'package:portfolio/presentation/ui/primitives.dart';

/// Find the pairs, with the stations of a supply chain on the cards.
class MemoryGamePage extends StatefulWidget {
  const MemoryGamePage({super.key});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

class _MemoryGamePageState extends State<MemoryGamePage> {
  static const _faces = [
    (LucideIcons.factory, 'Factory'),
    (LucideIcons.warehouse, 'Warehouse'),
    (LucideIcons.truck, 'Truck'),
    (LucideIcons.package, 'Parcel'),
    (LucideIcons.receiptText, 'Purchase order'),
    (LucideIcons.qrCode, 'Label'),
    (LucideIcons.handshake, 'Supplier'),
    (LucideIcons.store, 'Shop'),
  ];

  late List<int> _cards;
  final _matched = <int>{};
  final _open = <int>[];
  var _moves = 0;
  var _seconds = 0;
  Timer? _clock;
  Timer? _turnBack;

  bool get _won => _matched.length == _cards.length;

  @override
  void initState() {
    super.initState();
    _deal();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _turnBack?.cancel();
    super.dispose();
  }

  void _deal() {
    _clock?.cancel();
    _turnBack?.cancel();
    _clock = _turnBack = null;
    _cards = [
      for (var i = 0; i < _faces.length; i++) ...[i, i],
    ]..shuffle(Random());
    _matched.clear();
    _open.clear();
    _moves = 0;
    _seconds = 0;
  }

  void _flip(int i) {
    if (_open.length == 2 || _open.contains(i) || _matched.contains(i)) return;
    // The clock starts with the first card, not with the page.
    _clock ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _seconds++),
    );
    setState(() {
      _open.add(i);
      if (_open.length < 2) return;
      _moves++;
      if (_cards[_open[0]] == _cards[_open[1]]) {
        _matched.addAll(_open);
        _open.clear();
        if (_won) _clock?.cancel();
      } else {
        _turnBack = Timer(
          const Duration(milliseconds: 800),
          () => setState(_open.clear),
        );
      }
    });
  }

  String get _time =>
      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return GameFrame(
      title: 'Memory',
      stats: [
        ('Pairs', '${_matched.length ~/ 2}/${_faces.length}'),
        ('Moves', '$_moves'),
        ('Time', _time),
      ],
      hint: 'Turn over two cards at a time and find the matching pairs.',
      onRestart: () => setState(_deal),
      other: ('Try snake', '/easter-egg'),
      board: Stack(
        fit: StackFit.expand,
        children: [
          GridView.count(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < _cards.length; i++)
                _Card(
                  face: _faces[_cards[i]],
                  open: _open.contains(i) || _matched.contains(i),
                  matched: _matched.contains(i),
                  onTap: () => _flip(i),
                ),
            ],
          ),
          if (_won)
            BoardMessage(
              title: 'All eight pairs',
              detail: '$_moves moves in $_time',
              action: 'Play again',
              onAction: () => setState(_deal),
            ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final (IconData, String) face;
  final bool open;
  final bool matched;
  final VoidCallback onTap;

  const _Card({
    required this.face,
    required this.open,
    required this.matched,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      semanticLabel: open ? face.$2 : 'Face-down card',
      builder: (context, s) => TweenAnimationBuilder<double>(
        tween: Tween(end: open ? 1 : 0),
        duration: AppMotion.scaled(context, AppMotion.base),
        curve: AppMotion.enter,
        builder: (context, t, _) {
          final faceUp = t >= 0.5;
          return Transform(
            alignment: Alignment.center,
            // Turns to its edge and back, so the face is never mirrored.
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY((faceUp ? t - 1 : t) * pi),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: faceUp
                    ? p.surface
                    : s.hovered
                        ? p.selected
                        : p.sunken,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: matched ? p.shipped : p.borderStrong,
                ),
              ),
              child: faceUp
                  ? Icon(
                      face.$1,
                      size: 32,
                      color: matched ? p.shipped : p.text,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
