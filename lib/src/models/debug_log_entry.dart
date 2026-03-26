import 'package:flutter/foundation.dart';

import 'debug_log_level.dart';

@immutable
class DebugLogEntry {
  const DebugLogEntry({
    required this.message,
    required this.level,
    required this.timestamp,
    this.tag,
  }) : assert(tag == null || tag != '');

  final String message;
  final DebugLogLevel level;
  final DateTime timestamp;
  final String? tag;

  DebugLogEntry copyWith({
    String? message,
    DebugLogLevel? level,
    DateTime? timestamp,
    String? tag,
    bool clearTag = false,
  }) {
    return DebugLogEntry(
      message: message ?? this.message,
      level: level ?? this.level,
      timestamp: timestamp ?? this.timestamp,
      tag: clearTag ? null : (tag ?? this.tag),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is DebugLogEntry &&
        other.message == message &&
        other.level == level &&
        other.timestamp == timestamp &&
        other.tag == tag;
  }

  @override
  int get hashCode => Object.hash(message, level, timestamp, tag);

  @override
  String toString() {
    return 'DebugLogEntry(message: $message, level: $level, timestamp: $timestamp, tag: $tag)';
  }
}
