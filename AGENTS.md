# Repository Guidelines

## 通用规则
- **沟通**：所有讨论、提交信息与评审意见统一使用简体中文，避免混用语言导致理解偏差。
- **文档**：新增 Markdown 文档一律放入 `docs/`，讨论草案归档到 `discuss/`（不存在时先创建目录并说明用途），根目录文档需得到维护者确认后再新增。
- **架构**：动态语言单文件不得超过 300 行，静态语言不超过 400 行；单个目录控制在 8 个文件以内，发现僵化或循环依赖立即提出改进建议并登记在 `docs/architecture/backlog.md`。
- **运行与调试**：启动、部署、调试均优先调用 `scripts/` 下的 Shell 脚本；若脚本失效，先修复脚本；运行服务前确认日志重定向至 `logs/`，并在 `.gitignore` 中忽略临时日志。

## 项目结构与模块划分
当前仓库包含 `docs/` 与 `.spec-workflow/`；业务源码统一放入 `src/`，分层建议为 `core/`（游戏内核）、`ui/`（界面）、`platform/`（平台适配），公共工具沉淀在 `src/common/`。测试夹具与素材保存于 `assets/`，命名与代码引用保持一致，并在 `docs/structure.md` 中登记新的入口模块。

## 构建、测试与开发命令
使用 `python -m venv .venv && source .venv/bin/activate` 初始化环境，随后执行 `pip install -r requirements.txt` 同步依赖。常规校验依赖 `scripts/lint.sh` 与 `scripts/typecheck.sh`（内部可调用 `ruff`、`mypy` 或 `flake8`），所有提交前先运行 `make lint`。自动化测试通过 `pytest` 或 `make test` 执行，若需本地演示则维护 `scripts/run.sh` 并记录运行前置条件。

## 代码风格与命名约定
遵循 PEP 8 与四空格缩进，模块命名使用 snake_case，类名使用 PascalCase，常量使用 SCREAMING_SNAKE_CASE。资源文件命名与引用标识一致，例如 `assets/ui/menu_background.png`。公共函数与类需补充中文 docstring，说明输入、输出与副作用；提交前执行 `ruff --fix` 与 `black .` 保持格式一致。

## 测试指引
目标覆盖率保持在 85% 以上，修复缺陷时同步增加回归用例。测试文件命名为 `test_<module>.py`，用例函数需描述预期行为，如 `test_player_inventory_handles_overflow`。涉及随机数的场景统一使用 `pytest` fixture 设置随机种子；大体量样本放入 `tests/data/` 并在 teardown 中清理临时文件。

## 提交与合并请求规范
遵循 Conventional Commits（如 `feat: inventory`、`fix: enemy-ai`），范围对齐受影响模块。合并请求必须包含变更摘要、验证步骤与截图或录屏（若涉及 UI）。关联相关 Issue，更新 `docs/changelog.md` 并在 PR 描述中列出脚本运行结果。至少邀请一位熟悉子系统的维护者评审，必要时附带 `scripts/` 输出日志。

## 代理流程提示
开发前利用 `.spec-workflow/` 模板补充需求、设计与任务清单，废弃文档移至 `.spec-workflow/archive/` 并简述原因。流程或工具更新后，及时修订本指南并在 `discuss/` 发帖广播。
