# 魔药大师 - Flutter 游戏项目

魔药大师是一款基于Flutter开发的魔法主题游戏，玩家需要通过调配不同的魔法药水来完成各种挑战和任务。

## 技术栈

- **框架**: Flutter 3.x
- **语言**: Dart
- **状态管理**: Provider
- **数据存储**: SharedPreferences, Hive
- **网络请求**: dio
- **依赖管理**: flutter pub
- **测试**: flutter_test, mockito

## 项目结构

```
Game-MYDS/
├── lib/                     # Flutter 源码
│   ├── screens/             # 界面与路由
│   ├── theme/               # 主题与色板
│   └── widgets/             # 主界面复用部件
├── assets/
│   ├── environment/
│   │   └── bg/              # 主界面背景与环境素材
│   ├── characters/
│   │   └── npc/             # NPC 行走序列帧
│   └── config/              # 配置与数值文件
├── docs/                    # 项目文档
├── assets/environment/manifest.json # 素材清单
├── analysis_options.yaml    # Lints 配置
├── pubspec.yaml             # Flutter 项目配置
└── README.md                # 项目说明
```

## 重要文档

### 设计文档
- [游戏策划文档](docs/游戏策划文档.md) - 游戏核心玩法和系统设计
- [AI 素材生产流程](docs/资产生产流程_AI全自动.md) - 主界面素材拆分与流程规范
- [生成页面架构图](docs/生成页面架构图.md) - 页面架构设计

### 系统设计文档
- [NPC系统设计](docs/NPC系统设计.md) - NPC角色系统设计
- [员工系统设计](docs/员工系统设计.md) - 员工管理系统设计
- [UI布局](docs/UI布局.md) - 界面布局设计

### 提示词与资源
- [首页完整生成提示词](docs/提示词/首页完整生成提示词.md) - 主界面整图生成指引
- [AI 生成模板 - 素材分类](docs/提示词/AI生成模板_素材分类.md) - 各类素材的提示与记录规范
- [游戏背景生成提示词](docs/提示词/游戏背景生成提示词.md) - AI生成游戏背景的提示词

### 配置文档
- [原材料配置表](docs/原材料配置表.md) - 游戏原材料配置
- [药水配方表](docs/药水配方表.md) - 药水配方配置

### 开发规范
- [AGENTS.md](AGENTS.md) - 项目开发规范和指南

## 项目进度

- **2025-10-11**：HomeScreen 背景改用 cover 平铺，并在小屏/大屏之间切换 HUD 缩放策略
- **2025-10-10**：HomeScreen 增加调试菜单，支持录制并复制 NPC 行走路径
- **2025-10-10**：初始化 Flutter 工程结构，接入主界面背景并完成 HomeScreen 布局 demo
- **2025-10-09**：建立主界面 AI 素材拆分与生成流程文档，并针对 Google Banana 模型降级参数与提示模板
- **2025-10-09**：添加游戏背景生成和2D营业场景动画提示词
- **2025-10-08**：梳理厨房制作队列与员工扩容规则
- **2025-10-08**：完成NPC系统设计文档
- **2025-10-08**：完成员工系统设计文档
- **2025-10-08**：添加原材料和药水配方配置表

## 开发环境设置

1. 确保已安装 Flutter SDK (3.19+) 与 Dart
2. 克隆项目到本地
3. 在项目根目录执行 `flutter pub get`
4. 运行 `flutter run` 启动游戏（主界面默认展示 HomeScreen 背景与 UI 布局）
5. 执行 `flutter test` 可运行基础 Widget 测试（NPC 路径与动画存在占位资源，替换 `assets/characters/customers/wizard_walker.png` 即可）

## 贡献指南

请参考 [AGENTS.md](AGENTS.md) 了解项目的开发规范和贡献指南。
