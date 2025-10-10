# NPC 精灵图规范

- 所有顾客 / NPC 动画放在本目录，命名模式：`<角色id>_walk.png`（例如 `wizard_customer_walk.png`）。
- 当前运行示例使用 `npc-01.png`（4×4 帧，单帧 32×48，顺序 ↓ ← → ↑）。
- 导出新素材后记得更新 `assets/config/npcs.json` 的 `sprite` 字段，以及 `docs/asset_generation.md`。
