import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/ui/page_body.dart';
import 'package:portfolio/presentation/ui/primitives.dart';
import 'package:portfolio/presentation/widgets/career_roadmap.dart';

/// Roadmap on top, one card per role below. Cards fold: the current role
/// starts open, the rest show their summary until expanded. Picking a role
/// on the roadmap (or arriving with ?role=n) opens and scrolls to it.
class ExperiencePage extends StatefulWidget {
  const ExperiencePage({super.key});

  @override
  State<ExperiencePage> createState() => _ExperiencePageState();
}

class _ExperiencePageState extends State<ExperiencePage> {
  static const _roles = PortfolioContent.experiences;

  final _keys = [for (final _ in _roles) GlobalKey()];
  final _open = <int>{0};
  int? _highlight;
  Timer? _clear;
  bool _handledQuery = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_handledQuery) return;
    _handledQuery = true;
    final role = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['role'] ?? '',
    );
    if (role != null && role >= 0 && role < _keys.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(role));
    }
  }

  @override
  void dispose() {
    _clear?.cancel();
    super.dispose();
  }

  void _reveal(int index) {
    if (!mounted) return;
    setState(() {
      _open.add(index);
      _highlight = index;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[index].currentContext;
      if (target == null || !mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: AppMotion.scaled(context, const Duration(milliseconds: 380)),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    });
    _clear?.cancel();
    _clear = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _highlight = null);
    });
  }

  void _toggle(int index) {
    setState(() {
      if (!_open.remove(index)) _open.add(index);
    });
  }

  bool get _allOpen => _open.length == _roles.length;

  void _toggleAll() {
    setState(() {
      if (_allOpen) {
        _open.clear();
      } else {
        _open.addAll(List.generate(_roles.length, (i) => i));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final first = _roles.last.period.split('–').first.trim();
    return PageBody(
      children: [
        PageHeader(
          title: 'Experience',
          description: '${_roles.length} roles since $first. From building '
              'Flutter apps to owning discovery and delivery across 15+ '
              'client engagements.',
          trailing: TextButton.icon(
            onPressed: _toggleAll,
            icon: Icon(
              _allOpen ? Icons.unfold_less : Icons.unfold_more,
              size: 16,
            ),
            label: Text(_allOpen ? 'Collapse all' : 'Expand all'),
          ),
        ),
        CareerRoadmap(onSelect: _reveal),
        const SizedBox(height: 40),
        for (var i = 0; i < _roles.length; i++)
          Padding(
            key: _keys[i],
            padding: const EdgeInsets.only(bottom: 16),
            child: _RoleCard(
              role: _roles[i],
              current: i == 0 && _roles[i].period.contains('Present'),
              highlighted: _highlight == i,
              expanded: _open.contains(i),
              onToggle: () => _toggle(i),
            ),
          ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final ExperienceEntry role;
  final bool current;
  final bool highlighted;
  final bool expanded;
  final VoidCallback onToggle;

  const _RoleCard({
    required this.role,
    required this.current,
    required this.highlighted,
    required this.expanded,
    required this.onToggle,
  });

  static final _figurePattern = RegExp(
    r'([\$₹][\d,]+[kKLM]?\+?|\d+[\d,]*(?:–\d+[\d,]*)?\s?(?:lakhs?/year|lakhs?|L/year|L\b|%|\+)|\b\d+\+|\b0 to 1\b)',
  );

  /// Dim prose, bright numbers: the figures are what a skim should catch.
  List<TextSpan> _withFigures(String text, Palette p) {
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _figurePattern.allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(
        TextSpan(
          text: m[0],
          style: TextStyle(color: p.text, fontWeight: FontWeight.w600),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mobile = AppLayout.isMobile(context);
    final color = isProductRole(role) ? p.accent : p.info;
    final dots = [p.accent, p.docs, p.info, p.shipped];
    final inset = mobile ? 16.0 : 22.0;
    final count = role.responsibilities.length;

    final period = Text(
      role.period,
      style: AppText.mono(size: 12, color: p.textFaint),
    );

    final chevron = AnimatedRotation(
      duration: AppMotion.base,
      curve: Curves.easeOutCubic,
      turns: expanded ? 0.5 : 0,
      child: Icon(Icons.expand_more, size: 18, color: p.textFaint),
    );

    final header = Pressable(
      onTap: onToggle,
      semanticLabel: '${role.position} at ${role.company}, ${role.period}. '
          '${expanded ? 'Collapse' : 'Expand'} highlights',
      builder: (context, s) => AnimatedContainer(
        duration: AppMotion.fast,
        padding: EdgeInsets.fromLTRB(inset, inset, inset, 14),
        decoration: BoxDecoration(
          color: s.hovered ? p.sunken.withValues(alpha: 0.6) : Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
          border: focusOutline(context, s.focused),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.tint(color),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                role.company.characters.first,
                style: AppText.display(size: 17, color: color, letterSpacing: 0),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        role.position,
                        style: AppText.ui(
                          size: 16,
                          weight: FontWeight.w600,
                          color: p.text,
                          height: 1.35,
                        ),
                      ),
                      if (current)
                        StatusBadge(
                          'Now',
                          color: p.progress,
                          leading: const StatusIcon(StatusKind.progress, size: 11),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${role.company} · ${role.location}',
                    style: AppText.ui(size: 13.5, color: p.textMuted),
                  ),
                  if (mobile) ...[const SizedBox(height: 4), period],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (!mobile) ...[period, const SizedBox(width: 12)],
            Padding(padding: const EdgeInsets.only(top: 1), child: chevron),
          ],
        ),
      ),
    );

    final bullets = Padding(
      padding: EdgeInsets.fromLTRB(inset, 4, inset, inset - 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final r in role.responsibilities)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 9, right: 12),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.textFaint,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: _withFigures(r, p)),
                      style: AppText.ui(
                        size: 14.5,
                        color: p.textMuted,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlighted ? p.accent : p.border,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 0, inset, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (role.domains.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < role.domains.length; i++)
                        LabelChip(role.domains[i], dot: dots[i % dots.length]),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  role.description,
                  style: AppText.ui(size: 15, color: p.text, height: 1.65),
                ),
                const SizedBox(height: 10),
                InlineLink(
                  expanded
                      ? 'Hide highlights'
                      : 'Show $count highlight${count == 1 ? '' : 's'}',
                  icon: expanded ? Icons.remove : Icons.add,
                  onTap: onToggle,
                ),
                SizedBox(height: expanded ? 6 : inset - 4),
              ],
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: AppMotion.scaled(context, const Duration(milliseconds: 320)),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: expanded
                  ? bullets
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ),
        ],
      ),
    );
  }
}
