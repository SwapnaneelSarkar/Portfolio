import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/blocs/theme/theme_cubit.dart';
import 'package:portfolio/presentation/shell/command_palette.dart';
import 'package:portfolio/presentation/shell/nav.dart';
import 'package:portfolio/presentation/shell/sidebar.dart';
import 'package:portfolio/presentation/shell/top_bar.dart';
import 'package:portfolio/presentation/ui/actions.dart';
import 'package:portfolio/presentation/widgets/project_sheet.dart';

/// Persistent app frame: sidebar + main panel on desktop, top bar + drawer +
/// tab bar on smaller screens. Pages swap inside it; the frame never
/// re-animates on navigation.
///
/// Keyboard: ⌘K / Ctrl K opens search; G then a letter jumps to a page
/// (G P for Projects), the way issue trackers do it.
class AppShell extends StatefulWidget {
  final String location;
  final Widget child;

  const AppShell({super.key, required this.location, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// Scroll offset at which the overview hero's own buttons have left the
  /// screen and the top bar takes over.
  static const double _heroActionsBottom = 360;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _paletteOpen = false;
  bool _scrolled = false;
  bool _pastHero = false;
  bool _goPending = false;
  Timer? _goTimer;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    // A new page starts at the top.
    if (old.location != widget.location) {
      _scrolled = false;
      _pastHero = false;
    }
  }

  @override
  void dispose() {
    _goTimer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// True while a text field has focus, so letter shortcuts stay out of the
  /// way of typing.
  bool get _typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final keys = HardwareKeyboard.instance;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.keyK &&
        (keys.isMetaPressed || keys.isControlPressed)) {
      _openPalette();
      return true;
    }

    if (keys.isMetaPressed || keys.isControlPressed || keys.isAltPressed) {
      return false;
    }
    if (_paletteOpen || _typing || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }

    final label = key.keyLabel;
    if (_goPending) {
      _goPending = false;
      _goTimer?.cancel();
      final route = Nav.routeForShortcut(label);
      if (route == null) return false;
      _navigate(route);
      return true;
    }
    if (label.toUpperCase() == 'G') {
      _goPending = true;
      _goTimer?.cancel();
      _goTimer = Timer(const Duration(milliseconds: 1200), () {
        _goPending = false;
      });
    }
    return false;
  }

  Future<void> _openPalette() async {
    if (_paletteOpen || !mounted) return;
    _paletteOpen = true;
    await showCommandPalette(context, commands: _commands());
    _paletteOpen = false;
  }

  void _navigate(String route) {
    final scaffold = _scaffoldKey.currentState;
    if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
    context.go(route);
  }

  bool _onScroll(ScrollNotification n) {
    // Only the page's own scroll view (depth 0), not lists nested in it.
    if (n.depth != 0) return false;
    final scrolled = n.metrics.pixels > 2;
    final pastHero = n.metrics.pixels > _heroActionsBottom;
    if (scrolled != _scrolled || pastHero != _pastHero) {
      setState(() {
        _scrolled = scrolled;
        _pastHero = pastHero;
      });
    }
    return false;
  }

  bool get _showTopActions => widget.location != '/' || _pastHero;

  List<Command> _commands() {
    const profile = PortfolioContent.profile;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      for (final item in Nav.all)
        Command(
          group: 'Go to',
          label: item.label,
          icon: item.icon,
          shortcut: ['G', item.shortcut],
          keywords: item.route,
          run: () => _navigate(item.route),
        ),
      Command(
        group: 'Actions',
        label: 'Copy email address',
        icon: LucideIcons.copy,
        hint: profile.email,
        keywords: 'mail contact',
        run: () => copyEmail(context),
      ),
      const Command(
        group: 'Actions',
        label: 'Download resume (PDF)',
        icon: LucideIcons.download,
        hint: 'New tab',
        keywords: 'cv pdf',
        run: openResume,
      ),
      Command(
        group: 'Actions',
        label: 'Open LinkedIn',
        icon: FontAwesomeIcons.linkedinIn,
        hint: 'New tab',
        run: () => openExternal(profile.linkedInUrl),
      ),
      Command(
        group: 'Actions',
        label: 'Open GitHub',
        icon: FontAwesomeIcons.github,
        hint: 'New tab',
        keywords: 'code source',
        run: () => openExternal(profile.githubUrl),
      ),
      Command(
        group: 'Actions',
        label: dark ? 'Switch to light theme' : 'Switch to dark theme',
        icon: dark ? LucideIcons.sun : LucideIcons.moon,
        keywords: 'theme mode appearance',
        run: () => context
            .read<ThemeCubit>()
            .toggle(dark ? Brightness.dark : Brightness.light),
      ),
      for (final project in const [
        PortfolioContent.flagship,
        ...PortfolioContent.projects,
      ])
        Command(
          group: 'Projects',
          label: project.title,
          icon: LucideIcons.package,
          hint: project.period,
          keywords: '${project.description} ${project.technologies.join(' ')}',
          run: () => showProjectSheet(context, project),
        ),
      for (final study in PortfolioContent.caseStudies)
        Command(
          group: 'Case studies',
          label: study.title,
          icon: LucideIcons.fileText,
          hint: 'Case study',
          keywords: '${study.subtitle} ${study.tags.join(' ')}',
          run: () => _navigate('/case-studies/${study.slug}'),
        ),
    ];
  }

  /// The page under the top bar, with a soft shade that appears once the
  /// content has scrolled beneath it.
  Widget _content({Color? color}) {
    final p = context.palette;
    return Expanded(
      child: ColoredBox(
        color: color ?? Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: FocusTraversalGroup(child: widget.child),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: AppMotion.base,
                  opacity: _scrolled ? 1 : 0,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.07),
                          Colors.black.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    if (AppLayout.hasSidebar(context)) {
      return Scaffold(
        key: _scaffoldKey,
        backgroundColor: p.frame,
        body: Row(
          children: [
            SizedBox(
              width: AppLayout.sidebarWidth,
              // Sidebar, then page: Tab finishes one before the other.
              child: FocusTraversalGroup(
                child: Sidebar(
                  location: widget.location,
                  onSearch: _openPalette,
                  onNavigate: _navigate,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: p.page,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: p.isDark ? 0.3 : 0.04,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: FocusTraversalGroup(
                    child: Column(
                      children: [
                        TopBar(
                          location: widget.location,
                          compact: false,
                          showActions: _showTopActions,
                          onMenu: () {},
                          onSearch: _openPalette,
                        ),
                        _content(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      // The ink top bar runs up under the status bar.
      backgroundColor: p.frame,
      drawer: Drawer(
        width: 280,
        child: SafeArea(
          child: Sidebar(
            location: widget.location,
            onSearch: () {
              _scaffoldKey.currentState?.closeDrawer();
              _openPalette();
            },
            onNavigate: _navigate,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TopBar(
              location: widget.location,
              compact: true,
              showActions: _showTopActions,
              onMenu: () => _scaffoldKey.currentState?.openDrawer(),
              onSearch: _openPalette,
            ),
            _content(color: p.page),
          ],
        ),
      ),
      bottomNavigationBar: AppLayout.isMobile(context)
          ? MobileTabBar(location: widget.location)
          : null,
    );
  }
}
