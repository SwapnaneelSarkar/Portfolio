import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/ui/primitives.dart';
import 'package:portfolio/presentation/widgets/quoting_figure.dart';
import 'package:portfolio/presentation/widgets/responsive_grid.dart';

/// Case studies as document cards: a page-like cover with the subject's
/// logo or a drawing of the idea, then title, framing and tags.
class CaseStudyGrid extends StatelessWidget {
  final List<CaseStudyEntry> studies;

  const CaseStudyGrid({super.key, required this.studies});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Wide enough for one cover to open beside the others.
        if (constraints.maxWidth >= 760 && studies.length > 1) {
          return CaseStudyAccordion(
            studies: studies,
            width: constraints.maxWidth,
          );
        }
        return ResponsiveGrid(
          minCellWidth: 280,
          maxColumns: 3,
          spacing: 16,
          children: [for (final s in studies) DocCard(study: s)],
        );
      },
    );
  }
}

/// Case studies as a row of covers. Pointing at one stretches it open to
/// show what the study argues; the others fold down to their covers.
class CaseStudyAccordion extends StatefulWidget {
  final List<CaseStudyEntry> studies;
  final double width;

  const CaseStudyAccordion({
    super.key,
    required this.studies,
    required this.width,
  });

  @override
  State<CaseStudyAccordion> createState() => _CaseStudyAccordionState();
}

class _CaseStudyAccordionState extends State<CaseStudyAccordion> {
  static const _gap = 12.0;
  static const _folded = 1000, _open = 3400;

  int _active = 0;

  @override
  Widget build(BuildContext context) {
    final count = widget.studies.length;
    final track = widget.width - _gap * (count - 1);
    final unit = track / (_folded * (count - 1) + _open);
    final cover = unit * _folded;
    final detail = unit * (_open - _folded);

    return SizedBox(
      height: 296,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: _gap),
            TweenAnimationBuilder<double>(
              tween: Tween(end: i == _active ? 1 : 0),
              duration: AppMotion.scaled(
                context,
                const Duration(milliseconds: 460),
              ),
              curve: AppMotion.enter,
              builder: (context, open, _) => Expanded(
                flex: (_folded + (_open - _folded) * open).round(),
                child: _AccordionLeaf(
                  study: widget.studies[i],
                  open: open,
                  active: i == _active,
                  coverWidth: cover,
                  detailWidth: detail,
                  onPoint: () => setState(() => _active = i),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccordionLeaf extends StatelessWidget {
  final CaseStudyEntry study;

  /// 0 folded to its cover, 1 fully open.
  final double open;
  final bool active;
  final double coverWidth;
  final double detailWidth;
  final VoidCallback onPoint;

  const _AccordionLeaf({
    required this.study,
    required this.open,
    required this.active,
    required this.coverWidth,
    required this.detailWidth,
    required this.onPoint,
  });

  /// Covers are paper in both themes, so their lettering is always dark.
  static const _ink = Color(0xFF0A0A0A);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final paper = DocCover.paperOf(study);
    final logo = study.logoPath;

    return MouseRegion(
      onEnter: (_) => onPoint(),
      child: Pressable(
        focusRadius: 10,
        semanticLabel: 'Case study: ${study.title}. ${study.subtitle}',
        // A tap opens a folded cover first; the open one goes to the study.
        onTap: () =>
            active ? context.go('/case-studies/${study.slug}') : onPoint(),
        builder: (context, s) {
          if (s.focused && !active) {
            WidgetsBinding.instance.addPostFrameCallback((_) => onPoint());
          }
          return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: paper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: active ? p.borderStrong : p.border),
            ),
            // Both halves keep their open size and are clipped, so nothing
            // reflows while the leaf changes width.
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: coverWidth + detailWidth,
              maxWidth: coverWidth + detailWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: coverWidth,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Center(
                              child: logo == null
                                  ? SizedBox(
                                      height: 128,
                                      width: double.infinity,
                                      child: QuotingFigure(
                                        active: active,
                                        paper: paper,
                                      ),
                                    )
                                  : Image.asset(
                                      logo,
                                      height: 64,
                                      fit: BoxFit.contain,
                                      semanticLabel: '${study.title} logo',
                                    ),
                            ),
                          ),
                          Text(
                            study.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.ui(
                              size: 16,
                              weight: FontWeight.w600,
                              color: _ink,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: Curves.easeIn.transform(open),
                    child: Container(
                      width: detailWidth,
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: Border(left: BorderSide(color: p.border)),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            study.subtitle,
                            style: AppText.ui(
                              size: 16,
                              weight: FontWeight.w600,
                              color: p.text,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              study.summary,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.ui(
                                size: 14,
                                color: p.textMuted,
                                height: 1.55,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final t in study.tags.take(3)) LabelChip(t),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Read the case study',
                                style: AppText.ui(
                                  size: 14,
                                  weight: FontWeight.w600,
                                  color: p.text,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                LucideIcons.arrowRight,
                                size: 16,
                                color: p.text,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class DocCard extends StatelessWidget {
  final CaseStudyEntry study;

  const DocCard({super.key, required this.study});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Panel(
      padding: EdgeInsets.zero,
      semanticLabel: 'Case study: ${study.title}. ${study.subtitle}',
      onTap: () => context.go('/case-studies/${study.slug}'),
      childBuilder: (context, s) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
            child: DocCover(study: study, height: 128, hovered: s.hovered),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          study.title,
                          style: AppText.ui(
                            size: 16,
                            weight: FontWeight.w600,
                            color: p.text,
                            height: 1.3,
                          ),
                        ),
                      ),
                      Icon(
                        LucideIcons.arrowRight,
                        size: 16,
                        color: s.hovered ? p.text : p.textFaint,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    study.subtitle,
                    style: AppText.ui(size: 14, color: p.textMuted),
                  ),
                  const Spacer(),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in study.tags.take(3)) LabelChip(t),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The "page" of a document thumbnail. Covers sit on paper in both themes,
/// since most logos were made for white backgrounds. A study without a logo
/// gets its line drawing, which answers [hovered].
class DocCover extends StatelessWidget {
  final CaseStudyEntry study;
  final double height;
  final bool rounded;
  final bool hovered;

  const DocCover({
    super.key,
    required this.study,
    required this.height,
    this.rounded = false,
    this.hovered = false,
  });

  /// One paper colour per study, from its subject's own colours.
  static const _papers = {
    'hitwicket': Color(0xFFCFE0F5),
    'rapido': Color(0xFFC4E3D2),
    'ai-quoting-workflow': Color(0xFFF6C7AE),
  };

  static Color paperOf(CaseStudyEntry study) =>
      _papers[study.slug] ?? const Color(0xFFE1E3E6);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final logo = study.logoPath;
    final paper = paperOf(study);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: paper,
        borderRadius: rounded ? BorderRadius.circular(10) : null,
        border: rounded
            ? Border.all(color: p.border)
            : Border(bottom: BorderSide(color: p.border)),
      ),
      alignment: Alignment.center,
      child: logo == null
          ? QuotingFigure(active: hovered, paper: paper)
          : Image.asset(
              logo,
              height: height * 0.46,
              fit: BoxFit.contain,
              semanticLabel: '${study.title} logo',
            ),
    );
  }
}
