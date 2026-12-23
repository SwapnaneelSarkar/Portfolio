import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/freight.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/ui/actions.dart';
import 'package:portfolio/presentation/ui/primitives.dart';
import 'package:portfolio/presentation/widgets/project_sheet.dart';

/// Projects as an issue list grouped under "Shipped". Clicking a row opens
/// the detail panel; the trailing link goes straight to the product.
class ProjectList extends StatelessWidget {
  final List<ProjectEntry> projects;
  final int? total;
  final VoidCallback? onShowAll;

  const ProjectList({
    super.key,
    required this.projects,
    this.total,
    this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hidden = (total ?? projects.length) - projects.length;
    return Panel(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: p.sunken,
              child: Row(
                children: [
                  const StatusIcon(StatusKind.shipped),
                  const SizedBox(width: 10),
                  Text(
                    'Shipped',
                    style: AppText.ui(
                      size: 13,
                      weight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${total ?? projects.length}',
                    style: AppText.mono(size: 12, color: p.textFaint),
                  ),
                  const Spacer(),
                  Text(
                    'Select a row for details',
                    style: AppText.ui(size: 12, color: p.textFaint),
                  ),
                ],
              ),
            ),
            for (final project in projects) ...[
              Divider(height: 1, color: p.border),
              _ProjectRow(project: project),
            ],
            if (hidden > 0 && onShowAll != null) ...[
              Divider(height: 1, color: p.border),
              Pressable(
                onTap: onShowAll,
                isLink: true,
                builder: (context, s) => Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  color: s.hovered ? p.sunken : p.sunken.withValues(alpha: 0),
                  child: Row(
                    children: [
                      Icon(LucideIcons.plus, size: 16, color: p.textFaint),
                      const SizedBox(width: 8),
                      Text(
                        '$hidden more shipped',
                        style: AppText.ui(
                          size: 14,
                          weight: FontWeight.w500,
                          color: s.hovered ? p.text : p.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  final ProjectEntry project;

  const _ProjectRow({required this.project});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final url = project.projectUrl ?? project.githubUrl;

    final title = Text(
      project.title,
      style: AppText.ui(size: 14, weight: FontWeight.w600, color: p.text),
    );
    final period = Text(
      project.period ?? '',
      style: AppText.mono(size: 12, color: p.textFaint),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final description = Text(
          project.description,
          maxLines: wide ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: AppText.ui(size: 14, color: p.textMuted, height: 1.5),
        );
        return Pressable(
          onTap: () => showProjectSheet(context, project),
          semanticLabel: '${project.title}. ${project.description}',
          builder: (context, s) => AnimatedContainer(
            duration: AppMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: s.hovered ? p.sunken : p.sunken.withValues(alpha: 0),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 4, right: 12),
                        child: FreightMark(project),
                      ),
                      SizedBox(width: 188, child: title),
                      Expanded(child: description),
                      const SizedBox(width: 32),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: period,
                      ),
                      const SizedBox(width: 8),
                      // Pulled up so the icon, not its hit area, sits on the
                      // title's line.
                      Transform.translate(
                        offset: const Offset(0, -7),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: url == null
                              ? null
                              : IconButton(
                                  onPressed: () => openExternal(url),
                                  tooltip: projectLinkLabel(url),
                                  icon: Icon(projectLinkIcon(url), size: 16),
                                ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FreightMark(project),
                          const SizedBox(width: 10),
                          Expanded(child: title),
                          const SizedBox(width: 12),
                          period,
                        ],
                      ),
                      const SizedBox(height: 4),
                      description,
                    ],
                  ),
          ),
        );
      },
    );
  }
}
