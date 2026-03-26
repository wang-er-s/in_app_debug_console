import 'package:flutter/material.dart';

import '../models/debug_console_stats.dart';
import '../models/debug_console_theme.dart';
import '../models/debug_log_level.dart';

Color resolveLogLevelColor({
  required DebugConsoleStats stats,
  required DebugConsoleTheme theme,
  Color? emptyColor,
}) {
  final fallbackColor =
      emptyColor ?? theme.foregroundColor.withValues(alpha: 0.6);

  switch (stats.highestLevel) {
    case DebugLogLevel.error:
      return theme.errorColor;
    case DebugLogLevel.warning:
      return theme.warningColor;
    case DebugLogLevel.info:
      return theme.infoColor;
    case null:
      return fallbackColor;
  }
}
