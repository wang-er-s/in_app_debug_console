import 'dart:async';

import '../models/debug_log_entry.dart';
import '../models/debug_log_level.dart';

class DebugConsoleLog {
  DebugConsoleLog._();

  static const String _ansiReset = '\x1B[0m';
  static const String _ansiBlue = '\x1B[34m';
  static const String _ansiYellow = '\x1B[33m';
  static const String _ansiRed = '\x1B[31m';

  static final StreamController<DebugLogEntry> _controller =
      StreamController<DebugLogEntry>.broadcast();
  static DebugLogLevel _minimumPrintLevel = DebugLogLevel.info;

  static Stream<DebugLogEntry> get stream => _controller.stream;
  static DebugLogLevel get minimumPrintLevel => _minimumPrintLevel;

  static void setMinimumPrintLevel(DebugLogLevel level) {
    _minimumPrintLevel = level;
  }

  static void info(String message, {String? tag}) {
    _add(message, level: DebugLogLevel.info, tag: tag);
  }

  static void warning(String message, {String? tag}) {
    _add(message, level: DebugLogLevel.warning, tag: tag);
  }

  static void error(String message, {String? tag}) {
    _add(message, level: DebugLogLevel.error, tag: tag);
  }

  static void add(DebugLogEntry entry) {
    if (entry.level.priority < _minimumPrintLevel.priority) {
      return;
    }

    _printEntry(entry);
    _controller.add(entry);
  }

  static void _add(
    String message, {
    required DebugLogLevel level,
    String? tag,
  }) {
    add(
      DebugLogEntry(
        message: message,
        level: level,
        timestamp: DateTime.now(),
        tag: tag,
      ),
    );
  }

  static void _printEntry(DebugLogEntry entry) {
    final tagText = entry.tag == null ? '' : '[${entry.tag}] ';
    final timestamp = _formatTimestamp(entry.timestamp);
    final color = _resolveAnsiColor(entry.level);
    final symbol = _resolveSymbol(entry.level);
    // ignore: avoid_print
    print('$color[$timestamp] $symbol $tagText${entry.message}$_ansiReset');
  }

  static String _formatTimestamp(DateTime timestamp) {
    final local = timestamp.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final second = local.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  static String _resolveAnsiColor(DebugLogLevel level) {
    switch (level) {
      case DebugLogLevel.info:
        return _ansiBlue;
      case DebugLogLevel.warning:
        return _ansiYellow;
      case DebugLogLevel.error:
        return _ansiRed;
    }
  }

  static String _resolveSymbol(DebugLogLevel level) {
    switch (level) {
      case DebugLogLevel.info:
        return 'i';
      case DebugLogLevel.warning:
        return '!';
      case DebugLogLevel.error:
        return 'x';
    }
  }
}
