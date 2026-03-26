import 'package:flutter/material.dart';

import '../models/debug_action_group.dart';

class DebugActionPanel extends StatelessWidget {
  const DebugActionPanel({
    super.key,
    required this.groups,
    required this.onActionPressed,
    this.emptyText = '当前没有已注册的动作',
  });

  final List<DebugActionGroup> groups;
  final ValueChanged<String> onActionPressed;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(emptyText, textAlign: TextAlign.center),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final group in groups) ...[
          Text(group.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final action in group.actions)
                  FilledButton.tonal(
                    onPressed: action.enabled
                        ? () => onActionPressed(action.id)
                        : null,
                    child: Text(action.label),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
