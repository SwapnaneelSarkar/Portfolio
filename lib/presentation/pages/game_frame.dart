import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';

/// Shared page for the hidden games: a way back, the name, a line of stats,
/// and a centred board that never outgrows the screen.
class GameFrame extends StatelessWidget {
  final String title;
  final String hint;
  final List<(String label, String value)> stats;
  final VoidCallback onRestart;
  final Widget board;
  final (String label, String route) other;

  const GameFrame({
    super.key,
    required this.title,
    required this.hint,
    required this.stats,
    required this.onRestart,
    required this.board,
    required this.other,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Leaves room for the header and footer lines around a square board.
    final side = (MediaQuery.sizeOf(context).height - 300).clamp(240.0, 480.0);
    return Scaffold(
      backgroundColor: p.frame,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/'),
                  icon: const Icon(LucideIcons.arrowLeft, size: 16),
                  label: const Text('Back to the portfolio'),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: side),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: AppText.display(size: 32, color: p.text),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final (label, value) in stats) ...[
                            Text(
                              '$label ',
                              style: AppText.ui(size: 14, color: p.textMuted),
                            ),
                            Text(
                              value,
                              style: AppText.mono(
                                size: 14,
                                weight: FontWeight.w600,
                                color: p.text,
                              ),
                            ),
                            const SizedBox(width: 20),
                          ],
                          const Spacer(),
                          IconButton(
                            onPressed: onRestart,
                            tooltip: 'Start again',
                            icon: const Icon(LucideIcons.rotateCcw),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AspectRatio(aspectRatio: 1, child: board),
                      const SizedBox(height: 12),
                      Text(
                        hint,
                        style: AppText.ui(size: 13, color: p.textFaint),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton(
                          onPressed: () => context.pushReplacement(other.$2),
                          child: Text(other.$1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Message over the board: before a game, when paused, and at the end.
class BoardMessage extends StatelessWidget {
  final String title;
  final String? detail;
  final String action;
  final VoidCallback onAction;

  const BoardMessage({
    super.key,
    required this.title,
    required this.action,
    required this.onAction,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      color: p.surface.withValues(alpha: 0.88),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.ui(size: 18, weight: FontWeight.w600, color: p.text),
          ),
          if (detail != null) ...[
            const SizedBox(height: 4),
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: AppText.ui(size: 14, color: p.textMuted),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}
