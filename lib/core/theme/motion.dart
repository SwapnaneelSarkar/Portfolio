import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Motion tokens. Every animated widget reads [reduce] and either skips its
/// loop or jumps straight to its end state when the OS asks for less motion.
class AppMotion {
  /// Hover and press feedback.
  static const Duration fast = Duration(milliseconds: 120);

  /// State changes: toggles, folds, panels.
  static const Duration base = Duration(milliseconds: 200);

  /// Content entering the page. Nothing in the interface runs longer except
  /// the career roadmap, which is drawn once as an explanation.
  static const Duration reveal = Duration(milliseconds: 300);

  /// Gap between consecutive items in an entrance cascade.
  static const Duration stagger = Duration(milliseconds: 45);

  /// The one interface curve, cubic-bezier(0.23, 1, 0.32, 1): most of the
  /// distance is covered in the first frames, so it feels immediate.
  static const Curve enter = Curves.easeOutQuint;

  /// True when the platform requests reduced motion.
  static bool reduce(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d] under normal motion, zero under reduced motion.
  static Duration scaled(BuildContext context, Duration d) =>
      reduce(context) ? Duration.zero : d;
}

/// Calls [onVisible] once: right away when the child is already on screen,
/// otherwise the first time it scrolls into view. It measures against the
/// nearest scrollable ancestor, so it works anywhere inside a page.
///
/// The callback's argument says whether the child was visible at the first
/// check (page load), which is when an entrance cascade should apply.
class OnVisible extends StatefulWidget {
  final Widget child;
  final void Function(bool initiallyVisible) onVisible;

  /// Pixels beyond the viewport edges that still count as visible.
  final double margin;

  const OnVisible({
    super.key,
    required this.child,
    required this.onVisible,
    this.margin = 24,
  });

  @override
  State<OnVisible> createState() => _OnVisibleState();
}

class _OnVisibleState extends State<OnVisible> with WidgetsBindingObserver {
  ScrollPosition? _position;
  bool _fired = false;
  bool _checkedOnce = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (!identical(position, _position)) {
      _position?.removeListener(_check);
      _position = position;
      _position?.addListener(_check);
    }
    _scheduleCheck();
  }

  @override
  void didChangeMetrics() => _scheduleCheck();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _position?.removeListener(_check);
    super.dispose();
  }

  void _scheduleCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_fired || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    final initial = !_checkedOnce;
    _checkedOnce = true;

    var visible = true;
    final position = _position;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (position != null &&
        viewport != null &&
        position.hasPixels &&
        position.hasViewportDimension) {
      // The scroll offset that would put the child's top at the viewport's
      // top is the child's position within the scrolled content.
      final top = viewport.getOffsetToReveal(box, 0).offset;
      final bottom = top + box.size.height;
      visible = top < position.pixels + position.viewportDimension + widget.margin &&
          bottom > position.pixels - widget.margin;
    }

    if (!visible) return;
    _fired = true;
    _position?.removeListener(_check);
    widget.onVisible(initial);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Fades and rises the child into place the first time it is seen. [delay]
/// only applies to items already on screen at page load, so a cascade plays
/// above the fold while scrolled-to content appears without waiting.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;

  /// How far the child rises, in logical pixels.
  final double offset;

  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 8,
  });

  /// Delay for the [index]th item of a cascade, capped so long pages don't
  /// make their lower sections wait.
  static Duration delayFor(int index) => AppMotion.stagger * index.clamp(0, 8);

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.reveal,
  );
  Timer? _timer;
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = AppMotion.reduce(context);
    if (_reduce) _controller.value = 1;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _start(bool initial) {
    if (_reduce) {
      _controller.value = 1;
      return;
    }
    final delay = initial ? widget.delay : Duration.zero;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnVisible(
      onVisible: _start,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t = AppMotion.enter.transform(_controller.value);
          return Opacity(
            opacity: t,
            alwaysIncludeSemantics: true,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * widget.offset),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

/// Rolls every number in [text] up from zero when it scrolls into view:
/// "$250k+" counts to 250, "₹15–30L" counts both figures, "0→1" ticks over.
class CountUp extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration delay;
  final Duration duration;

  const CountUp(
    this.text, {
    super.key,
    this.style,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  static final _digits = RegExp(r'\d+');

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = AppMotion.reduce(context);
    if (_reduce) _controller.value = 1;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _start(bool initial) {
    if (_reduce) {
      _controller.value = 1;
      return;
    }
    final delay = initial ? widget.delay : Duration.zero;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  String _render(double t) {
    return widget.text.replaceAllMapped(_digits, (m) {
      final target = int.parse(m[0]!);
      return '${(target * t).round()}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return OnVisible(
      onVisible: _start,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeOutQuart.transform(_controller.value);
          return Text(
            _render(t),
            style: widget.style,
            semanticsLabel: widget.text,
          );
        },
      ),
    );
  }
}

/// The time in India (UTC+5:30), to the minute. Dart on the web has no
/// time-zone database, so the offset is applied by hand.
class LiveClock extends StatefulWidget {
  final TextStyle? style;
  final String suffix;

  const LiveClock({super.key, this.style, this.suffix = ' IST'});

  static DateTime nowInIndia() =>
      DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  /// Wakes once a minute, on the minute, instead of repainting every second.
  void _schedule() {
    final now = DateTime.now();
    final wait = Duration(seconds: 60 - now.second, milliseconds: 20);
    _timer = Timer(wait, () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = LiveClock.nowInIndia();
    String two(int n) => n.toString().padLeft(2, '0');
    final text = '${two(now.hour)}:${two(now.minute)}';
    return Text('$text${widget.suffix}', style: widget.style);
  }
}
