# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.
- 永远使用简体中文进行思考和对话

## 项目概述

魔药大师是一款基于Flutter开发的魔法主题游戏，玩家通过调配不同的魔法药水来完成挑战和任务。项目目前处于设计阶段，拥有完整的文档体系和配置文件，但Flutter代码实现尚未开始。

## 核心架构

### 项目结构
```
Game-MYDS/
├── assets/config/           # 游戏配置文件（JSON格式）
│   ├── employee_titles.json # 员工系统配置
│   ├── ingredients.json     # 食材配置
│   ├── npcs.json           # NPC配置
│   └── potion_recipes.json # 药水配方配置
├── docs/                   # 游戏设计文档
├── .spec-workflow/         # 规格化工作流系统
│   ├── templates/          # 规格化文档模板
│   ├── specs/             # 规格文档存放处
│   ├── steering/          # 指导文档
│   └── approvals/         # 审批记录
└── 概念图/                # 游戏概念设计图
```

### 游戏系统架构
游戏采用模块化设计，核心系统包括：
- **NPC系统**: 店员、顾客等角色的交互系统
- **员工系统**: 员工招聘、管理、升级机制
- **药水制作系统**: 食材收集、配方调配、制作队列
- **营业系统**: 2D营业场景、顾客服务、收入管理

### 配置驱动设计
游戏采用JSON配置文件驱动所有游戏数据和规则：
- 所有游戏实体属性通过JSON配置定义
- 配置文件放置在 `assets/config/` 目录
- 使用Flutter的assets机制加载配置数据

## 开发工作流

### 规格化开发流程
项目使用 `.spec-workflow/` 目录进行规格化开发：
1. 使用 `/zcf:init-project` 初始化项目AI上下文
2. 使用 `.spec-workflow/templates/` 中的模板创建规格文档
3. 遵循 Requirements → Design → Tasks → Implementation 流程

### 文档规范（基于AGENTS.md）
- **语言**: 所有沟通、提交信息统一使用简体中文
- **文档位置**: 新增Markdown文档放入 `docs/` 目录
- **架构约束**: 单文件不超过300-400行，单目录不超过8个文件
- **命名约定**:
  - 模块使用snake_case
  - 类名使用PascalCase
  - 常量使用SCREAMING_SNAKE_CASE
- **提交规范**: 遵循Conventional Commits格式（如 `feat: inventory`、`fix: enemy-ai`）

## 开发命令

### Flutter开发
```bash
# 安装依赖
flutter pub get

# 运行应用
flutter run

# 构建应用
flutter build apk
flutter build ios

# 运行测试
flutter test
```

### 代码质量
```bash
# 代码格式化
dart format .

# 静态分析
flutter analyze

# 运行所有检查
flutter analyze && dart format . && flutter test
```
### Flutter rules

- Use StatelessWidget for UI components without internal state.
- Use StatefulWidget for components that need to maintain state:

```dart
class Counter extends StatefulWidget {
  @override
  _CounterState createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int _count = 0;
  
  void _increment() {
    setState(() { _count++; });
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Count: $_count'),
        ElevatedButton(onPressed: _increment, child: Text('Increment')),
      ],
    );
  }
}
```

- Use state management solutions (Provider, Bloc, Riverpod) for complex apps.
- Organize code with proper folder structure (models, screens, widgets, services).
- Use named routes for navigation with Navigator.pushNamed().
- Use async/await for asynchronous operations with proper error handling.
- Use themes for consistent styling across the app.

## 配置文件管理

### 资源配置
- `pubspec.yaml` 中声明assets路径
- 配置文件更新后需要重新运行 `flutter pub get`
- 所有配置文件使用UTF-8编码

### 配置文件结构
- `employee_titles.json`: 员工职位、等级、属性配置
- `ingredients.json`: 食材属性、稀有度、获取方式配置
- `npcs.json`: NPC角色、对话、行为配置
- `potion_recipes.json`: 药水配方、效果、制作要求配置

## 重要提醒

1. **项目状态**: 当前为设计阶段，Flutter代码结构尚未建立
2. **优先级**: 优先完善文档和配置，再进行代码实现
3. **协作模式**: 使用规格化工作流进行需求分析和任务规划
4. **质量保证**: 所有提交前必须运行代码质量检查工具
5. **文档同步**: 代码变更需同步更新相关设计文档

## 规格化工作流使用

使用内置的规格化工作流工具进行开发：
- `/zcf:init-project` - 初始化项目AI上下文
- `/zcf:feat` - 功能开发命令
- `/zcf:workflow` - 专业开发工作流

这些工具会自动创建和管理 `.spec-workflow/` 中的规格文档。