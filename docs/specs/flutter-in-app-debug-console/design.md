# 设计文档

## 概述

该功能将实现一个适用于 Flutter 的应用内调试控制台 package，并以可发布到 pub.dev 为目标组织 API 和目录结构。组件参考 UnityIngameDebugConsole 的核心价值，即在运行中的应用内查看日志与执行调试动作，但针对本项目需求改为基于动态生成的按钮触发调试动作，而不是 CLI 文本命令输入。

设计目标如下：

- 以 package 形式对外暴露低侵入、稳定的公共 API
- 支持在宿主应用中悬浮显示/隐藏控制台面板
- 支持日志采集、日志等级区分、筛选、清空与统计
- 支持动态注册调试动作并渲染为按钮列表
- 支持入口按钮根据日志等级变化颜色，并展示 info / warning / error 数量
- 保持基础主题定制能力，同时避免宿主项目必须接入复杂状态管理框架

参考信息：

- UnityIngameDebugConsole GitHub 仓库：<https://github.com/yasirkula/UnityIngameDebugConsole>
- 该项目强调“在运行时查看日志并执行调试动作”的产品方向，但本设计将输入式命令交互替换为更适合 Flutter 触控场景的动态按钮交互。

## 架构

考虑到该项目目标是发布到 pub.dev，建议后续直接使用 Flutter 的 package 模板创建正式项目，并以 package 结构承载实现。基于这个前提，设计上优先采用“轻量 package 内聚 + Widget 直接接入”的方式，不强制要求 Provider、Riverpod 或其他外部依赖。

整体分为四层：

1. **公共接入层**
   - 对外暴露 package 的核心 Widget、控制器、模型和配置项
   - 负责最小接入成本与稳定 API 边界
2. **状态与编排层**
   - 在 package 内通过控制器或 ChangeNotifier 管理控制台显示状态、日志列表、筛选条件、动作列表与统计数据
   - 不依赖宿主应用的 BuildContext 持久保存业务逻辑
3. **领域模型层**
   - 定义日志项、日志等级、调试动作、动作分组、控制台主题配置等核心模型
4. **展示层**
   - 包括控制台入口按钮、控制台面板、日志列表区域、筛选栏、动作按钮区域等 Widget

```mermaid
graph TD
    A[Host App] --> B[InAppDebugConsole]
    B --> C[DebugConsoleController]
    C --> D[Log Store]
    C --> E[Action Registry]
    C --> F[Filter State]
    B --> G[Console Toggle Button]
    B --> H[Console Overlay Panel]
    H --> I[Log List View]
    H --> J[Filter Bar]
    H --> K[Action Button Grid/List]
```

### 目录建议

```
lib/
  in_app_debug_console.dart
  src/
    controller/
      debug_console_controller.dart
    models/
      debug_log_entry.dart
      debug_log_level.dart
      debug_action.dart
      debug_action_group.dart
      debug_console_theme.dart
      debug_console_stats.dart
    widgets/
      in_app_debug_console.dart
      debug_console_overlay.dart
      debug_console_toggle_button.dart
      debug_log_list.dart
      debug_filter_bar.dart
      debug_action_panel.dart
    utils/
      log_level_color_resolver.dart
example/
  lib/
    main.dart
  test/
    widget_test.dart
```

该结构兼顾 package 对外导出与内部实现收敛，也与当前已创建的 Flutter package 模板方向一致，便于后续发布到 pub.dev，并通过 `example/` 提供接入演示。

## 组件和接口

### 1. InAppDebugConsole

职责：
- 作为宿主应用的包裹 Widget 或叠加入口
- 连接控制器与界面组件
- 在宿主 child 之上叠加控制台入口按钮和控制台面板

建议接口：

```dart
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
}
```

设计理由：
- 使用 `child + overlay` 的方式对宿主应用侵入最小
- `enabled` 便于在 release 或特定环境禁用
- 显式传入 `controller`，避免隐藏全局单例导致 package API 难以维护

### 2. DebugConsoleController

职责：
- 管理控制台开关状态
- 管理日志增删、清空、筛选与统计
- 管理调试动作注册、分组与可用状态
- 作为 Widget 可监听的数据源

建议接口：

```dart
class DebugConsoleController extends ChangeNotifier {
  bool get isVisible;
  List<DebugLogEntry> get logs;
  List<DebugLogEntry> get filteredLogs;
  List<DebugActionGroup> get actionGroups;
  DebugConsoleStats get stats;
  Set<DebugLogLevel> get activeFilters;

  void show();
  void hide();
  void toggle();

  void addLog(DebugLogEntry entry);
  void log(String message, {
    DebugLogLevel level = DebugLogLevel.info,
    DateTime? timestamp,
    String? tag,
  });
  void clearLogs();
  void setFilters(Set<DebugLogLevel> levels);

  void registerAction(DebugAction action);
  void registerActions(List<DebugAction> actions);
  void unregisterAction(String id);
  Future<DebugActionExecutionResult> executeAction(String id);
}
```

设计理由：
- 统一由控制器承载 package 内部状态，符合 package 场景下“宿主少配置即可用”的目标
- 通过 `ChangeNotifier` 即可满足 UI 刷新需求，避免引入额外依赖
- 统计值在控制器内集中计算，可同时驱动入口按钮文案、颜色与过滤结果

### 3. DebugLogEntry / DebugLogLevel / DebugConsoleStats

职责：
- `DebugLogEntry`：表达单条日志数据
- `DebugLogLevel`：定义 `info`、`warning`、`error` 等等级
- `DebugConsoleStats`：聚合数量统计与入口按钮展示所需数据

建议接口：

```dart
enum DebugLogLevel { info, warning, error }

class DebugLogEntry {
  const DebugLogEntry({
    required this.message,
    required this.level,
    required this.timestamp,
    this.tag,
  });

  final String message;
  final DebugLogLevel level;
  final DateTime timestamp;
  final String? tag;
}

class DebugConsoleStats {
  const DebugConsoleStats({
    required this.infoCount,
    required this.warningCount,
    required this.errorCount,
  });

  final int infoCount;
  final int warningCount;
  final int errorCount;
}
```

入口按钮颜色策略：
- 存在 `error` 时优先展示 error 色
- 否则若存在 `warning`，展示 warning 色
- 否则展示 info / 默认激活色
- 若无日志则展示默认中性色

这样可以满足“根据不同等级 log 显示不同颜色”的需求，同时避免颜色表达冲突。

### 4. DebugAction / DebugActionGroup

职责：
- 表达动态调试按钮及其分组
- 支持可用/禁用态与点击执行

建议接口：

```dart
typedef DebugActionCallback = Future<void> Function();
typedef DebugActionAvailability = bool Function();

class DebugAction {
  const DebugAction({
    required this.id,
    required this.label,
    required this.onExecute,
    this.group,
    this.isEnabled,
  });

  final String id;
  final String label;
  final String? group;
  final DebugActionCallback onExecute;
  final DebugActionAvailability? isEnabled;
}

class DebugActionGroup {
  const DebugActionGroup({
    required this.name,
    required this.actions,
  });

  final String name;
  final List<DebugAction> actions;
}
```

设计理由：
- 用 `id` 保证增删改查稳定
- 用 `group` 支持按钮分类展示
- `isEnabled` 允许在运行时根据状态动态决定可用性

### 5. DebugConsoleOverlay

职责：
- 承载日志区、筛选区、动作区
- 处理控制台可见时的布局与滚动

建议分区：
- 顶栏：标题、关闭按钮、清空按钮
- 统计/筛选栏：展示等级统计、切换筛选条件
- 日志列表：滚动显示日志项
- 动作面板：按分组展示动态按钮

布局策略：
- 使用 `SafeArea + Align + FractionallySizedBox` 构建浮层
- 日志区与动作区可采用上下布局；在宽屏环境可切为左右布局
- 动作过多时使用可滚动 `Wrap` 或 `GridView` 展示

## 数据模型

核心数据流如下：

1. 宿主应用通过 `DebugConsoleController.log(...)` 或 `addLog(...)` 写入日志
2. 控制器更新内部日志集合并重新计算统计信息
3. 入口按钮根据统计结果推导颜色与数量徽标
4. 控制台面板读取过滤条件后生成 `filteredLogs`
5. 宿主应用通过 `registerAction(...)` 注入动作
6. 控制器将动作整理为分组结构并驱动动作按钮面板渲染
7. 用户点击动作按钮后，控制器执行回调并记录执行结果反馈

可采用内存态模型，不在首版设计中引入持久化，以降低 package 复杂度。若后续需要日志持久化，可通过扩展接口演进。

## 错误处理

### 日志相关

- 当日志写入内容为空字符串时，系统应允许写入，但在 UI 中按空消息安全展示，避免抛错
- 当短时间内写入大量日志时，系统应保证列表展示不会因单条日志异常导致整体崩溃
- 可在后续实现中加入最大日志条数限制，超出后按先进先出裁剪，防止内存无限增长

### 调试动作相关

- 当动作回调抛出异常时，控制器应捕获异常并返回失败结果，而不是让异常直接击穿 UI
- 当动作处于不可用状态时，UI 应显示禁用态，控制器也应拒绝执行该动作
- 当用户触发不存在的动作 id 时，控制器应返回明确失败结果

### package 集成相关

- 当 `enabled` 为 `false` 时，Widget 应直接返回 child，不叠加任何调试 UI
- 当宿主未注册任何动作时，动作面板应展示空状态而不是报错
- 当宿主未写入任何日志时，日志区和入口按钮计数应展示默认空状态

## 测试策略

测试以 package 角度组织，优先覆盖公共 API 与核心状态逻辑。

### 单元测试

- `DebugConsoleController` 的显示/隐藏切换
- 日志写入、清空、筛选与统计计算
- 入口按钮颜色推导逻辑
- 动作注册、分组整理、禁用态判定与执行结果
- 异常动作执行时的失败返回

### Widget 测试

- `InAppDebugConsole` 正确包裹 child 并叠加入口按钮
- 控制台显示/隐藏时 overlay 的可见性变化
- 入口按钮展示 info / warning / error 数量
- 不同日志分布下入口按钮颜色符合策略
- 动作按钮按分组展示，且禁用态可正确渲染
- 日志筛选栏切换后仅展示符合条件的日志

### 发布前验证

- 确保公共导出入口只暴露稳定 API
- 确保 package 在 `example/` 或宿主 Flutter 工程中可直接接入
- 结合 `flutter analyze` 与测试验证 package 可维护性

## 设计决策与理由

1. **不用 CLI 输入，改为动态按钮动作**
   - 符合你的明确需求
   - 更适合触屏设备和包级别即插即用场景

2. **使用控制器 + Widget 组合，而不是绑定特定状态管理方案**
   - 有利于发布到 pub.dev
   - 降低接入门槛，减少宿主约束

3. **首版不引入持久化与复杂服务层**
   - 先聚焦运行时调试核心体验
   - 避免过早设计影响 package 易用性

4. **入口按钮颜色采用“错误优先”策略**
   - 能在有限视觉空间内突出最需要关注的问题等级
   - 同时配合数量统计补足详细信息表达
