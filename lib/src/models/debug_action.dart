import 'package:flutter/foundation.dart';

typedef DebugActionCallback = Future<void> Function();
typedef DebugActionAvailability = bool Function();

@immutable
class DebugAction {
  const DebugAction({
    required this.id,
    required this.label,
    required this.onExecute,
    this.group,
    this.isEnabled,
  }) : assert(id != ''),
       assert(label != '');

  final String id;
  final String label;
  final String? group;
  final DebugActionCallback onExecute;
  final DebugActionAvailability? isEnabled;

  bool get enabled => isEnabled?.call() ?? true;

  DebugAction copyWith({
    String? id,
    String? label,
    Object? group = _sentinel,
    DebugActionCallback? onExecute,
    Object? isEnabled = _sentinel,
  }) {
    return DebugAction(
      id: id ?? this.id,
      label: label ?? this.label,
      group: identical(group, _sentinel) ? this.group : group as String?,
      onExecute: onExecute ?? this.onExecute,
      isEnabled: identical(isEnabled, _sentinel)
          ? this.isEnabled
          : isEnabled as DebugActionAvailability?,
    );
  }

  static const Object _sentinel = Object();
}
