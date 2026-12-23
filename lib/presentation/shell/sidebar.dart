import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/presentation/blocs/theme/theme_cubit.dart';
import 'package:portfolio/presentation/shell/nav.dart';
import 'package:portfolio/presentation/ui/actions.dart';
import 'package:portfolio/presentation/ui/primitives.dart';

class Sidebar extends StatelessWidget {
  final String location;
  final VoidCallback onSearch;

  /// Called with a route when an item is picked; the shell decides how to
  /// navigate (and closes the drawer on small screens).
  final ValueChanged<String> onNavigate;

  const Sidebar({
    super.key,
    required this.location,
    required this.onSearch,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) =>
      Theme(data: AppTheme.railOf(context), child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    const profile = PortfolioContent.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
          child: _WorkspaceHeader(onHome: () => onNavigate('/')),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _SearchField(onTap: onSearch),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final item in Nav.primary)
                _NavTile(
                  icon: item.icon,
                  label: item.label,
                  active: Nav.isActive(location, item.route),
                  onTap: () => onNavigate(item.route),
                ),
              const _GroupLabel('Portfolio'),
              for (final item in Nav.portfolio)
                _NavTile(
                  icon: item.icon,
                  label: item.label,
                  count: item.count,
                  active: Nav.isActive(location, item.route),
                  onTap: () => onNavigate(item.route),
                ),
              const _GroupLabel('Links'),
              const _NavTile(
                icon: LucideIcons.download,
                label: 'Resume (PDF)',
                external: true,
                onTap: openResume,
              ),
              _NavTile(
                icon: FontAwesomeIcons.linkedinIn,
                label: 'LinkedIn',
                external: true,
                onTap: () => openExternal(profile.linkedInUrl),
              ),
              _NavTile(
                icon: FontAwesomeIcons.github,
                label: 'GitHub',
                external: true,
                onTap: () => openExternal(profile.githubUrl),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          child: _HiringCard(onTap: () => onNavigate('/contact')),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 0, 8, 10),
          child: ThemeSwitchTile(),
        ),
      ],
    );
  }
}

/// Avatar + name. Clicking it five times in a row opens the hidden game.
class _WorkspaceHeader extends StatefulWidget {
  final VoidCallback onHome;

  const _WorkspaceHeader({required this.onHome});

  @override
  State<_WorkspaceHeader> createState() => _WorkspaceHeaderState();
}

class _WorkspaceHeaderState extends State<_WorkspaceHeader> {
  int _clicks = 0;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  void _onTap() {
    final now = DateTime.now();
    _clicks = now.difference(_last).inMilliseconds < 600 ? _clicks + 1 : 1;
    _last = now;
    if (_clicks >= 5) {
      _clicks = 0;
      context.push('/easter-egg');
      return;
    }
    widget.onHome();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: _onTap,
      semanticLabel: 'Swapnaneel Sarkar, go to overview',
      builder: (context, s) => AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: s.hovered ? p.hover : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Avatar(size: 30, radius: 8),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PortfolioContent.profile.name,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.ui(
                      size: 14,
                      weight: FontWeight.w600,
                      color: p.text,
                      height: 1.25,
                    ),
                  ),
                  Text(
                    PortfolioContent.profile.title,
                    style: AppText.ui(
                      size: 12,
                      color: p.textFaint,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchField({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Search, ${Nav.searchShortcut}',
      builder: (context, s) => AnimatedContainer(
        duration: AppMotion.fast,
        height: 34,
        padding: const EdgeInsets.only(left: 10, right: 6),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: s.hovered ? p.borderStrong : p.border),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.search, size: 16, color: p.textFaint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Search or jump to…',
                style: AppText.ui(size: 13, color: p.textFaint),
              ),
            ),
            // No keyboard to press it on when this is a phone's drawer.
            if (AppLayout.hasSidebar(context)) Kbd(Nav.searchShortcut),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String label;

  const _GroupLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 24, 10, 8),
      child: Text(
        label,
        style: AppText.ui(
          size: 12,
          weight: FontWeight.w500,
          color: context.palette.textFaint,
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final bool external;
  final int? count;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.external = false,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Pressable(
        onTap: onTap,
        isLink: true,
        semanticLabel: external ? '$label, opens in a new tab' : label,
        builder: (context, s) => AnimatedContainer(
          duration: AppMotion.fast,
          height: 32,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: active
                ? p.selected
                : s.hovered
                    ? p.hover
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // "You are here" mark on the tile's edge.
              if (active)
                Positioned(
                  left: 0,
                  top: 8,
                  bottom: 8,
                  width: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(3),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      child: Icon(
                        icon,
                        size: 16,
                        color: active ? p.text : p.textMuted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.ui(
                          size: 14,
                          weight: active ? FontWeight.w600 : FontWeight.w500,
                          color: active || s.hovered ? p.text : p.textMuted,
                        ),
                      ),
                    ),
                    if (count != null)
                      Text(
                        '$count',
                        style: AppText.mono(size: 12, color: p.textFaint),
                      ),
                    if (external)
                      Icon(LucideIcons.arrowUpRight, size: 13, color: p.textFaint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The way to reach me from any page. It asks rather than repeats the
/// availability line the overview already opens with.
class _HiringCard extends StatelessWidget {
  final VoidCallback onTap;

  const _HiringCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Panel(
      onTap: onTap,
      semanticLabel: 'Hiring for product? Send me a message.',
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hiring for product?',
            style: AppText.ui(
              size: 13,
              weight: FontWeight.w600,
              color: p.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'I reply within 24 hours',
            style: AppText.ui(size: 12, color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

class ThemeSwitchTile extends StatelessWidget {
  const ThemeSwitchTile({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = context.showsDark;
    void toggle() => context
        .read<ThemeCubit>()
        .toggle(dark ? Brightness.dark : Brightness.light);
    return Pressable(
      onTap: toggle,
      semanticLabel: dark ? 'Switch to light theme' : 'Switch to dark theme',
      builder: (context, s) => AnimatedContainer(
        duration: AppMotion.fast,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: s.hovered ? p.hover : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              dark ? LucideIcons.moon : LucideIcons.sun,
              size: 16,
              color: p.textMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Dark theme',
                style: AppText.ui(
                  size: 14,
                  weight: FontWeight.w500,
                  color: p.textMuted,
                ),
              ),
            ),
            _MiniSwitch(on: dark),
          ],
        ),
      ),
    );
  }
}

class _MiniSwitch extends StatelessWidget {
  final bool on;

  const _MiniSwitch({required this.on});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedContainer(
      duration: AppMotion.fast,
      width: 28,
      height: 16,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: on ? p.primary : p.borderStrong,
        borderRadius: BorderRadius.circular(99),
      ),
      child: AnimatedAlign(
        duration: AppMotion.fast,
        curve: AppMotion.enter,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: on ? p.onPrimary : Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
