import 'package:flutter/material.dart';

class DebugConsoleTheme {
  const DebugConsoleTheme({
    this.backgroundColor = const Color(0xFF111827),
    this.foregroundColor = Colors.white,
    this.infoColor = const Color(0xFF60A5FA),
    this.warningColor = const Color(0xFFFBBF24),
    this.errorColor = const Color(0xFFF87171),
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final Color infoColor;
  final Color warningColor;
  final Color errorColor;
}
