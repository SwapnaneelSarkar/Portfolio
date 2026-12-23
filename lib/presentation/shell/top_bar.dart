import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/motion.dart';
import 'package:portfolio/presentation/blocs/theme/theme_cubit.dart';
import 'package:portfolio/presentation/shell/nav.dart';
import 'package:portfolio/presentation/ui/actions.dart';
import 'package:portfolio/presentation/ui/primitives.dart';

/// Header of the main panel: where you are on the left, the two things a
/// recruiter came for (resume, contact) on the right.
class TopBar extends StatelessWidget {
  final String location;
  final bool compact;

  /// Off while the overview's hero shows the same two buttons, so the first
  /// screen has a single primary action.
  final bool showActions;
  final VoidCallback onMenu;
  final VoidCallback onSearch;

  const TopBar({
    super.key,
    required this.location,
    required this.compact,
    this.showActions = true,
    required this.onMenu,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) => compact
      ? Theme(data: AppTheme.railOf(context), child: Builder(builder: _build))
      : _build(context);

  Widget _build(BuildContext context) {
    final p = context.palette;
    final dark = context.showsDark;
    final mobile = AppLayout.isMobile(context);
    final onContact = location == '/contact';

    final actions = ExcludeFocus(
      excluding: !showActions,
      child: ExcludeSemantics(
        excluding: !showActions,
        child: IgnorePointer(
          ignoring: !showActions,
          child: AnimatedOpacity(
            duration: AppMotion.base,
            curve: AppMotion.enter,
            opacity: showActions ? 1 : 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: openResume,
                  icon: const Icon(
                    LucideIcons.download,
                    size: 16,
                  ),
                  label: const Text('Resume'),
                ),
                if (!onContact) ...[
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => context.go('/contact'),
                    child: const Text('Contact'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return Container(
      height: AppLayout.topBarHeight,
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 16),
      decoration: BoxDecoration(
        // On small screens this is the only ink the frame gets to show.
        color: compact ? p.frame : p.page,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          if (compact) ...[
            IconButton(
              onPressed: onMenu,
              tooltip: 'Open menu',
              icon: const Icon(LucideIcons.menu),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: mobile
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: _MobileTitle(location: location),
                  )
                : _Breadcrumbs(location: location),
          ),
          // Before the icons here, so hiding them leaves no hole.
          if (!mobile && compact) actions,
          if (compact)
            IconButton(
              onPressed: onSearch,
              tooltip: 'Search (${Nav.searchShortcut})',
              icon: const Icon(LucideIcons.search),
            ),
          if (compact)
            IconButton(
              onPressed: () => context
                  .read<ThemeCubit>()
                  .toggle(dark ? Brightness.dark : Brightness.light),
              tooltip: dark ? 'Switch to light theme' : 'Switch to dark theme',
              icon: Icon(
                dark ? LucideIcons.sun : LucideIcons.moon,
              ),
            ),
          if (!mobile && !compact) actions,
        ],
      ),
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  final String location;

  const _Breadcrumbs({required this.location});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final crumbs = Nav.crumbs(location);
    return Semantics(
      label: 'Breadcrumb',
      child: Row(
        children: [
          for (var i = 0; i < crumbs.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(LucideIcons.chevronRight, size: 15, color: p.textFaint),
              ),
            if (crumbs[i].$2 != null)
              InlineLink(
                crumbs[i].$1,
                onTap: () => context.go(crumbs[i].$2!),
              )
            else
              Flexible(
                child: Text(
                  crumbs[i].$1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.ui(
                    size: 14,
                    weight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MobileTitle extends StatelessWidget {
  final String location;

  const _MobileTitle({required this.location});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: () => context.go('/'),
      semanticLabel: 'Swapnaneel Sarkar, go to overview',
      builder: (context, s) => Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Avatar(size: 26, radius: 7),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                Nav.crumbs(location).last.$1,
                overflow: TextOverflow.ellipsis,
                style: AppText.ui(
                  size: 15,
                  weight: FontWeight.w600,
                  color: p.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom tab bar for phones.
class MobileTabBar extends StatelessWidget {
  final String location;

  const MobileTabBar({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              for (final item in Nav.tabs)
                Expanded(
                  child: _Tab(
                    item: item,
                    active: Nav.isActive(location, item.route),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final NavItem item;
  final bool active;

  const _Tab({required this.item, required this.active});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = active ? p.text : p.textFaint;
    return Pressable(
      onTap: () => context.go(item.route),
      semanticLabel: item.label,
      isLink: true,
      builder: (context, s) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 18,
            height: 2,
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: active ? p.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Icon(item.icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            item.shortLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.ui(
              size: 11,
              weight: active ? FontWeight.w600 : FontWeight.w500,
              color: color,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
