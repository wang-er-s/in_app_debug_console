import 'package:flutter/foundation.dart';

import 'debug_action.dart';

@immutable
class DebugActionGroup {
  const DebugActionGroup({required this.name, required this.actions})
    : assert(name != '');

  final String name;
  final List<DebugAction> actions;

  factory DebugActionGroup.fromActions({
    required String name,
    required Iterable<DebugAction> actions,
  }) {
    return DebugActionGroup(
      name: name,
      actions: List<DebugAction>.unmodifiable(actions),
    );
  }
}
