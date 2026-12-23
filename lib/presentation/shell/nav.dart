import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:portfolio/data/portfolio_content.dart';

class NavItem {
  final String label;

  /// Shorter label for the mobile tab bar.
  final String shortLabel;
  final String route;
  final IconData icon;
  final int? count;

  /// Key pressed after G to jump here, e.g. G then P for Projects.
  final String shortcut;

  const NavItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.shortcut,
    String? shortLabel,
    this.count,
  }) : shortLabel = shortLabel ?? label;
}

class Nav {
  static const overview = NavItem(
    label: 'Overview',
    shortLabel: 'Home',
    route: '/',
    icon: LucideIcons.layoutDashboard,
    shortcut: 'H',
  );
  static const contact = NavItem(
    label: 'Contact',
    route: '/contact',
    icon: LucideIcons.mail,
    shortcut: 'C',
  );
  static final projects = NavItem(
    label: 'Projects',
    route: '/projects',
    icon: LucideIcons.package,
    shortcut: 'P',
    count: PortfolioContent.projects.length + 1,
  );
  static final caseStudies = NavItem(
    label: 'Case studies',
    shortLabel: 'Studies',
    route: '/case-studies',
    icon: LucideIcons.fileText,
    shortcut: 'S',
    count: PortfolioContent.caseStudies.length,
  );
  static final experience = NavItem(
    label: 'Experience',
    route: '/experience',
    icon: LucideIcons.chartGantt,
    shortcut: 'E',
    count: PortfolioContent.experiences.length,
  );
  static final education = NavItem(
    label: 'Education',
    route: '/education',
    icon: LucideIcons.graduationCap,
    shortcut: 'D',
    count: PortfolioContent.education.length,
  );

  static List<NavItem> get primary => const [overview, contact];
  static List<NavItem> get portfolio =>
      [projects, caseStudies, experience, education];
  static List<NavItem> get tabs =>
      [overview, projects, caseStudies, experience, contact];
  static List<NavItem> get all => [...primary, ...portfolio];

  static bool isActive(String location, String route) => route == '/'
      ? location == '/'
      : location == route || location.startsWith('$route/');

  /// Route for a G-then-key shortcut, or null when the key isn't one.
  static String? routeForShortcut(String key) {
    final k = key.toUpperCase();
    for (final item in all) {
      if (item.shortcut == k) return item.route;
    }
    return null;
  }

  /// Breadcrumb trail for a path: (label, route) with a null route for the
  /// current page.
  static List<(String, String?)> crumbs(String location) {
    if (location == '/') return const [('Overview', null)];
    final trail = <(String, String?)>[('Overview', '/')];
    final match = all.where((n) => n.route != '/' && isActive(location, n.route));
    if (match.isEmpty) return [...trail, ('Page not found', null)];
    final section = match.first;
    if (location == section.route) return [...trail, (section.label, null)];
    final slug = location.substring(section.route.length + 1);
    final study = PortfolioContent.caseStudyBySlug(slug);
    return [
      ...trail,
      (section.label, section.route),
      (study?.title ?? 'Not found', null),
    ];
  }

  static bool get isApple =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static String get searchShortcut => isApple ? '⌘K' : 'Ctrl K';
}
