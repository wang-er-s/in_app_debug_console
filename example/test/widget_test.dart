import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_debug_console/in_app_debug_console.dart';

void main() {
  testWidgets('example app presents publish-ready demo flow', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('任务 11：example 发布前演示示例'), findsOneWidget);
    expect(find.text('恢复完整演示数据'), findsOneWidget);
    expect(find.text('注册禁用态动作'), findsOneWidget);

    await tester.tap(
      find.byKey(DebugConsoleToggleButton.draggableAreaKey),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Debug Console'), findsOneWidget);
    expect(find.text('结果反馈'), findsOneWidget);

    await tester.tap(find.text('恢复完整演示数据'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('已恢复日志、动作和分组演示数据'), findsOneWidget);
  });

  testWidgets('example app demonstrates filters and conditional actions', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());

    await tester.tap(find.text('仅看 Error'));
    await tester.pumpAndSettle();
    expect(find.textContaining('已切换筛选：Error'), findsOneWidget);
    expect(find.textContaining('过滤：Error'), findsOneWidget);
    expect(find.text('启用发布模式动作'), findsOneWidget);
    expect(find.text('终端打印等级：'), findsOneWidget);
    expect(find.text('Info'), findsAtLeastNWidgets(1));
  });
}
