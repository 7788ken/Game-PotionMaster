# 魔药大师主界面 - AI 素材分类提示模板（Google Banana）

> Google Banana 只有文本 / 图文混合生成，没有 ControlNet、LoRA 等高级玩意。生成前把 `docs/概念图/游戏主界面 4.jpeg` 上传到参考区，权重设 0.6，采样次数保持默认 30 步，生成完全部记录写进 `docs/asset_generation.md`。

## 通用设定
- **模型模式**：`Google Banana · Pixel Illustration`。
- **参数**：`Creativity 35%`、`Sharpness 70%`、`Style Strength 55%`，防止花里胡哨又糊成一坨。
- **统一关键词**：`isometric pixel art, cozy potion shop, warm candlelight, pixel outline, detailed props, 8-bit palette`。
- **统一负面**：`photorealistic, blur, lowres, duplicate, watermark, text, hud, distorted anatomy`。
- **尺寸**：背景 1536×2732；单元素 1024×1024；UI 1400×480；特效 512×512（透明）。Banana 会自动缩放，生成后再用 Aseprite/PS 调整至需求分辨率。

## 1. 背景层（environment/bg）
```
Positive:
isometric pixel art mystical forest backdrop, twilight sky, pine tree silhouettes, distant village roofs, fireflies, gentle depth fog, warm candle glow

Negative:
characters, ui icons, text, neon lighting, smoke overlay

提示：背景无需透明通道，生成昼版和夜版各一张，夜版记得在后期提高窗户亮度。
```

## 2. 建筑主体（environment/architecture）
```
Positive:
isometric pixel alchemy shop interior, double staircase, timber beams, stone walls, red velvet drapes, warm lantern light, wooden floor tiles, clean perspective

Negative:
people, cauldron, ui overlay, signage text, cluttered props

提示：Banana 会乱塞家具，生成后用擦除工具清掉多余东西，再抠出墙体层。
```

## 3. 家具与道具（environment/props）
```
Positive:
isometric pixel potion shop props pack, wooden counter, glass display case, potion shelves, herb planter, magic circle floor tile, tidy arrangement

Negative:
characters, speech bubble, background scenery, extreme perspective

提示：分批生成（柜台一组、展柜一组、魔法阵单独一张），方便后续按需组合。
```

## 4. 角色与 NPC（characters）
```
Positive:
isometric pixel npc sprite, blue robe wizard customer, idle pose, facing southeast, holding wand, crisp pixel edges, single frame reference

Negative:
background scene, ui frames, cropped limbs, mismatched scale, realistic shading

提示：Banana 只吐单帧，生成 1~2 个关键姿势，剩余帧在 Aseprite 手工补齐，保持 16px 网格。
```

## 5. UI 组件（ui）
```
Positive:
pixel ui wooden carved top bar, currency slots, avatar circle, golden accent, bottom tab bar five slots, glowing selected state, clean transparency

Negative:
characters, scene background, text labels, photorealistic texture

提示：Banana 老爱强行上文字，若删不掉就先生成底板，再在 Figma 里排字。
```

## 6. 特效与粒子（fx）
```
Positive:
pixel magic particle loop, cauldron steam plume, glowing runes orbit, sparkles trail, transparent background, three key frames

Negative:
solid background, thick outline, smoky blur, character silhouette

提示：拿到 3 张关键帧后，在 Aseprite 补帧成 12fps 序列，导出 spritesheet。
```

## 7. 记录模板
| 日期 | 类别 | 生成文件 | Banana 模型版本 | 种子/链接 | 参数备忘 | 后期工具 | 负责人 | 备注 |
|------|------|----------|------------------|-----------|----------|----------|--------|------|

填写示例：`2024-03-17 | environment/bg | bg_interior_main_day@1.6x.png | Banana Pixel v1.4 | N/A | ref=0.6, creativity=35% | PS, Aseprite | 老王 | 夜版窗户补光`。
