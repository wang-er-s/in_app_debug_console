import 'package:flutter/material.dart';

import '../controller/debug_console_controller.dart';
import '../models/debug_console_theme.dart';
import 'debug_console_overlay.dart';
import 'debug_console_toggle_button.dart';

class InAppDebugConsole extends StatefulWidget {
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
  State<InAppDebugConsole> createState() => _InAppDebugConsoleState();
}

class _InAppDebugConsoleState extends State<InAppDebugConsole> {
  static const double _screenPadding = 16;
  Offset? _buttonOffset;
  Size _buttonSize = Size.zero;
  final GlobalKey _buttonKey = GlobalKey();

  Offset _resolvedOffset(Size availableSize) =>
      _buttonOffset ?? _defaultOffset(availableSize, _buttonSize);

  void _updateButtonOffset(
    DragUpdateDetails details,
    BoxConstraints constraints,
    Size buttonSize,
  ) {
    final currentOffset =
        _buttonOffset ?? _defaultOffset(constraints.biggest, buttonSize);
    final nextOffset = currentOffset + details.delta;

    setState(() {
      _buttonOffset = _clampOffset(nextOffset, constraints.biggest, buttonSize);
    });
  }

  Offset _defaultOffset(Size availableSize, Size buttonSize) {
    final maxX = _maxX(availableSize.width, buttonSize.width);
    final maxY = _maxY(availableSize.height, buttonSize.height);
    return Offset(
      maxX,
      ((availableSize.height - buttonSize.height) / 2).clamp(
        _screenPadding,
        maxY,
      ),
    );
  }

  Offset _clampOffset(Offset offset, Size availableSize, Size buttonSize) {
    return Offset(
      offset.dx.clamp(
        _screenPadding,
        _maxX(availableSize.width, buttonSize.width),
      ),
      offset.dy.clamp(
        _screenPadding,
        _maxY(availableSize.height, buttonSize.height),
      ),
    );
  }

  double _maxX(double availableWidth, double buttonWidth) =>
      (availableWidth - buttonWidth - _screenPadding).clamp(
        _screenPadding,
        double.infinity,
      );

  double _maxY(double availableHeight, double buttonHeight) =>
      (availableHeight - buttonHeight - _screenPadding).clamp(
        _screenPadding,
        double.infinity,
      );

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    final resolvedTheme = widget.theme ?? const DebugConsoleTheme();

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !widget.controller.isVisible,
                child: AnimatedOpacity(
                  opacity: widget.controller.isVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: DebugConsoleOverlay(
                    controller: widget.controller,
                    theme: resolvedTheme,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: MeasureSize(
                targetKey: _buttonKey,
                onChange: (buttonSize) {
                  _buttonSize = buttonSize;
                  final clamped = _clampOffset(
                    _buttonOffset ??
                        _defaultOffset(constraints.biggest, buttonSize),
                    constraints.biggest,
                    buttonSize,
                  );
                  if (_buttonOffset != clamped) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() {
                          _buttonOffset = clamped;
                        });
                      }
                    });
                  }
                },
                child: Stack(
                  children: [
                    Positioned(
                      left: _resolvedOffset(constraints.biggest).dx,
                      top: _resolvedOffset(constraints.biggest).dy,
                      child: GestureDetector(
                        onPanUpdate: (details) => _updateButtonOffset(
                          details,
                          constraints,
                          _buttonSize,
                        ),
                        child: DebugConsoleToggleButton(
                          key: _buttonKey,
                          controller: widget.controller,
                          theme: resolvedTheme,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class MeasureSize extends StatefulWidget {
  const MeasureSize({
    super.key,
    required this.onChange,
    required this.child,
    required this.targetKey,
  });

  final ValueChanged<Size> onChange;
  final Widget child;
  final GlobalKey targetKey;

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  Size? _oldSize;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final renderBox =
          widget.targetKey.currentContext?.findRenderObject() as RenderBox?;
      final size = renderBox?.size;
      if (size != null && size != _oldSize) {
        _oldSize = size;
        widget.onChange(size);
      }
    });

    return widget.child;
  }
}
