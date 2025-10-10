# 魔药大师主界面 AI 素材生产流程（Google Banana 方案）

## 1. 基准与输出规范
- **参照基准**：`docs/概念图/游戏主界面 4.jpeg` 仍是母版。Google Banana 暂无 ControlNet，生成时在 Banana 的图文混合模式里手动上传母版，设置参考权重 0.6，并在生成后人工比对构图。
- **画面规格**：Banana 默认竖屏上限 1536×2732，按此尺寸生成主稿；导出后再用 Aseprite/PS 缩放出 @1x（960×1706）与 @1.6x（1536×2732）两份。
- **色板约束**：主色暖木棕 `#8B5A2B`、酒红 `#9F2B32`、魔法翠 `#2E8B57`、夜蓝 `#1C2740`，辅色金辉 `#D9A441`、宝石紫 `#7E4BD6`、云灰 `#C6CED9`。Banana 色漂较重，生成后需在 PS 调整色阶、饱和度，贴合该色板。
- **命名规范**：`<层级>_<类别>_<元素>_<状态>@<倍率>.png`，例如 `bg_interior_main_day@1.6x.png`、`ui_tab_store_selected@1.6x.png`。

## 2. 目录与清单
```
assets/
├── environment/
│   ├── bg/                 # 背景底图（昼/夜/天气）
│   ├── architecture/       # 建筑主体分层（墙体、楼梯、屋顶）
│   └── props/              # 家具、陈列柜、魔法阵、花圃等
├── characters/
│   ├── staff/              # 店员、助手帧序列
│   ├── customers/          # 顾客/NPC 帧序列
│   └── ambient/            # 动物、萤火虫等循环动画
├── ui/
│   ├── bars/               # 顶部资源栏、底部导航栏
│   ├── buttons/            # 悬浮按钮、对勾、活动中心
│   └── icons/              # 功能图标，打包 spritesheet
└── fx/
    ├── particles/          # 魔法粒子、光点轨迹
    ├── cauldron/           # 坩埚沸腾、烟雾
    └── lighting/           # 灯具闪烁、光锥遮罩
```

生成成果与问题全部登记在 `docs/asset_generation.md`，Banana 参数虽少也必须记录。

## 3. AI 生成阶段
### 3.1 提示模板总则
- **风格锁定**：提示固定 `isometric pixel art`, `cozy potion shop`, `soft warm lighting`, `pixel outline`, `8-bit palette`。
- **控制手段**：Banana 不支持 ControlNet、深度、Tile。若开启“参考图加强”选项，把母版设 0.6 权重即可；若无此功能，则改为局部放大法——先生成完整场景，再用裁剪模式针对局部重新生成。
- **输出要求**：除背景层外均选 PNG+透明通道。每类至少生成 5 张候选，记录配色差异，挑选最接近母版的留下。

### 3.2 分类提示模板（Banana 推荐）
- **背景层**（environment/bg）
  - Positive：`isometric pixel art mystical forest backdrop, twilight sky, pine silhouettes, distant village roofs, gentle candle glow`
  - Negative：`ui icon, people, text, logo`
  - 备注：Banana 透明通道默认关闭，背景层保留不透明。
- **建筑主体**（environment/architecture）
  - Positive：`isometric pixel alchemy shop interior, double staircase, wooden floor, stone walls, red drapes, warm lantern light`
  - Negative：`characters, cauldron, hud`
  - 备注：生成后用套索抠出主体，必要时在 Banana 里使用“消失刷”删除多余家具。
- **家具道具**（environment/props）
  - Positive：`isometric pixel potion shop props set, wooden counter, glass display case, potion shelves, herb planter, tidy arrangement`
  - Negative：`people, speech bubble, background scenery`
  - 备注：Banana 常把多个道具粘一起，生成后手工分层。
- **角色/NPC**（characters）
  - Positive：`isometric pixel npc sprite, blue robe wizard, idle loop, facing southeast, crisp edges`
  - Negative：`blurry outline, realistic rendering, mismatched scale`
  - 备注：Banana 只能出单帧，先生成关键姿态，再在 Aseprite 手工补 3 帧循环。
- **UI 元素**（ui）
  - Positive：`pixel ui wooden bar, currency slots, avatar frame, golden highlight, clean layout, transparent background`
  - Negative：`character, scene background, text labels`
  - 备注：Banana 会自动加文字，若去不掉就生成纯底图，后期再排版。
- **特效粒子**（fx）
  - Positive：`pixel magic particle loop, cauldron steam, glowing runes, transparent background`
  - Negative：`solid background, thick outline, smoke blur`
  - 备注：Banana 动画支持有限，先导出 3 张关键状态，再在 Aseprite 插帧凑 12fps。

提示词、采样步数、种子值（若 Banana 提供）统一写进 `docs/提示词/AI生成模板_素材分类.md` 的表格区。

## 4. 后期处理流程
1. **筛选入库**：从 5 张候选里挑最接近母版构图与色调的版本，余下丢进 `assets/_drafts/`。
2. **像素修补**：Aseprite 检查透视与锯齿，保持光源 45°；Banana 输出偶尔糊边，直接重画像素。
3. **调色校准**：在 Photoshop/Photopea 里调曲线、色相饱和度即可，不再使用 LUT。
4. **透明处理**：Banana 有时导出半透明噪点，使用“去除杂色”或手工擦除；确认除背景层外都保留 Alpha。
5. **动画处理**：角色、特效补帧到规定帧率（背景 12fps、角色 16fps、UI 24fps），导出 spritesheet + JSON。
6. **命名与落盘**：按规范命名放入对应文件夹，立刻更新 `docs/asset_generation.md` manifest。

## 5. 集成节奏
1. **阶段一**：背景与建筑静态图完成后进项目验证遮挡与视差。
2. **阶段二**：家具、魔法阵、花圃等静态 props 落地，配合 Banana 生成的特效关键帧做粒子合成。
3. **阶段三**：角色/NPC 关键帧手工补齐动画，挂载 AI/NPC 逻辑。
4. **阶段四**：导入 UI 元件，Figma 九宫切片，确认按钮尺寸和留白。
5. **验收**：在游戏内逐层验收，问题登记到 `docs/asset_generation.md` 的 QA 表。

## 6. 记录与复现要求
- 每次生成都写日志：类别、文件名、Google Banana 模型版本、提示词、种子（如无则填 N/A）、后期工具、负责人。
- README 进度表同步新增“Google Banana 素材流程”条目，保证团队知道流程降级。
- 源文件（PSD、Aseprite、Spine）仍存 `assets/source/`；仓库只提交清单和压缩后成品。
