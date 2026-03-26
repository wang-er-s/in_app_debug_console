# 实现计划

- [x] 1. 建立 package 骨架并先接通 `example/` 调试入口
  - 在 `lib/in_app_debug_console.dart` 中整理公共导出入口
  - 创建 `src/models/`、`src/controller/`、`src/widgets/`、`src/utils/` 目录及对应占位实现
  - 在 `example/lib/main.dart` 中搭建最小接入壳子，先把 package 以占位形式挂到示例应用中
  - 为 `DebugLogLevel`、`DebugLogEntry`、`DebugConsoleStats`、`DebugConsoleTheme` 建立基础类型与构造约束
  - 为公共导出和示例接入链路创建基础测试，确保后续每一步都能在 `example/` 中手动验证
  - _需求：1.5、2.2、6.1、6.2、6.5_

- [x] 2. 实现日志模型与统计计算逻辑，并接入 `example/` 的可视化反馈
  - 在 `src/models/` 中补齐日志等级、日志实体和统计对象的不可变实现
  - 在 `src/utils/log_level_color_resolver.dart` 中实现入口按钮颜色推导逻辑
  - 在 `example/` 中加入最小日志写入按钮或示例数据，使统计和颜色策略可手动观察
  - 为日志等级统计、空日志状态、error 优先颜色策略编写单元测试
  - _需求：1.6、1.7、2.2、2.4、6.1_

- [x] 3. 实现 `DebugConsoleController` 的日志与过滤能力
  - 在 `src/controller/debug_console_controller.dart` 中实现控制台显示/隐藏状态管理
  - 实现日志追加、清空、筛选、过滤结果读取与统计同步更新
  - 把控制器接入 `example/`，让示例应用可手动触发显示/隐藏、写日志、筛选和清空
  - 为 `show/hide/toggle`、`log/addLog`、`clearLogs`、`setFilters` 编写单元测试
  - _需求：1.1、1.2、1.3、2.1、2.3、3.1、3.2、3.3、3.4、6.1_

- [x] 4. 实现调试动作模型与执行结果类型
  - 在 `src/models/` 中创建 `DebugAction`、`DebugActionGroup`、`DebugActionExecutionResult`
  - 为动作 id、标签、分组、禁用态回调和执行结果建立明确接口
  - 在 `example/` 中加入静态示例动作数据，验证模型已能驱动按钮定义
  - 为动作分组整理、禁用态判定和执行结果对象编写单元测试
  - _需求：4.1、4.4、4.5、5.1、6.1_

- [x] 5. 扩展 `DebugConsoleController` 的动作注册与执行能力
  - 在控制器中实现 `registerAction`、`registerActions`、`unregisterAction`、`executeAction`
  - 实现动作按分组聚合、运行时更新和异常捕获
  - 把动作注册与执行能力接入 `example/`，确保示例应用中可以点按钮看到执行反馈
  - 为动作注册、删除、动态更新、异常执行和不存在动作 id 的处理编写单元测试
  - _需求：4.1、4.2、4.3、4.4、4.5、5.1、5.2、6.1_

- [x] 6. 实现控制台入口按钮组件
  - 在 `src/widgets/debug_console_toggle_button.dart` 中实现打开/关闭控制台入口按钮
  - 让按钮根据统计结果展示 `info`、`warning`、`error` 数量，并根据颜色策略切换视觉状态
  - 在 `example/` 中暴露该入口按钮，确保可以直接手动观察计数和颜色变化
  - 为按钮点击切换、空状态展示、不同日志分布颜色变化编写 Widget 测试
  - _需求：1.1、1.6、1.7、2.2、6.1_

- [x] 7. 实现日志列表与筛选栏组件
  - 在 `src/widgets/debug_log_list.dart` 中实现可滚动日志列表与空状态展示
  - 在 `src/widgets/debug_filter_bar.dart` 中实现日志等级筛选与清空入口
  - 把日志列表和筛选栏接入 `example/`，确保能在示例应用中直接验证筛选体验
  - 为长日志渲染、空状态、筛选切换、清空日志编写 Widget 测试
  - _需求：2.1、2.2、2.3、2.4、3.1、3.2、3.3、3.4、6.1_

- [x] 8. 实现调试动作面板组件
  - 在 `src/widgets/debug_action_panel.dart` 中实现按分组展示的动态按钮面板
  - 支持按钮禁用态、滚动浏览和长标签可读展示
  - 把动作面板接入 `example/`，确保多分组、多按钮场景可手动验证
  - 为多分组展示、按钮禁用态、超出单屏时的滚动行为编写 Widget 测试
  - _需求：4.1、4.3、4.4、5.1、5.3、5.4、6.1_

- [x] 9. 实现控制台浮层组件
  - 在 `src/widgets/debug_console_overlay.dart` 中组合顶栏、统计/筛选栏、日志列表和动作面板
  - 实现关闭按钮、清空日志入口、基础响应式布局与 `SafeArea` 包裹
  - 将浮层整体挂入 `example/`，确保日志区和动作区联动可直接调试
  - 为浮层可见性、关闭交互和空动作/空日志场景编写 Widget 测试
  - _需求：1.2、2.3、3.2、4.3、6.1、6.4_

- [x] 10. 实现 `InAppDebugConsole` 对外接入组件
  - 在 `src/widgets/in_app_debug_console.dart` 中实现 `child + overlay` 的低侵入接入方式
  - 支持 `enabled` 开关、主题注入和入口按钮位置配置
  - 用 `example/` 作为主验证面，确认宿主页面无需复杂改造即可完成接入
  - 为禁用状态不渲染调试 UI、启用状态叠加入口按钮和浮层的行为编写 Widget 测试
  - _需求：1.3、1.4、1.5、6.1、6.3、6.4_

- [x] 11. 完善 `example/` 为发布前演示示例
  - 整理 `example/lib/main.dart`，补全日志写入、筛选、动态动作、分组、禁用态和结果反馈演示
  - 为示例补充基础 Widget 测试，验证 package 在宿主工程中的接入链路
  - _需求：1.5、4.1、4.5、5.1、5.2、6.1、6.2、6.3_

- [x] 12. 运行格式化、分析与测试并修复问题
  - 对本次新增和修改的 Dart 文件执行 `dart format`
  - 运行 `flutter analyze`
  - 运行相关单元测试与 Widget 测试，确保公共 API 与核心交互通过验证
  - _需求：1.1、1.6、2.1、3.1、4.2、5.1、6.5_
