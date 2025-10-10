# AI 素材生成清单

## 文档用途
- 记录魔药大师主界面及相关场景使用的 AI 生成素材。
- 追踪提示词、模型版本、种子值与后期处理详情，确保可复现。
- 作为程序与美术同步的资产 manifest，避免重复生成或缺失。

## 1. 素材清单
| 类别 | 文件名 | 用途说明 | Banana 模型版本 | 种子/链接 | 参数备忘 | 后期负责人 | 状态 |
|------|--------|----------|------------------|-----------|----------|--------------|------|
| environment/bg | environment/bg/bg_interior_main_night@1.6x.png | 主界面夜景主背景 | Pixel Illustration v1 | N/A | ref=0.6, creativity=35%, sharpness=70%, style=55% | 老王 | 后期中 |
| characters/npc | characters/npc/npc-01.png | 顾客蓝发巫师行走序列 | Banana Pixel v1.4 | N/A | ref=0.55, creativity=30%, sharpness=65% | 老王 | 待入库 |
| environment/architecture |  |  |  |  |  |  | 待生成 |
| environment/props |  |  |  |  |  |  | 待生成 |
| characters/staff |  |  |  |  |  |  | 待生成 |
| characters/customers |  |  |  |  |  |  | 待生成 |
| ui/bars |  |  |  |  |  |  | 待生成 |
| ui/buttons |  |  |  |  |  |  | 待生成 |
| fx/particles |  |  |  |  |  |  | 待生成 |

> 状态字段统一：`待生成` / `生成中` / `后期中` / `已验收`。完成条目后追加新行，保留历史。

## 2. 提示词参数登记
| 类别 | Positive Prompt | Negative Prompt | Banana 参数 | 参考权重 | 备注 |
|------|-----------------|-----------------|------------|----------|------|
| 背景层 | isometric pixel art mystical forest backdrop, twilight sky, pine tree silhouettes, distant village roofs, fireflies, gentle depth fog, warm candle glow | characters, ui icons, text, neon lighting, smoke overlay | creativity=35%, sharpness=70%, style=55% | 0.6 | 夜版窗户补光；导出 1536×2732 PNG |
| 建筑主体 |  |  |  |  |  |
| 家具道具 |  |  |  |  |  |
| 角色 NPC |  |  |  |  |  |
| UI 组件 |  |  |  |  |  |
| 特效粒子 |  |  |  |  |  |

填写示例：`背景层 | isometric pixel art mystical forest... | characters, text | creativity=35%, sharp=70% | ref=0.6 | 夜版窗户补光`。

## 3. QA 记录
| 日期 | 类别 | 问题描述 | 处理动作 | 负责人 | 结果 |
|------|------|----------|----------|--------|------|
|  |  |  |  |  |  |

发现瑕疵或被程序反馈不合规时立即填写，避免重复踩坑。
