import 'package:flutter/foundation.dart';

import 'debug_log_entry.dart';
import 'debug_log_level.dart';

@immutable
class DebugConsoleStats {
  const DebugConsoleStats({
    required this.infoCount,
    required this.warningCount,
    required this.errorCount,
  }) : assert(infoCount >= 0),
       assert(warningCount >= 0),
       assert(errorCount >= 0);

  const DebugConsoleStats.empty()
    : infoCount = 0,
      warningCount = 0,
      errorCount = 0;

  factory DebugConsoleStats.fromLogs(Iterable<DebugLogEntry> logs) {
    var infoCount = 0;
    var warningCount = 0;
    var errorCount = 0;

    for (final log in logs) {
      switch (log.level) {
        case DebugLogLevel.info:
          infoCount++;
        case DebugLogLevel.warning:
          warningCount++;
        case DebugLogLevel.error:
          errorCount++;
      }
    }

    return DebugConsoleStats(
      infoCount: infoCount,
      warningCount: warningCount,
      errorCount: errorCount,
    );
  }

  final int infoCount;
  final int warningCount;
  final int errorCount;

  int get totalCount => infoCount + warningCount + errorCount;

  bool get hasLogs => totalCount > 0;

  DebugLogLevel? get highestLevel {
    if (errorCount > 0) {
      return DebugLogLevel.error;
    }
    if (warningCount > 0) {
      return DebugLogLevel.warning;
    }
    if (infoCount > 0) {
      return DebugLogLevel.info;
    }

    return null;
  }

  DebugConsoleStats merge(DebugConsoleStats other) {
    return DebugConsoleStats(
      infoCount: infoCount + other.infoCount,
      warningCount: warningCount + other.warningCount,
      errorCount: errorCount + other.errorCount,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is DebugConsoleStats &&
        other.infoCount == infoCount &&
        other.warningCount == warningCount &&
        other.errorCount == errorCount;
  }

  @override
  int get hashCode => Object.hash(infoCount, warningCount, errorCount);
}
