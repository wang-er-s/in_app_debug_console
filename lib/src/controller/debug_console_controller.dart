import 'dart:collection';
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/debug_action.dart';
import '../models/debug_action_execution_result.dart';
import '../models/debug_action_group.dart';
import '../models/debug_console_stats.dart';
import '../models/debug_log_entry.dart';
import '../models/debug_log_level.dart';
import '../utils/debug_console_log.dart';

class DebugConsoleController extends ChangeNotifier {
  DebugConsoleController({
    Iterable<DebugLogEntry> initialLogs = const <DebugLogEntry>[],
    Set<DebugLogLevel>? initialFilters,
    Iterable<DebugAction> initialActions = const <DebugAction>[],
    bool listenToGlobalLog = true,
  }) : _logs = List<DebugLogEntry>.unmodifiable(initialLogs),
       _activeFilters = Set<DebugLogLevel>.unmodifiable(
         initialFilters ?? DebugLogLevel.values.toSet(),
       ),
       _actionsById = <String, DebugAction>{
         for (final action in initialActions) action.id: action,
       } {
    _stats = DebugConsoleStats.fromLogs(_logs);
    if (listenToGlobalLog) {
      _logSubscription = DebugConsoleLog.stream.listen(addLog);
    }
  }

  bool _isVisible = false;
  List<DebugLogEntry> _logs;
  Set<DebugLogLevel> _activeFilters;
  late DebugConsoleStats _stats;
  final Map<String, DebugAction> _actionsById;
  StreamSubscription<DebugLogEntry>? _logSubscription;

  bool get isVisible => _isVisible;

  List<DebugLogEntry> get logs => UnmodifiableListView(_logs);

  Set<DebugLogLevel> get activeFilters => UnmodifiableSetView(_activeFilters);

  List<DebugLogEntry> get filteredLogs {
    if (_activeFilters.isEmpty) {
      return const <DebugLogEntry>[];
    }

    return _logs
        .where((log) => _activeFilters.contains(log.level))
        .toList(growable: false);
  }

  DebugConsoleStats get stats => _stats;

  List<DebugActionGroup> get actionGroups {
    if (_actionsById.isEmpty) {
      return const <DebugActionGroup>[];
    }

    final grouped = SplayTreeMap<String, List<DebugAction>>();
    final sortedActions = _actionsById.values.toList()
      ..sort((left, right) {
        final groupCompare = (left.group ?? '未分组').compareTo(
          right.group ?? '未分组',
        );
        if (groupCompare != 0) {
          return groupCompare;
        }
        return left.label.compareTo(right.label);
      });

    for (final action in sortedActions) {
      final groupName = action.group ?? '未分组';
      grouped.putIfAbsent(groupName, () => <DebugAction>[]).add(action);
    }

    return grouped.entries
        .map(
          (entry) => DebugActionGroup.fromActions(
            name: entry.key,
            actions: entry.value,
          ),
        )
        .toList(growable: false);
  }

  void show({bool resetAttention = false}) {
    if (resetAttention) {
      resetAttentionState();
    }
    if (_isVisible) {
      return;
    }
    _isVisible = true;
    notifyListeners();
  }

  void hide() {
    if (!_isVisible) {
      return;
    }
    _isVisible = false;
    notifyListeners();
  }

  void toggle({bool resetAttentionOnShow = false}) {
    if (_isVisible) {
      hide();
      return;
    }
    show(resetAttention: resetAttentionOnShow);
  }

  void addLog(DebugLogEntry entry) {
    _logs = List<DebugLogEntry>.unmodifiable([..._logs, entry]);
    _stats = DebugConsoleStats.fromLogs(_logs);
    notifyListeners();
  }

  void log(
    String message, {
    DebugLogLevel level = DebugLogLevel.info,
    DateTime? timestamp,
    String? tag,
  }) {
    addLog(
      DebugLogEntry(
        message: message,
        level: level,
        timestamp: timestamp ?? DateTime.now(),
        tag: tag,
      ),
    );
  }

  void clearLogs() {
    if (_logs.isEmpty) {
      return;
    }
    _logs = const <DebugLogEntry>[];
    _stats = const DebugConsoleStats.empty();
    notifyListeners();
  }

  void resetAttentionState() {
    _logs = const <DebugLogEntry>[];
    _stats = const DebugConsoleStats.empty();
    notifyListeners();
  }

  void setFilters(Set<DebugLogLevel> levels) {
    final nextFilters = Set<DebugLogLevel>.unmodifiable(levels);
    if (setEquals(_activeFilters, nextFilters)) {
      return;
    }
    _activeFilters = nextFilters;
    notifyListeners();
  }

  void registerAction(DebugAction action) {
    _actionsById[action.id] = action;
    notifyListeners();
  }

  void registerActions(List<DebugAction> actions) {
    var hasChanges = false;
    for (final action in actions) {
      final previous = _actionsById[action.id];
      if (previous != action) {
        _actionsById[action.id] = action;
        hasChanges = true;
      }
    }
    if (hasChanges) {
      notifyListeners();
    }
  }

  void unregisterAction(String id) {
    final removed = _actionsById.remove(id);
    if (removed != null) {
      notifyListeners();
    }
  }

  Future<DebugActionExecutionResult> executeAction(String id) async {
    final action = _actionsById[id];
    if (action == null) {
      return DebugActionExecutionResult.failure(
        actionId: id,
        message: '未找到动作：$id',
      );
    }

    if (!action.enabled) {
      return DebugActionExecutionResult.failure(
        actionId: id,
        message: '动作已禁用：${action.label}',
      );
    }

    try {
      await action.onExecute();
      return DebugActionExecutionResult.success(
        actionId: id,
        message: '执行成功：${action.label}',
      );
    } catch (error, stackTrace) {
      return DebugActionExecutionResult.failure(
        actionId: id,
        message: '执行失败：${action.label}',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void dispose() {
    _logSubscription?.cancel();
    super.dispose();
  }
}
