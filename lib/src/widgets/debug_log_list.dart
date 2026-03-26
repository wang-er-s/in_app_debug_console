import 'package:flutter/material.dart';

import '../models/debug_console_theme.dart';
import '../models/debug_log_entry.dart';
import '../models/debug_log_level.dart';

class DebugLogList extends StatelessWidget {
  const DebugLogList({
    super.key,
    required this.logs,
    this.theme = const DebugConsoleTheme(),
    this.emptyText = '当前没有日志',
  });

  final List<DebugLogEntry> logs;
  final DebugConsoleTheme theme;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(emptyText, textAlign: TextAlign.center),
        ),
      );
    }

    return ListView.separated(
      itemCount: logs.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final log = logs[index];
        final levelColor = _resolveLevelColor(log.level);
        return ListTile(
          leading: Icon(Icons.circle, size: 10, color: levelColor),
          title: Text(log.message, style: TextStyle(color: levelColor)),
          subtitle: Text(
            '${log.level.label} · ${log.tag ?? 'untagged'} · ${log.timestamp.toIso8601String()}',
            style: TextStyle(color: levelColor.withValues(alpha: 0.8)),
          ),
        );
      },
    );
  }

  Color _resolveLevelColor(DebugLogLevel level) {
    switch (level) {
      case DebugLogLevel.info:
        return theme.infoColor;
      case DebugLogLevel.warning:
        return theme.warningColor;
      case DebugLogLevel.error:
        return theme.errorColor;
    }
  }
}
