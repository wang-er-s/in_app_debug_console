enum DebugLogLevel {
  info(priority: 0, label: 'Info'),
  warning(priority: 1, label: 'Warning'),
  error(priority: 2, label: 'Error');

  const DebugLogLevel({required this.priority, required this.label});

  final int priority;
  final String label;
}
