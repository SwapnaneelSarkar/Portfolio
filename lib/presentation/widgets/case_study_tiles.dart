import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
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
    return ResponsiveGrid(
      minCellWidth: 280,
      maxColumns: 3,
      spacing: 16,
      children: [for (final s in studies) DocCard(study: s)],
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
                        Icons.arrow_forward,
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

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final logo = study.logoPath;
    final paper = _papers[study.slug] ?? const Color(0xFFDDE7E5);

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
