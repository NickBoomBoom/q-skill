# Conventional Commits 1.0.0 与提交拆分参考

本文件补充 `q-commit` 的约定式提交细则、SemVer / CHANGELOG 联动规则与拆分正反例，按需加载。

## 1. 格式规范

```text
<type>[optional (<scope>)][optional !]: <subject>

[optional body]

[optional footer(s)]
```

### 字段要点
- **type**：必填，全小写英文单词（遵循仓库 commitlint 扩展类型优先，否则使用标准类型集：`feat`、`fix`、`perf`、`refactor`、`docs`、`test`、`build`、`ci`、`style`、`chore`、`revert`）。
- **scope**：可选，圆括号包裹的模块、子包、组件或领域标识。优先遵循目标仓库既有 `git log` 与 commitlint 的命名及大小写习惯（如组件库 `DatePicker` 或子包名）；无既有约定时默认使用小写短名词（如 `auth`、`billing`、`cli`、`ui`）。
  - Monorepo 中通常取受影响的 package/app 名；若单次提交横跨多个同级子包且属于同一特性，可省略 scope 或使用仓库约定的聚合 scope。
- **冒号后必须保留一个半角空格**：`fix(auth): ...`，禁止写成 `fix(auth):...` 或全角冒号 `：`。
- **subject**：语言按 `用户指令 > 仓库本地规范 > 既有 git log 主流语言 > 当前对话语言` 确定，末尾不加句号：
  - 中文：简洁自然地陈述结果，建议控制在 **20–30 字以内**；
  - 英文：使用祈使现在时、首字母小写（除非仓库另有约定），控制在 **50 字符以内**；
  - 整行 Header（含 `<type>(<scope>): `）总长度不超过 **72 字符**（或仓库 commitlint 上限）。
- **body**：与标题行之间**空一行**；仅用于解释“为什么改”或“影响/迁移说明”，最多 3 条简短 bullet。
- **footer**：与正文（或标题）之间**空一行**，使用 `Token: value` 或 `Token #value` 格式（如 `BREAKING CHANGE: ...`、`Closes #42`、`Refs #18`）。

## 2. 与 SemVer 及自动 CHANGELOG 的联动

自动化发布工具（如 `semantic-release`、`release-please`、`standard-version`、`changesets`、`git-cliff`）通常按如下规则解析提交历史：

| 提交特征 | 版本号影响（SemVer） | CHANGELOG 分组建议 |
| :--- | :--- | :--- |
| `<type>!:` 或 Footer 含 `BREAKING CHANGE:` | `MAJOR`（主版本 +1） | Breaking Changes（置顶高亮） |
| `feat` | `MINOR`（次版本 +1） | Features |
| `fix` | `PATCH`（修订号 +1） | Bug Fixes |
| `perf` | `PATCH`（视配置） | Performance Improvements |
| `revert` | `PATCH` | Reverts |
| `docs` / `style` / `refactor` / `test` / `build` / `ci` / `chore` | 通常不触发发版 | 默认隐藏或按仓库配置分组 |

> [!TIP]
> 正因为 `feat`、`fix` 与 `!`/`BREAKING CHANGE:` 直接驱动版本号与对外发布日志，**严禁**把内部重构标成 `feat`，或把面向用户的行为修复隐藏在 `chore` 中。

## 3. 编写与篇幅示例

### 默认单行（中文仓库 / 中文约定示例）
```text
feat(auth): 支持 OAuth 登录状态自动续期
fix(order): 修复并发下单时库存扣减重复问题
docs: 补充本地启动与环境变量说明
```

### 默认单行（英文仓库 / 英文历史示例）
```text
feat(cli): add dry-run flag for migration command
fix(cache): avoid stale read after key eviction
refactor(parser): extract token validation helper
```

### 需要 Body / Footer 的少数例外场景
```text
feat(api)!: 统一分页接口返回结构为 items 与 nextCursor

- 移除旧版 list/total 同步计数以降低大表查询开销
- 保持默认每页 20 条，最大上限收敛为 100 条

BREAKING CHANGE: /v1/orders 与 /v1/users 响应字段由 list 变更为 items，调用方需改用游标分页。
Closes #318
```

## 4. 按功能拆分：正例与反例

### 应该拆分（原子化、易 Review、易 Revert）
- 实现了新功能 A + 顺手修复了一个无关的历史 bug B → 拆为 `feat(...): ...` 与 `fix(...): ...`。
- 核心逻辑改动 + 全仓代码格式化/lint 自动修复 → 拆为业务提交与 `style: ...`，避免 Review 被海量格式噪音淹没。
- 业务变更 + 无关依赖大版本升级 → 拆为业务提交与 `build(deps): ...`。

### 不应强行拆分（避免碎片化）
- 同一功能涉及的接口定义、实现代码、对应单元测试 → 合并为同一个 `feat` 或 `fix` 提交（测试验证该功能本身时，随功能同提交可保证每个 commit 自身测试通过）。
- 同一功能伴随生成的类型声明、Schema 快照、路由表或配套文档同步 → 随功能一起提交。
- 单行配置改动与强依赖它的代码改动 → 合并提交，确保任意中间 commit 不会破坏构建。
