# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 语言约定

永远使用简体中文进行思考和对话,包括提交信息和文档内容。

## 项目概述

魔药大师是一款基于 Flutter 开发的魔法主题模拟经营游戏。玩家经营魔法药店,通过调配药水、服务顾客、管理员工来发展店铺。

## 开发命令

### 核心开发命令
```bash
# 安装依赖
flutter pub get

# 运行应用(在连接的设备或模拟器上)
flutter run

# 运行测试
flutter test

# 代码格式化与静态分析
dart format lib test
flutter analyze

# 构建发布版本
flutter build apk
flutter build ios
```

### 提交前检查
在每次提交前运行:
```bash
flutter analyze && dart format lib test && flutter test
```

## 架构设计

### 核心模块结构
```
lib/
├── main.dart              # 应用入口
├── app.dart              # App 根组件
├── screens/              # 页面组件(路由级)
│   └── home_screen.dart  # 主界面(包含场景缩放与 NPC 系统)
├── widgets/              # 可复用组件
│   ├── npc_walker.dart   # NPC 动画行走组件
│   ├── resource_bar.dart # 资源条
│   ├── bottom_nav_bar.dart
│   └── side_action_buttons.dart
├── models/               # 数据模型
│   └── scene_transform.dart  # 场景坐标转换
└── theme/                # 主题与色板
    ├── app_colors.dart
    └── app_theme.dart

assets/
├── environment/bg/       # 背景素材
├── characters/npc/       # NPC 精灵图
└── config/              # 游戏配置 JSON
    ├── npcs.json        # NPC 配置(类型、对话、出现概率)
    ├── npc_paths.json   # NPC 行走路径(基于 1536×2732 设计分辨率)
    ├── ingredients.json
    ├── employee_titles.json
    └── potion_recipes.json
```

### 设计分辨率与坐标系统

游戏使用固定设计分辨率 **1536×2732** 作为坐标基准:
- 所有 NPC 路径、UI 坐标都基于此分辨率定义
- 运行时通过 `SceneTransform` 转换到实际屏幕坐标
- 背景图命名格式: `bg_interior_main_night@1.6x.png`(表示相对于设计分辨率的缩放倍数)

### NPC 系统实现

#### NPC 行走路径录制
`HomeScreen` 包含调试菜单,用于在设计分辨率坐标下录制 NPC 行走路径:
1. 点击左上角"调试工具"按钮
2. 选择"开始路径录制"
3. 在场景背景上点击叠加路径节点
4. 选择"复制路径"生成 JSON 格式路径数组
5. 将路径粘贴到 `assets/config/npc_paths.json`

#### NPC 组件使用
`NpcWalker` 组件实现基于精灵图的行走动画:
- 接收基于设计分辨率的路径点列表
- 自动扩展路径为直角移动(先垂直后水平)
- 支持 4 方向行走动画(上下左右)
- 精灵图规格: 4×4 网格,每帧 32×48px

参考实现见 `lib/screens/home_screen.dart:113-116` 和 `lib/widgets/npc_walker.dart`。

### 配置驱动设计

游戏数据通过 JSON 配置文件管理,便于策划调整:
- `npcs.json`: 顾客类型、出现概率、偏好药水、对话内容
- `npc_paths.json`: 各 NPC 类型的行走路径(设计坐标系)
- `ingredients.json`: 原材料属性、获取方式
- `employee_titles.json`: 员工职位、属性、升级规则
- `potion_recipes.json`: 药水配方、效果、制作要求

配置文件需在 `pubspec.yaml` 的 `assets` 段声明。修改配置后无需重新运行 `flutter pub get`。

## 代码规范

### 命名约定
- 文件与目录: `snake_case`
- 类名: `PascalCase`
- 变量与函数: `camelCase`
- 常量: `SCREAMING_SNAKE_CASE`(或 `lowerCamelCase` 用于 Dart 常量)

### 格式规范
- 使用 2 空格缩进
- 多行 Widget 树使用尾随逗号
- 运行 `dart format` 自动格式化
- Lint 规则见 `analysis_options.yaml`(基于 `flutter_lints`)

### Widget 架构
- 无状态组件使用 `StatelessWidget`
- 需要内部状态管理使用 `StatefulWidget`
- 共享状态使用 Provider/Riverpod(待引入)
- 主题相关常量定义在 `lib/theme/`

## 提交规范

遵循 Conventional Commits 格式,使用简体中文描述:
- `feat: 添加 NPC 行走动画系统`
- `fix: 修复场景坐标转换精度问题`
- `docs: 更新游戏策划文档`
- `chore: 更新依赖版本`

每个 PR 需包含:
- 功能描述(中文)
- 测试通过证明(`flutter test` 输出)
- UI 变更的截图或录屏

## 项目文档

重要设计文档位于 `docs/`:
- `游戏策划文档.md`: 核心玩法与系统设计
- `NPC系统设计.md`: NPC 类型、行为、对话系统
- `员工系统设计.md`: 员工招聘、升级、技能树
- `资产生产流程_AI全自动.md`: AI 素材生成流程与规范
- `提示词/`: AI 生成素材的提示词模板

代码变更需同步更新相关文档。

## 规格化工作流

项目使用 `.spec-workflow/` 进行结构化开发:
- `/zcf:init-project` - 初始化项目 AI 上下文
- `/zcf:feat` - 功能开发命令
- `/zcf:workflow` - 六阶段专业工作流

开发新功能前建议使用这些工具进行需求分析和任务规划。
