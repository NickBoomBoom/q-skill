---
name: q-commit
description: >-
  Explicitly invoked ONLY when the user directly mentions `q-commit` (or
  `/q-commit`), or when the target repository's local instructions (e.g.,
  `AGENTS.md`) explicitly mandate `q-commit`. Do NOT auto-trigger on generic git
  commit, diff review, or commit-message requests unless `q-commit` is named
  (once activated, follow-up turns in the same conversation continue applying
  this skill). Performs a focused pre-commit code review, splits changes safely
  by logical feature or intent, and creates Conventional Commits
  (`<type>(<scope>): <subject>` with optional body and footer) compatible with
  automated changelogs and semantic versioning.
---

# q-commit · 提交前审阅、按功能拆分与约定式提交

> **触发与意图边界**：
> - **显式触发**：仅当用户直接点名 `q-commit`（或 `/q-commit`），或目标仓库本地规则显式要求使用 `q-commit` 时激活；激活后的同一会话后续轮次（如回复风险修复选项、确认拆分方案）继续遵循本规范。
> - **按用户意图止步**：默认执行「审阅 → 拆分 → 提交」完整闭环；若用户在唤起时明确声明**“仅审阅风险（暂不提交）”**或**“仅生成提交文案/拆分方案”**，则在输出审阅结果或提交草案后停止，**不执行** `git add` / `git commit`。

在执行 `git commit` 前完成聚焦的代码审阅与风险拦截，再按独立功能/意图拆分变更，生成符合 **Conventional Commits 1.0.0** 规范（`<type>(<scope>): <subject>`，含可选 Body 与 Footer，兼容自动生成 CHANGELOG 与语义化版本号）的提交并写入当前 Git 仓库。

## 工作流（6 步）

### Step 1：读取仓库规则与提交基线
1. 检查目标仓库的本地规范（若存在）：`AGENTS.md`、`CONTRIBUTING.md`、commitlint/husky 配置（如 `.commitlintrc*`、`commitlint.config.*`、`.gitmessage`）以及分支/测试要求。
2. 探测提交风格与 Git 状态：
   - 运行 `git status --short` 确认当前分支、工作区状态（是否处于 merge/rebase/cherry-pick/detached HEAD，或无变更）。
   - 若仓库已有提交历史，运行 `git log -n 10 --oneline` 识别仓库既有的**提交语言（中文/英文等）**、**scope 命名与大小写习惯**及本地约定。

### Step 2：界定待提交变更范围
- **优先已暂存变更**：先运行 `git diff --cached --stat` 与 `git diff --cached`。
- **无已暂存变更时**：运行 `git diff --stat` 与 `git diff`，并用 `git ls-files --others --exclude-standard` 查看相关未跟踪文件。
- **严禁越界暂存**：在用户明确要求提交或确认范围前，不主动执行 `git add`；不把无关的脏文件或临时文件纳入本次提交。
- **大变更收敛**：先通过 `--stat` 评估体量，跳过 lockfile、构建产物、压缩包等噪音文件的逐行阅读；若 diff 过大导致无法有把握地审阅，直接说明并建议先拆小再提交。

### Step 3：提交前代码审阅与验证
按变更所属技术栈与产品形态聚焦审阅（详细清单见 [review-and-edge-cases.md](./references/review-and-edge-cases.md)），**正确性、安全性与边界情况优先于风格偏好**：
- **必查项**：硬编码密钥/令牌/凭据/真实敏感隐私数据（PII）、逻辑 bug、行为回归、运行时异常、数据丢失、API/Schema/配置不兼容。
- **按场景触发**：
  - *当涉及服务端/数据/并发时*：检查鉴权与权限越界、输入校验、事务与数据一致性、异步/竞态条件、资源泄露。
  - *当涉及前端/客户端 UI 时*：检查空态、错误态、加载态、状态同步与用户可见破坏。
  - *当涉及脚本/配置/基础设施时*：检查环境假设、破坏性默认值、幂等性与失败退出码。
- **有针对性的验证**：在可行且符合仓库规则的前提下，运行与变更区域相关的最小测试、类型检查或构建；若因环境受限、离线或无对应脚本而未运行，如实记录原因，不伪造通过结论。
- 忽略纯审美偏好，除非它违反明确的仓库规则或造成可见破坏。

### Step 4：按风险等级分级拦截与修复闭环
按严重级别归类审阅发现的问题：
- `P0`（硬阻塞）：安全漏洞、密钥/敏感数据（PII）泄露、必现崩溃、数据破坏。
- `P1`（硬阻塞）：核心路径回归、鉴权缺陷、并发/状态错乱、未处理的破坏性契约变更。
- `P2`（轻量提示）：中等边界情况或非阻塞测试缺口（如原型/脚本无单测）。

**拦截策略**：
- **存在 `P0` 或 `P1` 时，提交前必须停止**，按以下模板输出供用户决策（如有 `P2` 可一并附列）：
```text
发现以下提交前风险：
1. [P1] path/to/file:42 - 问题简述
   风险：...
   修复计划：...
   验证：...

请选择：修复 1 / 修复 1,2 / 忽略风险直接创建 commit / 停止。
```
- **仅存在 `P2`（无 `P0`/`P1`）时**：不强行中断挂起流程（避免测试缺口告警疲劳或自动化子任务死锁），继续推进并在拆分确认或最终汇报中如实提示剩余 `P2` 风险。
- **修复后复审**：若用户选择修复指定编号，遵守仓库修改规则完成最小修复后，**必须回到 Step 2/3 重新复核最新 diff 并运行关联验证**，确认未引入新问题后再进入 Step 5。
- 若用户选择停止：结束流程，不执行任何 `git add` / `git commit`。

### Step 5：按功能拆分并生成约定式提交
无风险或用户明确要求继续提交时，按独立功能/意图拆分变更并逐个提交（详尽规范与正反例见 [conventional-commits.md](./references/conventional-commits.md)）：

#### Conventional Commits 1.0.0 核心格式
```text
<type>(<scope>): <subject>

[optional body]

[optional footer(s)]
```
- **`<scope>` 可选**：标明受影响模块/包/组件（优先复用目标仓库既有 scope 命名与大小写习惯，无历史约定时默认使用小写短名词，如 `auth`、`api`、`cli`、`deps`）；跨全局或单模块仓库可省略，写作 `<type>: <subject>`。
- **常用 `<type>` 与版本/CHANGELOG 语义**：
  - `feat`：面向用户或 API 的新功能（触发 SemVer `MINOR`）。
  - `fix`：修复 bug（触发 SemVer `PATCH`）。
  - `perf`：性能优化（通常归入 CHANGELOG）。
  - `refactor`：不改变外部行为的内部结构调整。
  - `docs`：仅文档变更。
  - `test`：仅测试新增或调整。
  - `build`：构建系统、打包或外部依赖变更。
  - `ci`：CI/CD 配置与脚本变更。
  - `style`：不影响代码含义的纯格式调整。
  - `chore`：不涉及源码与测试的其他维护性变更。
  - `revert`：回退历史提交（Body/Footer 标明被回退的 hash）。
- **破坏性变更（触发 SemVer `MAJOR`）**：在冒号前加 `!`（如 `feat(api)!: 移除 v1 登录接口`），或在 Footer 写 `BREAKING CHANGE: <迁移说明>`，两者可并用。

#### 篇幅与语言控制
- **语言跟随优先级**（不硬编码单一语种）：
  1. 用户在当前指令中显式指定的语言；
  2. 目标仓库本地规范（`AGENTS.md`、`CONTRIBUTING.md`、commitlint 配置等）明确约定的语言；
  3. 目标仓库既有 `git log` 历史的主流语言（英文仓库用自然英文，中文仓库用简洁中文）；
  4. 空仓库（无历史提交且无本地规范）时，跟随用户当前对话语言。
- **默认单行与长度边界**：`<subject>` 直接说清“做了什么”，末尾不加句号；**中文建议 20–30 字以内，英文控制在 50 字符以内，整行 Header（含 `type(scope): `）总长度不超过 72 字符**（若仓库 commitlint 有更严限制则从其配置）。
- **Body 默认省略**：仅在单行无法交代关键背景（破坏性变更原因、非显然的方案取舍、必要迁移步骤）时添加，**最多 3 条 bullet，每条一句话**；禁止把审阅过程、测试命令、文件清单或琐碎实现细节写进 Body。
- **Footer**：仅用于 `BREAKING CHANGE:`、`Closes #123` / `Refs #123` 或 `Co-authored-by:` 等结构化元数据。

#### 拆分原则与安全边界
- 每个 commit 只包含一个可独立理解与回滚的功能、修复、文档、测试或维护主题；不把互不依赖的功能、纯格式化、无关依赖升级混入同一提交。
- **不为拆分而拆分**：共同完成同一功能的多文件改动，以及随该功能同步更新的文档、类型声明或自动生成产物，应放在同一个 commit 中。
- **默认文件级安全拆分**：在非交互式 Shell 环境中，默认按**文件粒度**分批暂存提交，**严禁**通过临时删改工作区代码再回填等高危方式强拆同一文件的 hunk；当同一文件混杂多个主题时，默认归入主意图提交（必要时在描述中说明）或询问用户是否手动 `git add -p`。
- **歧义先确认**：当工作区同时混有未暂存/未跟踪文件，或多提交拆分边界存在歧义时，先向用户简要列出拟拆分提交方案确认后再执行。

### Step 6：逐批执行 `git commit` 并收尾校验
1. 若用户未限定“仅审阅/仅拟文案”，逐组暂存当前提交所需的文件，执行 `git commit` 并记录生成的短 hash。
2. 若命中 `pre-commit` / `commit-msg` 等 Git hook 失败，如实报告错误并协助修复，**严禁私自使用 `--no-verify` 跳过钩子**，也不要未经同意执行 `--amend` 改写历史提交。
3. 全部提交完成后，再次运行 `git status --short` 确认未误提交无关文件，并按以下简洁格式汇报：
   - 一句话说明验证结果（或未运行的原因）。
   - 每条提交一行：`hash type(scope): subject`。
   - 若带已知风险提交，简述剩余风险；若工作区仍有未提交变更，简要列出。
   - 不在回复中重复粘贴完整 commit body 或逐文件 diff 清单。

## 硬约束

- 绝不在提交信息中掩盖已知 bug、安全隐患或未验证假设。
- 绝不将真实密钥、令牌、凭据或生产敏感信息提交进仓库。
- 除非用户明确要求合并为单个 commit，默认按功能/意图分批提交。
- 未经用户选择对应修复，不擅自修改或“顺手美化”用户代码。
