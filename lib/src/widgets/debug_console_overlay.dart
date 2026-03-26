import 'package:flutter/material.dart';

import '../controller/debug_console_controller.dart';
import '../models/debug_console_theme.dart';
import 'debug_action_panel.dart';
import 'debug_filter_bar.dart';
import 'debug_log_list.dart';

class DebugConsoleOverlay extends StatelessWidget {
  const DebugConsoleOverlay({
    super.key,
    required this.controller,
    this.theme = const DebugConsoleTheme(),
    this.onActionPressed,
  });

  final DebugConsoleController controller;
  final DebugConsoleTheme theme;
  final ValueChanged<String>? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final actionHandler =
        onActionPressed ?? (id) => controller.executeAction(id);

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          widthFactor: 0.96,
          heightFactor: 0.78,
          child: Material(
            color: theme.backgroundColor,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                final logPane = Card(
                  margin: EdgeInsets.zero,
                  child: DebugLogList(
                    logs: controller.filteredLogs,
                    theme: theme,
                    emptyText: '当前筛选条件下没有日志',
                  ),
                );
                final actionPane = Card(
                  margin: EdgeInsets.zero,
                  child: DebugActionPanel(
                    groups: controller.actionGroups,
                    onActionPressed: actionHandler,
                  ),
                );

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Debug Console',
                              style: TextStyle(
                                color: theme.foregroundColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: controller.hide,
                            tooltip: '关闭控制台',
                            color: theme.foregroundColor,
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DebugFilterBar(
                        activeFilters: controller.activeFilters,
                        onChanged: controller.setFilters,
                        onClearLogs: controller.clearLogs,
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: isWide
                            ? Row(
                                children: [
                                  Expanded(child: logPane),
                                  const SizedBox(width: 12),
                                  Expanded(child: actionPane),
                                ],
                              )
                            : Column(
                                children: [
                                  Expanded(child: logPane),
                                  const SizedBox(height: 12),
                                  Expanded(child: actionPane),
                                ],
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
