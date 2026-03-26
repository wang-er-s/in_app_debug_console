import 'package:flutter/material.dart';

import '../models/debug_log_entry.dart';

class DebugLogList extends StatelessWidget {
  const DebugLogList({
    super.key,
    required this.logs,
    this.emptyText = '当前没有日志',
  });

  final List<DebugLogEntry> logs;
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
        return ListTile(
          title: Text(log.message),
          subtitle: Text(
            '${log.level.label} · ${log.tag ?? 'untagged'} · ${log.timestamp.toIso8601String()}',
          ),
        );
      },
    );
  }
}
