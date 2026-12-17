import 'dart:async';

import 'package:flutter/material.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/ui/primitives.dart';
import 'package:portfolio/presentation/widgets/project_sheet.dart';
import 'package:portfolio/presentation/widgets/responsive_grid.dart';

/// The flagship project: the product decisions on the left, and on the right
/// one exception moving through the product. The visitor is the approver,
/// because "nothing writes back until a human approves" is easier to try
/// than to read.
class FlagshipPanel extends StatelessWidget {
  const FlagshipPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Panel(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 760;
            final pad = EdgeInsets.all(stacked ? 16 : 24);
            final story = Padding(padding: pad, child: const _Decisions());
            final flow = Theme(
              data: AppTheme.railOf(context),
              child: Builder(
                builder: (context) => Container(
                  color: context.palette.mist,
                  padding: pad,
                  child: const _ExceptionFlow(),
                ),
              ),
            );
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [story, Divider(height: 1, color: p.border), flow],
              );
            }
            return FontSafeIntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: story),
                  VerticalDivider(width: 1, color: p.border),
                  Expanded(flex: 4, child: flow),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Decisions extends StatelessWidget {
  const _Decisions();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const project = PortfolioContent.flagship;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.description,
          style: AppText.ui(size: 16, color: p.text, height: 1.6),
        ),
        for (final (title, text) in PortfolioContent.flagshipDecisions) ...[
          const SizedBox(height: 20),
          Text(
            title,
            style: AppText.ui(size: 15, weight: FontWeight.w600, color: p.text),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: AppText.ui(size: 15, color: p.textMuted, height: 1.6),
          ),
        ],
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () => showProjectSheet(context, project),
          child: const Text('Project details'),
        ),
      ],
    );
  }
}

enum _Stage { waiting, approved, written }

class _ExceptionFlow extends StatefulWidget {
  const _ExceptionFlow();

  @override
  State<_ExceptionFlow> createState() => _ExceptionFlowState();
}

class _ExceptionFlowState extends State<_ExceptionFlow> {
  _Stage _stage = _Stage.waiting;
  Timer? _write;

  @override
  void dispose() {
    _write?.cancel();
    super.dispose();
  }

  void _approve() {
    setState(() => _stage = _Stage.approved);
    // A beat between the two, so the write-back reads as a consequence.
    _write = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _stage = _Stage.written);
    });
  }

  void _reset() {
    _write?.cancel();
    setState(() => _stage = _Stage.waiting);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final waiting = _stage == _Stage.waiting;
    final written = _stage == _Stage.written;

    final steps = [
      (
        StatusKind.shipped,
        'Exception found',
        'Selling below landed cost',
      ),
      (
        StatusKind.shipped,
        'Money at stake attached',
        'Computed in Python',
      ),
      (
        StatusKind.shipped,
        'Explained in plain English',
        'Worded by the LLM',
      ),
      (
        StatusKind.shipped,
        'Fix drafted and sent to its owner',
        'Priced against doing nothing',
      ),
      (
        waiting ? StatusKind.progress : StatusKind.shipped,
        waiting ? 'Waiting for your approval' : 'Approved',
        waiting ? 'Nothing happens until you decide' : 'By you, just now',
      ),
      (
        written ? StatusKind.shipped : StatusKind.todo,
        written ? 'Written back to the ERP' : 'Write back to the ERP',
        written ? 'Alert resolved, fix recorded' : 'Not started',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'One exception, start to finish',
          style: AppText.ui(size: 15, weight: FontWeight.w600, color: p.text),
        ),
        const SizedBox(height: 2),
        Text(
          'A simplified walkthrough. You are the approver.',
          style: AppText.ui(size: 13, color: p.textFaint),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < steps.length; i++)
          _Step(
            kind: steps[i].$1,
            title: steps[i].$2,
            detail: steps[i].$3,
            last: i == steps.length - 1,
          ),
        const SizedBox(height: 20),
        // One slot for both buttons keeps the panel's height fixed.
        if (waiting)
          FilledButton(
            onPressed: _approve,
            child: const Text('Approve the action'),
          )
        else
          OutlinedButton(
            onPressed: written ? _reset : null,
            child: const Text('Start again'),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final StatusKind kind;
  final String title;
  final String detail;
  final bool last;

  const _Step({
    required this.kind,
    required this.title,
    required this.detail,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pending = kind == StatusKind.todo;
    return SizedBox(
      height: last ? 40 : 52,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 2),
              AnimatedSwitcher(
                duration: AppMotion.scaled(context, AppMotion.base),
                switchInCurve: AppMotion.enter,
                transitionBuilder: (child, t) => FadeTransition(
                  opacity: t,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.9, end: 1.0).animate(t),
                    child: child,
                  ),
                ),
                child: StatusIcon(kind, key: ValueKey(kind), size: 16),
              ),
              const SizedBox(height: 4),
              if (!last)
                Expanded(child: Container(width: 1, color: p.borderStrong)),
              if (!last) const SizedBox(height: 2),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.ui(
                    size: 14,
                    weight: FontWeight.w500,
                    color: pending ? p.textMuted : p.text,
                  ),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.ui(size: 13, color: p.textFaint, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
