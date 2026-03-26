import 'package:flutter/foundation.dart';

@immutable
class DebugActionExecutionResult {
  const DebugActionExecutionResult._({
    required this.actionId,
    required this.isSuccess,
    this.message,
    this.error,
    this.stackTrace,
  });

  factory DebugActionExecutionResult.success({
    required String actionId,
    String? message,
  }) {
    return DebugActionExecutionResult._(
      actionId: actionId,
      isSuccess: true,
      message: message,
    );
  }

  factory DebugActionExecutionResult.failure({
    required String actionId,
    String? message,
    Object? error,
    StackTrace? stackTrace,
  }) {
    return DebugActionExecutionResult._(
      actionId: actionId,
      isSuccess: false,
      message: message,
      error: error,
      stackTrace: stackTrace,
    );
  }

  final String actionId;
  final bool isSuccess;
  final String? message;
  final Object? error;
  final StackTrace? stackTrace;
}
