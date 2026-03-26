import 'package:flutter/material.dart';
import 'package:in_app_debug_console/in_app_debug_console.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'In App Debug Console Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const ExampleHomePage(),
    );
  }
}

class ExampleHomePage extends StatefulWidget {
  const ExampleHomePage({super.key});

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage> {
  late final DebugConsoleController _controller = DebugConsoleController()
    ..addListener(_handleControllerChanged);
  final DebugConsoleTheme _theme = const DebugConsoleTheme();
  String _lastActionResult = '尚未执行动作';
  bool _enabled = true;
  bool _releaseModeActionEnabled = false;
  DebugLogLevel _printLevel = DebugLogLevel.info;

  late final List<DebugLogEntry> _seedLogs = <DebugLogEntry>[
    DebugLogEntry(
      message: '应用已启动，调试控制台占位接入成功。',
      level: DebugLogLevel.info,
      timestamp: DateTime(2026, 3, 26, 15, 0),
      tag: 'bootstrap',
    ),
    DebugLogEntry(
      message: '可通过入口按钮、筛选栏与动作面板验证宿主工程接入链路。',
      level: DebugLogLevel.warning,
      timestamp: DateTime(2026, 3, 26, 15, 1),
      tag: 'guide',
    ),
    DebugLogEntry(
      message: '示例错误日志，用于验证 error 优先颜色策略。',
      level: DebugLogLevel.error,
      timestamp: DateTime(2026, 3, 26, 15, 2),
      tag: 'sample',
    ),
  ];

  late final List<DebugAction> _seedActions = <DebugAction>[
    DebugAction(
      id: 'seed-warning-log',
      label: '写入 Warning 日志',
      group: '调试快捷操作',
      onExecute: () async {
        DebugConsoleLog.warning(
          '通过 executeAction 写入的 warning 日志',
          tag: 'action',
        );
      },
    ),
    DebugAction(
      id: 'clear-preview',
      label: '清空预览日志',
      group: '调试快捷操作',
      onExecute: () async {
        _controller.clearLogs();
      },
      isEnabled: () => _controller.logs.isNotEmpty,
    ),
    DebugAction(
      id: 'toggle-visibility-preview',
      label: '切换控制台可见性',
      group: '状态预览',
      onExecute: () async {
        _controller.toggle();
      },
    ),
    DebugAction(
      id: 'extremely-long-action-label-preview',
      label: '这是一个超长动作标签，用于验证动作面板在长标签场景下的可读性和滚动行为',
      group: '状态预览',
      onExecute: () async {
        DebugConsoleLog.info('执行了长标签动作', tag: 'long-label');
      },
    ),
    DebugAction(
      id: 'copy-summary',
      label: '写入当前统计摘要',
      group: '结果反馈',
      onExecute: () async {
        final stats = _controller.stats;
        DebugConsoleLog.info(
          '当前统计摘要：info=${stats.infoCount} warning=${stats.warningCount} error=${stats.errorCount}',
          tag: 'summary',
        );
      },
    ),
    DebugAction(
      id: 'release-mode-check',
      label: '仅发布模式启用的动作',
      group: '结果反馈',
      onExecute: () async {
        DebugConsoleLog.info('发布模式动作已执行', tag: 'release-only');
      },
      isEnabled: () => _releaseModeActionEnabled,
    ),
  ];

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _seedDemoData() {
    _controller.clearLogs();
    for (final log in _seedLogs) {
      DebugConsoleLog.add(log);
    }
    _controller.registerActions(_seedActions);
    setState(() {
      _releaseModeActionEnabled = false;
      _lastActionResult = '已恢复日志、动作和分组演示数据';
    });
  }

  void _appendLog(DebugLogLevel level) {
    final message = '手动写入的 ${level.label} 日志 #${_controller.logs.length + 1}';
    switch (level) {
      case DebugLogLevel.info:
        DebugConsoleLog.info(message, tag: 'manual');
      case DebugLogLevel.warning:
        DebugConsoleLog.warning(message, tag: 'manual');
      case DebugLogLevel.error:
        DebugConsoleLog.error(message, tag: 'manual');
    }
  }

  void _appendBatchLogs() {
    DebugConsoleLog.info('批量写入 info 日志', tag: 'batch');
    DebugConsoleLog.warning('批量写入 warning 日志', tag: 'batch');
    DebugConsoleLog.error('批量写入 error 日志', tag: 'batch');
  }

  void _setSingleFilter(DebugLogLevel level) {
    _controller.setFilters({level});
    setState(() {
      _lastActionResult = '已切换筛选：${level.label}';
    });
  }

  void _clearFilters() {
    _controller.setFilters(DebugLogLevel.values.toSet());
    setState(() {
      _lastActionResult = '已恢复全部筛选';
    });
  }

  void _registerSampleActions() {
    _controller.registerActions(_seedActions);
    setState(() {
      _lastActionResult = '已注册 ${_seedActions.length} 个动作';
    });
  }

  void _registerSingleAction() {
    _controller.registerAction(
      DebugAction(
        id: 'seed-error-log',
        label: '动态写入 Error 日志',
        group: '动态动作',
        onExecute: () async {
          DebugConsoleLog.error(
            '通过 registerAction 动态加入的 error 日志',
            tag: 'dynamic-action',
          );
        },
      ),
    );
    setState(() {
      _lastActionResult = '已动态注册动作：动态写入 Error 日志';
    });
  }

  void _registerDisabledAction() {
    _controller.registerAction(
      DebugAction(
        id: 'disabled-preview',
        label: '禁用态动作示例',
        group: '动态动作',
        onExecute: () async {},
        isEnabled: () => false,
      ),
    );
    setState(() {
      _lastActionResult = '已注册禁用态动作';
    });
  }

  void _unregisterClearAction() {
    _controller.unregisterAction('clear-preview');
    setState(() {
      _lastActionResult = '已移除动作：清空预览日志';
    });
  }

  Future<void> _runAction(String actionId) async {
    final result = await _controller.executeAction(actionId);
    setState(() {
      _lastActionResult = result.message ?? actionId;
    });
  }

  void _toggleEnabled() {
    setState(() {
      _enabled = !_enabled;
    });
  }

  void _toggleReleaseModeAction() {
    setState(() {
      _releaseModeActionEnabled = !_releaseModeActionEnabled;
      _controller.registerActions(_seedActions);
      _lastActionResult = _releaseModeActionEnabled
          ? '已启用发布模式专属动作'
          : '已禁用发布模式专属动作';
    });
  }

  void _setPrintLevel(DebugLogLevel? level) {
    if (level == null) {
      return;
    }

    DebugConsoleLog.setMinimumPrintLevel(level);
    setState(() {
      _printLevel = level;
      _lastActionResult = '已设置控制台打印等级：${level.label}';
    });
  }

  @override
  void initState() {
    super.initState();
    DebugConsoleLog.setMinimumPrintLevel(_printLevel);
    _seedDemoData();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleControllerChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = _controller.stats;
    final statusColor = resolveLogLevelColor(stats: stats, theme: _theme);
    final filterSummary = _controller.activeFilters.isEmpty
        ? '无筛选'
        : _controller.activeFilters.map((level) => level.label).join(' / ');
    final actionGroups = _controller.actionGroups;

    return InAppDebugConsole(
      controller: _controller,
      theme: _theme,
      enabled: _enabled,
      child: Scaffold(
        appBar: AppBar(title: const Text('Debug Console Example')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  kToolbarHeight -
                  MediaQuery.paddingOf(context).top -
                  MediaQuery.paddingOf(context).bottom -
                  32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '任务 11：example 发布前演示示例',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: () => _appendLog(DebugLogLevel.info),
                      child: const Text('写入 Info'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _appendLog(DebugLogLevel.warning),
                      child: const Text('写入 Warning'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _appendLog(DebugLogLevel.error),
                      child: const Text('写入 Error'),
                    ),
                    OutlinedButton(
                      onPressed: _appendBatchLogs,
                      child: const Text('批量写入日志'),
                    ),
                    TextButton(
                      onPressed: _seedDemoData,
                      child: const Text('恢复完整演示数据'),
                    ),
                    OutlinedButton(
                      onPressed: _toggleEnabled,
                      child: Text(_enabled ? '禁用调试 UI' : '启用调试 UI'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('仅看 Info'),
                      selected:
                          _controller.activeFilters.length == 1 &&
                          _controller.activeFilters.contains(
                            DebugLogLevel.info,
                          ),
                      onSelected: (_) => _setSingleFilter(DebugLogLevel.info),
                    ),
                    FilterChip(
                      label: const Text('仅看 Warning'),
                      selected:
                          _controller.activeFilters.length == 1 &&
                          _controller.activeFilters.contains(
                            DebugLogLevel.warning,
                          ),
                      onSelected: (_) =>
                          _setSingleFilter(DebugLogLevel.warning),
                    ),
                    FilterChip(
                      label: const Text('仅看 Error'),
                      selected:
                          _controller.activeFilters.length == 1 &&
                          _controller.activeFilters.contains(
                            DebugLogLevel.error,
                          ),
                      onSelected: (_) => _setSingleFilter(DebugLogLevel.error),
                    ),
                    ActionChip(
                      label: const Text('恢复全部筛选'),
                      onPressed: _clearFilters,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: _registerSampleActions,
                      child: const Text('重新注册示例动作'),
                    ),
                    FilledButton.tonal(
                      onPressed: _registerSingleAction,
                      child: const Text('动态注册 Error 动作'),
                    ),
                    FilledButton.tonal(
                      onPressed: _registerDisabledAction,
                      child: const Text('注册禁用态动作'),
                    ),
                    OutlinedButton(
                      onPressed: _unregisterClearAction,
                      child: const Text('移除清空动作'),
                    ),
                    TextButton(
                      onPressed: () => _runAction('toggle-visibility-preview'),
                      child: const Text('通过动作切换浮层'),
                    ),
                    OutlinedButton(
                      onPressed: _toggleReleaseModeAction,
                      child: Text(
                        _releaseModeActionEnabled ? '禁用发布模式动作' : '启用发布模式动作',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('最近动作结果：$_lastActionResult'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('终端打印等级：'),
                    const SizedBox(width: 12),
                    DropdownButton<DebugLogLevel>(
                      value: _printLevel,
                      onChanged: _setPrintLevel,
                      items: DebugLogLevel.values
                          .map(
                            (level) => DropdownMenuItem<DebugLogLevel>(
                              value: level,
                              child: Text(level.label),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  color: statusColor.withValues(alpha: 0.12),
                  child: ListTile(
                    title: Text(
                      '当前颜色策略：${stats.highestLevel?.label ?? 'Empty'}',
                    ),
                    subtitle: Text(
                      'Info ${stats.infoCount} / Warning ${stats.warningCount} / Error ${stats.errorCount} | 过滤：$filterSummary | 可见：${_controller.isVisible} | 动作组：${actionGroups.length} | enabled: $_enabled',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '演示清单',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        const Text('1. 使用右下角入口按钮验证宿主页面零侵入接入。'),
                        const Text('2. 通过筛选栏和上方 FilterChip 验证日志过滤。'),
                        const Text('3. 通过动态注册、移除与禁用态动作验证动作面板。'),
                        const Text('4. 观察最近动作结果与统计卡片，确认执行反馈。'),
                        const SizedBox(height: 24),
                        Text(
                          '发布模式动作：${_releaseModeActionEnabled ? '已启用' : '已禁用'}',
                        ),
                        const SizedBox(height: 8),
                        const Text('这是宿主页面内容。请使用右下角入口按钮或上方动作来打开/关闭调试控制台。'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
