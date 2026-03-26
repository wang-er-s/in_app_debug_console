import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('example app presents publish-ready demo flow', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('任务 11：example 发布前演示示例'), findsOneWidget);
    expect(find.text('恢复完整演示数据'), findsOneWidget);
    expect(find.text('注册禁用态动作'), findsOneWidget);

    await tester.tap(find.text('打开控制台'));
    await tester.pumpAndSettle();
    expect(find.text('Debug Console'), findsOneWidget);

    await tester.tap(find.text('动态注册 Error 动作'));
    await tester.pumpAndSettle();
    expect(find.text('动态动作'), findsOneWidget);

    await tester.tap(find.text('注册禁用态动作'));
    await tester.pumpAndSettle();
    expect(find.text('禁用态动作示例'), findsOneWidget);

    await tester.tap(find.text('恢复完整演示数据'));
    await tester.pumpAndSettle();
    expect(find.textContaining('已恢复日志、动作和分组演示数据'), findsOneWidget);
  });
}
