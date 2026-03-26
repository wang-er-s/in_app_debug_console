import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_debug_console/in_app_debug_console.dart';

void main() {
  test('public api exports core placeholder types', () {
    expect(DebugLogLevel.values, hasLength(3));

    final entry = DebugLogEntry(
      message: 'hello',
      level: DebugLogLevel.info,
      timestamp: DateTime(2024),
    );

    expect(entry.message, 'hello');
    expect(const DebugConsoleStats.empty().errorCount, 0);
    expect(const DebugConsoleTheme().foregroundColor, isNotNull);
    expect(DebugConsoleController(), isNotNull);
  });

  test('stats count log levels and expose highest priority level', () {
    final stats = DebugConsoleStats.fromLogs([
      DebugLogEntry(
        message: 'info',
        level: DebugLogLevel.info,
        timestamp: DateTime(2024, 1, 1),
      ),
      DebugLogEntry(
        message: 'warning',
        level: DebugLogLevel.warning,
        timestamp: DateTime(2024, 1, 1, 0, 1),
      ),
      DebugLogEntry(
        message: 'error',
        level: DebugLogLevel.error,
        timestamp: DateTime(2024, 1, 1, 0, 2),
      ),
      DebugLogEntry(
        message: 'error-2',
        level: DebugLogLevel.error,
        timestamp: DateTime(2024, 1, 1, 0, 3),
      ),
    ]);

    expect(stats.infoCount, 1);
    expect(stats.warningCount, 1);
    expect(stats.errorCount, 2);
    expect(stats.totalCount, 4);
    expect(stats.highestLevel, DebugLogLevel.error);
  });

  test('empty stats expose no highest level', () {
    const stats = DebugConsoleStats.empty();

    expect(stats.hasLogs, isFalse);
    expect(stats.highestLevel, isNull);
  });

  test('resolveLogLevelColor prioritizes error then warning then info', () {
    const theme = DebugConsoleTheme(
      foregroundColor: Colors.white,
      infoColor: Colors.blue,
      warningColor: Colors.orange,
      errorColor: Colors.red,
    );

    final warningColor = resolveLogLevelColor(
      stats: const DebugConsoleStats(
        infoCount: 2,
        warningCount: 1,
        errorCount: 0,
      ),
      theme: theme,
    );

    final errorColor = resolveLogLevelColor(
      stats: const DebugConsoleStats(
        infoCount: 5,
        warningCount: 1,
        errorCount: 3,
      ),
      theme: theme,
    );

    final emptyColor = resolveLogLevelColor(
      stats: const DebugConsoleStats.empty(),
      theme: theme,
      emptyColor: Colors.grey,
    );

    expect(warningColor, Colors.orange);
    expect(errorColor, Colors.red);
    expect(emptyColor, Colors.grey);
  });

  test('controller show hide and toggle update visibility state', () {
    final controller = DebugConsoleController(listenToGlobalLog: false);

    expect(controller.isVisible, isFalse);

    controller.show();
    expect(controller.isVisible, isTrue);

    controller.hide();
    expect(controller.isVisible, isFalse);

    controller.toggle();
    expect(controller.isVisible, isTrue);
  });

  test('controller log add clear and filter keep stats in sync', () {
    final controller = DebugConsoleController(listenToGlobalLog: false);

    controller.log('info log');
    controller.addLog(
      DebugLogEntry(
        message: 'warning log',
        level: DebugLogLevel.warning,
        timestamp: DateTime(2024, 1, 1),
      ),
    );
    controller.addLog(
      DebugLogEntry(
        message: 'error log',
        level: DebugLogLevel.error,
        timestamp: DateTime(2024, 1, 1, 0, 1),
      ),
    );

    expect(controller.logs, hasLength(3));
    expect(controller.stats.infoCount, 1);
    expect(controller.stats.warningCount, 1);
    expect(controller.stats.errorCount, 1);

    controller.setFilters({DebugLogLevel.error});
    expect(controller.filteredLogs, hasLength(1));
    expect(controller.filteredLogs.single.message, 'error log');

    controller.clearLogs();
    expect(controller.logs, isEmpty);
    expect(controller.filteredLogs, isEmpty);
    expect(controller.stats, const DebugConsoleStats.empty());
  });

  test('controller can reset attention state when opening console', () {
    final controller = DebugConsoleController(
      listenToGlobalLog: false,
      initialLogs: [
        DebugLogEntry(
          message: 'warning',
          level: DebugLogLevel.warning,
          timestamp: DateTime(2024, 1, 1),
        ),
      ],
    );

    controller.show(resetAttention: true);

    expect(controller.isVisible, isTrue);
    expect(controller.stats, const DebugConsoleStats.empty());
    expect(controller.logs, isEmpty);
  });

  test('debug action exposes enabled state and supports copyWith', () {
    final action = DebugAction(
      id: 'seed-log',
      label: 'Seed Log',
      group: 'Tools',
      onExecute: () async {},
      isEnabled: () => false,
    );

    final copied = action.copyWith(label: 'Seed Warning Log');

    expect(action.enabled, isFalse);
    expect(copied.label, 'Seed Warning Log');
    expect(copied.group, 'Tools');
  });

  test('debug action group stores immutable grouped actions', () {
    final action = DebugAction(
      id: 'a1',
      label: 'Action 1',
      onExecute: () async {},
    );
    final group = DebugActionGroup.fromActions(
      name: 'Group A',
      actions: [action],
    );

    expect(group.name, 'Group A');
    expect(group.actions, hasLength(1));
    expect(() => group.actions.add(action), throwsUnsupportedError);
  });

  test('debug action execution result captures success and failure', () {
    final success = DebugActionExecutionResult.success(
      actionId: 'refresh-cache',
      message: 'ok',
    );
    final failure = DebugActionExecutionResult.failure(
      actionId: 'clear-cache',
      message: 'failed',
      error: StateError('bad state'),
    );

    expect(success.isSuccess, isTrue);
    expect(success.message, 'ok');
    expect(failure.isSuccess, isFalse);
    expect(failure.error, isA<StateError>());
  });

  test('controller groups actions and supports register unregister update', () {
    final controller = DebugConsoleController(listenToGlobalLog: false);
    final actionA = DebugAction(
      id: 'a',
      label: 'Action A',
      group: 'Group 1',
      onExecute: () async {},
    );
    final actionB = DebugAction(
      id: 'b',
      label: 'Action B',
      group: 'Group 2',
      onExecute: () async {},
    );

    controller.registerActions([actionA, actionB]);

    expect(controller.actionGroups, hasLength(2));
    expect(controller.actionGroups.first.name, 'Group 1');

    controller.registerAction(actionA.copyWith(label: 'Action A Updated'));
    expect(
      controller.actionGroups.first.actions.first.label,
      'Action A Updated',
    );

    controller.unregisterAction('b');
    expect(controller.actionGroups, hasLength(1));
  });

  test(
    'controller executeAction handles success disabled missing and errors',
    () async {
      final controller = DebugConsoleController(listenToGlobalLog: false);

      controller.registerActions([
        DebugAction(
          id: 'success',
          label: 'Success',
          onExecute: () async {
            controller.log('executed');
          },
        ),
        DebugAction(
          id: 'disabled',
          label: 'Disabled',
          onExecute: () async {},
          isEnabled: () => false,
        ),
        DebugAction(
          id: 'throws',
          label: 'Throws',
          onExecute: () async {
            throw StateError('boom');
          },
        ),
      ]);

      final success = await controller.executeAction('success');
      final disabled = await controller.executeAction('disabled');
      final missing = await controller.executeAction('missing');
      final failure = await controller.executeAction('throws');

      expect(success.isSuccess, isTrue);
      expect(controller.logs.single.message, 'executed');
      expect(disabled.isSuccess, isFalse);
      expect(disabled.message, contains('已禁用'));
      expect(missing.isSuccess, isFalse);
      expect(missing.message, contains('未找到动作'));
      expect(failure.isSuccess, isFalse);
      expect(failure.error, isA<StateError>());
    },
  );

  testWidgets('toggle button toggles visibility and shows stats', (
    tester,
  ) async {
    final controller = DebugConsoleController(
      listenToGlobalLog: false,
      initialLogs: [
        DebugLogEntry(
          message: 'warning',
          level: DebugLogLevel.warning,
          timestamp: DateTime(2024, 1, 1),
        ),
        DebugLogEntry(
          message: 'error',
          level: DebugLogLevel.error,
          timestamp: DateTime(2024, 1, 1, 0, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DebugConsoleToggleButton(controller: controller)),
      ),
    );

    expect(find.text('打开控制台'), findsOneWidget);
    expect(find.text('I 0  W 1  E 1'), findsOneWidget);

    await tester.tap(find.byType(InkWell));
    await tester.pump();

    expect(controller.isVisible, isTrue);
    expect(controller.stats, const DebugConsoleStats.empty());
  });

  testWidgets('log list shows empty text and renders long logs', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DebugLogList(logs: [], emptyText: '当前筛选条件下没有日志'),
        ),
      ),
    );

    expect(find.text('当前筛选条件下没有日志'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DebugLogList(
            logs: [
              DebugLogEntry(
                message: '这是一条非常长的日志内容，用于验证列表组件在长文本场景下也能正常展示。',
                level: DebugLogLevel.warning,
                timestamp: DateTime(2024, 1, 1),
                tag: 'long-log',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.textContaining('非常长的日志内容'), findsOneWidget);
    expect(find.textContaining('Warning · long-log'), findsOneWidget);
  });

  testWidgets('filter bar switches filters and clears logs', (tester) async {
    Set<DebugLogLevel>? selectedFilters;
    var clearTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DebugFilterBar(
            activeFilters: DebugLogLevel.values.toSet(),
            onChanged: (filters) => selectedFilters = filters,
            onClearLogs: () => clearTapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Error'));
    await tester.pump();
    expect(selectedFilters, {DebugLogLevel.error});

    await tester.tap(find.text('清空日志'));
    await tester.pump();
    expect(clearTapped, isTrue);
  });

  testWidgets('action panel shows groups, disabled state and long labels', (
    tester,
  ) async {
    final groups = [
      DebugActionGroup.fromActions(
        name: '调试快捷操作',
        actions: [
          DebugAction(
            id: 'enabled-action',
            label: '普通动作',
            onExecute: () async {},
          ),
        ],
      ),
      DebugActionGroup.fromActions(
        name: '状态预览',
        actions: [
          DebugAction(
            id: 'disabled-action',
            label: '这是一个超长动作标签，用于验证动作面板在长标签场景下的可读性和滚动行为',
            onExecute: () async {},
            isEnabled: () => false,
          ),
        ],
      ),
    ];
    String? tappedActionId;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: DebugActionPanel(
              groups: groups,
              onActionPressed: (id) => tappedActionId = id,
            ),
          ),
        ),
      ),
    );

    expect(find.text('调试快捷操作'), findsOneWidget);
    expect(find.text('状态预览'), findsOneWidget);
    expect(find.textContaining('超长动作标签'), findsOneWidget);

    await tester.tap(find.text('普通动作'));
    await tester.pump();
    expect(tappedActionId, 'enabled-action');

    final disabledButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '这是一个超长动作标签，用于验证动作面板在长标签场景下的可读性和滚动行为'),
    );
    expect(disabledButton.onPressed, isNull);
  });

  testWidgets('overlay visibility close interaction and empty state work', (
    tester,
  ) async {
    final controller = DebugConsoleController(listenToGlobalLog: false);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DebugConsoleOverlay(controller: controller)),
      ),
    );

    expect(find.text('Debug Console'), findsOneWidget);
    expect(find.text('当前筛选条件下没有日志'), findsOneWidget);
    expect(find.text('当前没有已注册的动作'), findsOneWidget);

    controller.show();
    await tester.pump();
    expect(controller.isVisible, isTrue);

    await tester.tap(find.byTooltip('关闭控制台'));
    await tester.pump();
    expect(controller.isVisible, isFalse);
  });

  testWidgets('in app debug console respects enabled state and overlays ui', (
    tester,
  ) async {
    final controller = DebugConsoleController(
      listenToGlobalLog: false,
      initialLogs: [
        DebugLogEntry(
          message: 'info',
          level: DebugLogLevel.info,
          timestamp: DateTime(2024, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: InAppDebugConsole(
          controller: controller,
          enabled: false,
          child: const Scaffold(body: Text('Host Child')),
        ),
      ),
    );

    expect(find.text('Host Child'), findsOneWidget);
    expect(find.text('打开控制台'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: InAppDebugConsole(
          controller: controller,
          child: const Scaffold(body: Text('Host Child')),
        ),
      ),
    );

    expect(find.text('打开控制台'), findsOneWidget);

    await tester.tap(
      find.byKey(DebugConsoleToggleButton.draggableAreaKey),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Debug Console'), findsOneWidget);
    expect(controller.stats.totalCount, 1);
  });

  testWidgets(
    'in app debug console button defaults to right center and drags within bounds',
    (tester) async {
      final controller = DebugConsoleController(listenToGlobalLog: false);

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 400,
            height: 800,
            child: InAppDebugConsole(
              controller: controller,
              child: const Scaffold(body: Text('Host Child')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final buttonFinder = find.byKey(
        DebugConsoleToggleButton.draggableAreaKey,
      );
      final initialTopLeft = tester.getTopLeft(buttonFinder);
      final initialBottomRight = tester.getBottomRight(buttonFinder);

      expect(initialBottomRight.dx, closeTo(784, 2));
      expect(initialTopLeft.dy, greaterThan(250));
      expect(initialTopLeft.dy, lessThan(450));

      await tester.drag(
        buttonFinder,
        const Offset(-500, -500),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      final draggedTopLeft = tester.getTopLeft(buttonFinder);
      expect(draggedTopLeft.dx, greaterThanOrEqualTo(16));
      expect(draggedTopLeft.dy, greaterThanOrEqualTo(16));

      await tester.drag(
        buttonFinder,
        const Offset(1000, 1000),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      final boundedBottomRight = tester.getBottomRight(buttonFinder);
      expect(boundedBottomRight.dx, lessThanOrEqualTo(784));
      expect(boundedBottomRight.dy, lessThanOrEqualTo(584));
    },
  );

  test('global log feeds controller automatically', () async {
    final controller = DebugConsoleController();

    DebugConsoleLog.info('global info', tag: 'global');
    await Future<void>.delayed(Duration.zero);

    expect(controller.logs, hasLength(1));
    expect(controller.logs.single.message, 'global info');
    expect(controller.logs.single.level, DebugLogLevel.info);
    expect(controller.logs.single.tag, 'global');
    expect(controller.logs.single.timestamp, isA<DateTime>());

    controller.dispose();
  });

  test('global log filters both print and in-app console by level', () async {
    final printed = <String>[];
    final controller = DebugConsoleController();
    const expectedTimestamp = '10:20:30';

    await runZoned(
      () async {
        DebugConsoleLog.setMinimumPrintLevel(DebugLogLevel.warning);
        DebugConsoleLog.info('skip info');
        DebugConsoleLog.add(
          DebugLogEntry(
            message: 'show warning',
            level: DebugLogLevel.warning,
            timestamp: DateTime(2024, 1, 1, 10, 20, 30),
            tag: 'zone',
          ),
        );
        await Future<void>.delayed(Duration.zero);
      },
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, message) {
          printed.add(message);
        },
      ),
    );

    expect(printed, hasLength(1));
    expect(
      printed.single,
      '\x1B[33m[$expectedTimestamp] ! [zone] show warning\x1B[0m',
    );
    expect(controller.logs, hasLength(1));
    expect(controller.logs.single.message, 'show warning');

    DebugConsoleLog.setMinimumPrintLevel(DebugLogLevel.info);
    controller.dispose();
  });

  testWidgets('log list applies level colors', (tester) async {
    const theme = DebugConsoleTheme(
      infoColor: Colors.blue,
      warningColor: Colors.orange,
      errorColor: Colors.red,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DebugLogList(
            theme: theme,
            logs: [
              DebugLogEntry(
                message: 'error text',
                level: DebugLogLevel.error,
                timestamp: DateTime(2024, 1, 1),
                tag: 'ui',
              ),
            ],
          ),
        ),
      ),
    );

    final titleText = tester.widget<Text>(find.text('error text'));
    final subtitleText = tester.widget<Text>(find.textContaining('Error · ui'));
    final icon = tester.widget<Icon>(find.byIcon(Icons.circle));

    expect(titleText.style?.color, Colors.red);
    expect(subtitleText.style?.color, Colors.red.withValues(alpha: 0.8));
    expect(icon.color, Colors.red);
  });
}
