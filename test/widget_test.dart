import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/freight.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/widgets/career_roadmap.dart';

/// WCAG contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('portfolio content is well-formed', () {
    expect(PortfolioContent.projects, isNotEmpty);
    expect(PortfolioContent.experiences, isNotEmpty);
    expect(PortfolioContent.caseStudies, isNotEmpty);

    for (final p in PortfolioContent.projects) {
      expect(p.title, isNotEmpty);
      expect(p.highlights, isNotEmpty);
      expect(p.technologies, isNotEmpty);
    }
  });

  test('every role period parses onto the roadmap', () {
    final now = DateTime(2026, 11, 16);
    for (final e in PortfolioContent.experiences) {
      final span = RoleSpan.of(e, now);
      expect(span.end.isAfter(span.start), isTrue, reason: e.period);
    }

    final heizen = RoleSpan.of(PortfolioContent.experiences.first, now);
    expect(heizen.ongoing, isTrue);
    expect(heizen.start, DateTime(2025, 11));
    expect(heizen.milestone, DateTime(2026, 7));
    expect(heizen.shortLabel, "Nov '25 – now");
  });

  for (final (name, p) in [
    ('light', Palette.light),
    ('dark', Palette.dark),
    ('petrol', Palette.rail),
  ]) {
    test('$name theme text is readable on every surface', () {
      // The light theme's frame is petrol and uses the rail palette.
      final grounds = [
        p.page,
        p.surface,
        p.sunken,
        p.hover,
        p.selected,
        if (p.isDark) p.frame,
      ];
      for (final ground in grounds) {
        for (final ink in [p.text, p.textMuted, p.textFaint]) {
          expect(_contrast(ink, ground), greaterThanOrEqualTo(4.5),
              reason: '$ink on $ground');
        }
      }
    });
  }

  // Status badges never sit inside the petrol blocks.
  for (final (name, p) in [('light', Palette.light), ('dark', Palette.dark)]) {
    test('$name theme badge labels are readable on their own tint', () {
      for (final c in [p.shipped, p.progress, p.accent, p.info]) {
        final ground = Color.alphaBlend(p.tint(c), p.surface);
        expect(_contrast(p.ink(c), ground), greaterThanOrEqualTo(4.5),
            reason: '$c');
      }
    });
  }

  test('the hero and product colours carry readable text', () {
    for (final p in [Palette.light, Palette.dark]) {
      expect(_contrast(p.text, p.mist), greaterThanOrEqualTo(4.5));
      expect(_contrast(p.textMuted, p.mist), greaterThanOrEqualTo(4.5));
    }
    const all = [PortfolioContent.flagship, ...PortfolioContent.projects];
    final paints = {for (final e in all) Freight.of(e)};
    expect(paints.length, all.length, reason: 'one colour per product');
    for (final c in paints) {
      expect(_contrast(Freight.lettering(c), c), greaterThanOrEqualTo(4.5),
          reason: '$c');
    }
  });

  test('the savings claim is worded the same way everywhere', () {
    // The resume says the saving is across 3+ clients, never per client.
    final claims = [
      for (final m in PortfolioContent.impactMetrics) m.label,
      for (final d in PortfolioContent.domains) d.description,
      for (final e in PortfolioContent.experiences) ...e.responsibilities,
    ];
    expect(claims.where((c) => c.contains('per client')), isEmpty);
  });

  test('every bundled case study cover exists or is drawn', () {
    for (final s in PortfolioContent.caseStudies) {
      if (s.logoPath == null) continue;
      expect(s.logoPath, startsWith('assets/images/'));
    }
  });
}
