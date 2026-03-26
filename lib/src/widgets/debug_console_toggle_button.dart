import 'package:flutter/material.dart';

import '../controller/debug_console_controller.dart';
import '../models/debug_console_theme.dart';
import '../utils/log_level_color_resolver.dart';

class DebugConsoleToggleButton extends StatelessWidget {
  static const Key draggableAreaKey = Key('debug_console_toggle_button');

  const DebugConsoleToggleButton({
    super.key,
    required this.controller,
    this.theme = const DebugConsoleTheme(),
    this.onPressed,
    this.resetAttentionOnOpen = true,
  });

  final DebugConsoleController controller;
  final DebugConsoleTheme theme;
  final VoidCallback? onPressed;
  final bool resetAttentionOnOpen;

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats;
    final statusColor = resolveLogLevelColor(stats: stats, theme: theme);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap:
            onPressed ??
            () => controller.toggle(resetAttentionOnShow: resetAttentionOnOpen),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          key: draggableAreaKey,
          decoration: BoxDecoration(
            color: theme.backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: statusColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: DefaultTextStyle(
            style: TextStyle(color: theme.foregroundColor),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  controller.isVisible
                      ? Icons.bug_report
                      : Icons.bug_report_outlined,
                  color: statusColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.isVisible ? '隐藏控制台' : '打开控制台',
                      style: TextStyle(
                        color: theme.foregroundColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'I ${stats.infoCount}  W ${stats.warningCount}  E ${stats.errorCount}',
                      style: TextStyle(
                        color: theme.foregroundColor.withValues(alpha: 0.78),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
