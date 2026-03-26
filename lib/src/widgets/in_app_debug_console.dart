import 'package:flutter/material.dart';

import '../controller/debug_console_controller.dart';
import '../models/debug_console_theme.dart';
import 'debug_console_overlay.dart';
import 'debug_console_toggle_button.dart';

class InAppDebugConsole extends StatelessWidget {
  const InAppDebugConsole({
    super.key,
    required this.child,
    required this.controller,
    this.theme,
    this.enabled = true,
    this.alignment,
  });

  final Widget child;
  final DebugConsoleController controller;
  final DebugConsoleTheme? theme;
  final bool enabled;
  final Alignment? alignment;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child;
    }

    final resolvedTheme = theme ?? const DebugConsoleTheme();

    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !controller.isVisible,
            child: AnimatedOpacity(
              opacity: controller.isVisible ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: DebugConsoleOverlay(
                controller: controller,
                theme: resolvedTheme,
              ),
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: Align(
            alignment: alignment ?? Alignment.bottomRight,
            child: DebugConsoleToggleButton(
              controller: controller,
              theme: resolvedTheme,
            ),
          ),
        ),
      ],
    );
  }
}
