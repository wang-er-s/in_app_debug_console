import 'package:flutter/material.dart';

import '../models/debug_log_level.dart';

class DebugFilterBar extends StatelessWidget {
  const DebugFilterBar({
    super.key,
    required this.activeFilters,
    required this.onChanged,
    this.onClearLogs,
  });

  final Set<DebugLogLevel> activeFilters;
  final ValueChanged<Set<DebugLogLevel>> onChanged;
  final VoidCallback? onClearLogs;

  @override
  Widget build(BuildContext context) {
    final allSelected = activeFilters.length == DebugLogLevel.values.length;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilterChip(
          label: const Text('全部'),
          selected: allSelected,
          onSelected: (_) => onChanged(DebugLogLevel.values.toSet()),
        ),
        for (final level in DebugLogLevel.values)
          FilterChip(
            label: Text(level.label),
            selected:
                activeFilters.length == 1 && activeFilters.contains(level),
            onSelected: (_) => onChanged({level}),
          ),
        if (onClearLogs != null)
          TextButton(onPressed: onClearLogs, child: const Text('清空日志')),
      ],
    );
  }
}
