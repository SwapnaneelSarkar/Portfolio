import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/widgets/effects.dart';
import 'package:portfolio/presentation/ui/actions.dart';
import 'package:portfolio/presentation/ui/page_body.dart';
import 'package:portfolio/presentation/ui/primitives.dart';
import 'package:portfolio/presentation/widgets/career_roadmap.dart';
import 'package:portfolio/presentation/widgets/case_study_tiles.dart';
import 'package:portfolio/presentation/widgets/container_yard.dart';
import 'package:portfolio/presentation/widgets/flagship_panel.dart';
import 'package:portfolio/presentation/widgets/project_list.dart';
import 'package:portfolio/presentation/widgets/responsive_grid.dart';

/// Overview, laid out like a project page in a PM tool: title and summary,
/// a status update, key results and a properties panel, then the roadmap
/// and the work itself.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = AppLayout.isMobile(context);
    final gap = SizedBox(height: mobile ? 48 : 64);
    const projects = PortfolioContent.projects;
    const roles = PortfolioContent.experiences;

    return PageBody(
      hero: const _Hero(),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 900) {
              return const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_Summary(), SizedBox(height: 32), _Properties()],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: FocusTraversalGroup(child: const _Summary())),
                const SizedBox(width: 40),
                SizedBox(
                  width: 300,
                  child: FocusTraversalGroup(child: const _Properties()),
                ),
              ],
            );
          },
        ),
        gap,
        SectionTitle(
          PortfolioContent.flagship.title,
          description:
              'The lead project: an AI layer over an existing ERP, '
              'with a person in control.',
        ),
        const FlagshipPanel(),
        gap,
        SectionTitle(
          'Experience',
          count: '${roles.length} roles',
          description:
              'From Flutter engineering to product management. '
              'Select a role for the details.',
          actionLabel: mobile ? null : 'Full experience',
          onAction: () => context.go('/experience'),
        ),
        CareerRoadmap(onSelect: (i) => context.go('/experience?role=$i')),
        gap,
        SectionTitle(
          'Shipped products',
          count: '${projects.length}',
          description:
              'Built from zero, from AI voice agents to quick commerce.',
          actionLabel: mobile ? null : 'All projects',
          onAction: () => context.go('/projects'),
        ),
        ProjectList(
          projects: projects.take(5).toList(),
          total: projects.length,
          onShowAll: () => context.go('/projects'),
        ),
        gap,
        SectionTitle(
          'Case studies',
          count: '${PortfolioContent.caseStudies.length}',
          description:
              'Product strategy write-ups. Each one opens as a full slide deck.',
          actionLabel: mobile ? null : 'All case studies',
          onAction: () => context.go('/case-studies'),
        ),
        const CaseStudyGrid(studies: PortfolioContent.caseStudies),
        gap,
        const SectionTitle(
          'Where I\'ve shipped',
          description:
              'Most PMs my age have shipped a to-do app. '
              'I\'ve shipped procurement systems.',
        ),
        const _Domains(),
        gap,
        const SectionTitle(
          'How I ship',
          description: 'The same three stages on every engagement.',
        ),
        const _Workflow(),
        gap,
        const SectionTitle('Skills'),
        const _Skills(),
        gap,
        const _ContactPrompt(),
      ],
    );
  }
}

/// Who I am on the left, what I've shipped on the right.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final gutter = AppLayout.gutter(context);
    final mobile = AppLayout.isMobile(context);
    return Container(
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color: p.mist,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 860) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: mobile ? 24 : 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Header(),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: mobile ? 360 : 440,
                      child: const ContainerYard(),
                    ),
                  ],
                ),
              );
            }
            return const Row(
              children: [
                Expanded(
                  flex: 11,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: _Header(),
                  ),
                ),
                SizedBox(width: 24),
                // Flush with the hero's top, where the crane cable comes in.
                Expanded(
                  flex: 10,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: SizedBox(height: 500, child: ContainerYard()),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mobile = AppLayout.isMobile(context);
    const profile = PortfolioContent.profile;
    final current = PortfolioContent.experiences.first;

    // The three things a recruiter scans for before reading a word.
    final status = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Dot(p.shipped),
        const SizedBox(width: 8),
        Text(
          'Open to PM roles',
          style: AppText.ui(size: 14, weight: FontWeight.w600, color: p.text),
        ),
      ],
    );
    final facts = Wrap(
      spacing: 20,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        status,
        for (final fact in [
          '${current.position} at ${current.company}',
          profile.location,
        ])
          Text(fact, style: AppText.ui(size: 14, color: p.textMuted)),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ParticlePortrait(size: mobile ? 88 : 112, radius: mobile ? 16 : 20),
        SizedBox(height: mobile ? 16 : 20),
        facts,
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            profile.name,
            style: AppText.display(
              size: mobile ? 38 : 54,
              weight: FontWeight.w600,
              color: p.text,
              letterSpacing: mobile ? -1 : -1.8,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            'I ship procurement, supplier and ERP software, and the AI layer '
            'that sits on top of it.',
            style: AppText.ui(
              size: mobile ? 20 : 22,
              weight: FontWeight.w500,
              color: p.text,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            profile.summary,
            style: AppText.ui(size: 16, color: p.textMuted, height: 1.6),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            VenomButton(
              color: p.primary,
              child: FilledButton(
                onPressed: () => context.go('/contact'),
                child: const Text('Contact me'),
              ),
            ),
            OutlinedButton.icon(
              onPressed: openResume,
              icon: const Icon(LucideIcons.download, size: 16),
              label: const Text('Download resume'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Key results and the latest update: the left column under the title.
class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final current = PortfolioContent.experiences.first;
    final span = RoleSpan.of(current, DateTime.now());
    const metrics = PortfolioContent.impactMetrics;
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Key results'),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < metrics.length; i++) ...[
                if (i > 0) Divider(height: 1, color: p.border),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      SizedBox(
                        width: 108,
                        child: CountUp(
                          metrics[i].value,
                          delay: Reveal.delayFor(i),
                          style: AppText.mono(
                            size: 18,
                            weight: FontWeight.w600,
                            color: p.ink(p.accent),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          metrics[i].label,
                          style: AppText.ui(size: 14, color: p.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        const SectionTitle('Latest update'),
        Panel(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Avatar(size: 32, radius: 8),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Converted from TPM intern to full-time at '
                      '${current.company}',
                      style: AppText.ui(
                        size: 15,
                        weight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    if (span.milestone != null)
                      Text(
                        '${months[span.milestone!.month - 1]} '
                        '${span.milestone!.year}',
                        style: AppText.ui(size: 13, color: p.textFaint),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      'I own delivery from discovery to launch. One product '
                      'lets a client\'s operations team ask its supply-chain '
                      'portal about suppliers, orders and procurement in '
                      'plain language.',
                      style: AppText.ui(
                        size: 15,
                        color: p.textMuted,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Right-hand panel, like an issue's sidebar: the recruiter facts in one
/// column, in the order a screener asks for them.
class _Properties extends StatelessWidget {
  const _Properties();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const profile = PortfolioContent.profile;
    final current = PortfolioContent.experiences.first;
    final education = PortfolioContent.education.first;
    // The sidebar already lists these on wide screens.
    final showProfiles = !AppLayout.hasSidebar(context);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AppText.ui(size: 13, weight: FontWeight.w600, color: p.text),
      ),
    );

    final facts = <Widget>[
      PropertyRow(
        label: 'Availability',
        child: Row(
          children: [
            Dot(p.shipped),
            const SizedBox(width: 8),
            const Flexible(child: Text('Available now')),
          ],
        ),
      ),
      const PropertyRow(
        label: 'Looking for',
        child: Text('Product Manager, APM, 0→1 product roles'),
      ),
      const PropertyRow(
        label: 'Work type',
        child: Text('Full-time, hybrid or remote'),
      ),
      PropertyRow(
        label: 'Current role',
        child: Text('${current.position}, ${current.company}'),
      ),
      PropertyRow(label: 'Location', child: Text(profile.location)),
      PropertyRow(
        label: 'Local time',
        child: RepaintBoundary(
          child: Row(
            children: [
              LiveClock(
                style: AppText.mono(
                  size: 13,
                  weight: FontWeight.w500,
                  color: p.text,
                ),
              ),
              Text(
                '  UTC+5:30',
                style: AppText.ui(size: 13, color: p.textFaint),
              ),
            ],
          ),
        ),
      ),
      PropertyRow(
        label: 'Education',
        child: Text('B.Tech, ${education.institution}'),
      ),
      PropertyRow(
        label: 'Focus',
        // Keeps "SCM × AI" on one line.
        child: Text(
          current.domains.join(', ').replaceAll(' × ', '\u00A0×\u00A0'),
        ),
      ),
    ];
    final links = <Widget>[
      if (showProfiles) ...[
        _LinkLine(
          icon: FontAwesomeIcons.linkedinIn,
          label: 'LinkedIn',
          onTap: () => openExternal(profile.linkedInUrl),
        ),
        _LinkLine(
          icon: FontAwesomeIcons.github,
          label: 'GitHub',
          onTap: () => openExternal(profile.githubUrl),
        ),
      ],
      _LinkLine(
        icon: LucideIcons.mail,
        label: profile.email,
        onTap: () => openExternal('mailto:${profile.email}'),
        trailing: IconButton(
          onPressed: () => copyEmail(context),
          tooltip: 'Copy email address',
          visualDensity: VisualDensity.compact,
          icon: const Icon(LucideIcons.copy, size: 14),
        ),
      ),
      _LinkLine(
        icon: LucideIcons.phone,
        label: profile.phone,
        onTap: () => openExternal('tel:${profile.phone.replaceAll(' ', '')}'),
      ),
    ];

    return Panel(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On tablets one column would be a tall strip of mostly nothing.
          final split = constraints.maxWidth >= 560;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading('At a glance'),
              _Columns(split: split, children: facts),
              const SizedBox(height: 10),
              Divider(height: 1, color: p.border),
              const SizedBox(height: 12),
              heading('Reach me'),
              _Columns(split: split, children: links),
            ],
          );
        },
      ),
    );
  }
}

/// One column, or the same rows read down two.
class _Columns extends StatelessWidget {
  final bool split;
  final List<Widget> children;

  const _Columns({required this.split, required this.children});

  @override
  Widget build(BuildContext context) {
    Widget column(Iterable<Widget> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows.toList(),
    );
    if (!split) return column(children);
    final half = (children.length / 2).ceil();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column(children.take(half))),
        const SizedBox(width: 32),
        Expanded(child: column(children.skip(half))),
      ],
    );
  }
}

class _LinkLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  const _LinkLine({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final touch = AppLayout.isMobile(context);
    return SizedBox(
      height: touch ? 44 : 32,
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: InlineLink(
                label,
                icon: icon,
                onTap: onTap,
                hitPadding: touch ? 12 : 6,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Label on the left, content on the right, on the same 220px column the
/// career roadmap uses. Stacks on narrow screens.
class _LabeledRows extends StatelessWidget {
  final List<(String label, Widget content)> rows;

  const _LabeledRows(this.rows);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final stacked = AppLayout.width(context) < 860;
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: p.border),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Flex(
                direction: stacked ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: stacked ? null : 204,
                    child: Text(
                      rows[i].$1,
                      style: AppText.ui(
                        size: 15,
                        weight: FontWeight.w600,
                        color: p.text,
                        height: 1.6,
                      ),
                    ),
                  ),
                  SizedBox(width: stacked ? 0 : 16, height: stacked ? 4 : 0),
                  if (stacked) rows[i].$2 else Expanded(child: rows[i].$2),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Domains extends StatelessWidget {
  const _Domains();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _LabeledRows([
      for (final d in PortfolioContent.domains)
        (
          d.title,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                d.description,
                style: AppText.ui(size: 15, color: p.text, height: 1.6),
              ),
              const SizedBox(height: 4),
              Text(
                d.tags.join(', '),
                style: AppText.ui(size: 13, color: p.textFaint, height: 1.6),
              ),
            ],
          ),
        ),
    ]);
  }
}

/// Discover, define, deliver: a track of the status glyphs the rest of the
/// site uses, each stage backed by work described elsewhere on the site.
class _Workflow extends StatelessWidget {
  const _Workflow();

  static const _steps = [
    (
      StatusKind.todo,
      'Discover',
      'User interviews, workflow mapping, and problem framing',
      'At Heizen, that meant mapping source-to-pay with client operations '
          'teams.',
    ),
    (
      StatusKind.progress,
      'Define',
      'PRDs, roadmaps, prioritization, and sprint-ready specs',
      'For AI quoting, the spec let a model read each enquiry and left the '
          'pricing to code, behind six checks.',
    ),
    (
      StatusKind.shipped,
      'Deliver',
      'Ship with engineering, measure impact, iterate',
      'Moving 3+ clients off manual and legacy processes cut ₹15–30L a '
          'year in operating costs.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final stacked = AppLayout.width(context) < 860;

    Widget text(int i) {
      final (_, title, detail, example) = _steps[i];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.ui(size: 15, weight: FontWeight.w600, color: p.text),
          ),
          const SizedBox(height: 4),
          Text(detail, style: AppText.ui(size: 15, color: p.text, height: 1.6)),
          const SizedBox(height: 8),
          Text(
            example,
            style: AppText.ui(size: 14, color: p.textMuted, height: 1.6),
          ),
        ],
      );
    }

    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _steps.length; i++)
            FontSafeIntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 3),
                      StatusIcon(_steps[i].$1, size: 16),
                      const SizedBox(height: 4),
                      if (i < _steps.length - 1)
                        Expanded(
                          child: Container(width: 1, color: p.borderStrong),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < _steps.length - 1 ? 24 : 0,
                      ),
                      child: text(i),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusIcon(_steps[i].$1, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child:
                          i < _steps.length - 1
                              ? Container(height: 1, color: p.borderStrong)
                              : const SizedBox(),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 32),
                  child: text(i),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _LabeledRows([
      for (final g in PortfolioContent.skillGroups)
        (
          g.name,
          Text(
            g.skills.join(', '),
            style: AppText.ui(size: 15, color: p.textMuted, height: 1.6),
          ),
        ),
    ]);
  }
}

class _ContactPrompt extends StatelessWidget {
  const _ContactPrompt();

  @override
  Widget build(BuildContext context) =>
  // Hazard yellow needs dark ink in both themes.
  Theme(data: AppTheme.light, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final p = context.palette;
    final mobile = AppLayout.isMobile(context);
    return Container(
      padding: EdgeInsets.all(mobile ? 20 : 32),
      decoration: BoxDecoration(
        color: p.highlight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hiring for a product role?',
            style: AppText.display(
              size: mobile ? 26 : 32,
              color: p.text,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              'I\'m happy to walk you through any of my case studies, '
              'products, or how I\'d approach your problem space. '
              'I reply within 24 hours.',
              style: AppText.ui(size: 16, color: p.text, height: 1.6),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => context.go('/contact'),
                child: const Text('Send a message'),
              ),
              OutlinedButton.icon(
                onPressed: () => copyEmail(context),
                icon: const Icon(LucideIcons.copy, size: 15),
                label: const Text('Copy email address'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
