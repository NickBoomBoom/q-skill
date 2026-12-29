---
name: q-idea
description: >-
  Invoke as `q-idea` to perform codebase-grounded product design and output two
  synchronized deliverables: (1) a split-pane interactive HTML PRD for demos
  (structured PRD on the left, live clickable prototype on the right with
  bidirectional requirement highlighting), and (2) an executable Spec Markdown
  for engineering implementation. Reads the existing project's design system,
  UI patterns, data models, and business logic first. Use when the user mentions
  `q-idea` or asks to design a new feature, redesign a workflow/page, write a
  PRD/spec, or generate an interactive HTML prototype based on the current
  codebase.
---

# q-idea · 产品设计、可交互 HTML PRD 与可执行研发 Spec

基于项目现有设计与业务逻辑进行产品设计，同步交付两份编号完全对齐的产物：
1. **可交互 HTML PRD**（`docs/prd/<feature-slug>.html`）：用于演示与评审（左侧结构化 PRD，右侧可点击实时原型，支持 `REQ-XX` / `BR-XX` 双向联动高亮）。
2. **可执行 Spec Markdown**（`docs/prd/<feature-slug>.spec.md`）：用于研发落地与 AI 编码执行（代码锚点、验收标准、数据与接口契约、业务规则、状态机、任务拆分与测试清单）。

## 核心设计铁律（含边界护栏）

1. **严格对齐**：页面级与组件内部元素，若无特殊视觉要求，必须严格保持对齐（基准线、网格、列宽、表单与卡片内边缘对齐）。
2. **文案说人话，严禁泄露实现细节**：
   - 默认面向非技术人员，简洁直白，且**跟随目标项目与用户对话语言**；严禁暴露数据库列名、英文枚举常量、接口字段名、技术报错码或堆栈。
   - *专业产品例外*：若项目目标用户本身为开发者/财务/物流等专业角色，保留其日常通用领域术语（如 `Webhook`、`SKU`），但错误提示与引导仍须用自然人话。
3. **数据列表/表格高密度与合理列序（当涉及表格时）**：
   - 列序遵循认知流：`（可选功能列：勾选/展开/拖拽）→ 识别主体 → 核心状态 → 关键指标/金额/数量 → 归属/负责人 → 时间 → 操作（固定最右）`。（*例外*：审计日志/资金流水表允许将「发生时间」置首）。
   - **操作列收起规则**：操作列固定在最右侧；当单行操作按钮**超出 4 个**时，将低频按钮收进「更多」按钮中，**hover 时弹出展示**（移动端/触屏支持点击展开）。
   - 单元格默认**单行展示**（`whitespace-nowrap truncate` + `title` 悬停看全文），除非用户明确要求，禁止换行撑高行高；截断字段需提供查看全文的方式（如悬停提示、行展开，或在已有详情视图中完整展示并可复制）。
   - *非表格场景*（C 端卡片流、数据看板、向导流程、移动端 H5/App 等）：按目标产品形态选用卡片、指标网格、底部弹窗或分步表单，不强行套用后台表格。
4. **复杂业务必须建模（当涉及多分支或生命周期时）**：涉及多条件分支、金额/配额计算或状态流转时，必须输出**业务规则表**（条件 / 动作 / 异常与兜底 / 影响范围）和**状态机**（状态、触发事件、流转条件、终态与可逆性）；简单展示/配置页可省略，不强行堆砌。
5. **视觉自解释，杜绝冗余 Label**：
   - **浏览/展示/筛选区**：禁止堆砌无意义的描述性标签（如“搜索：”“当前状态：”“操作区：”），通过布局位置、排版层级、间距、图标与颜色语义让用户一眼看懂。
   - *表单录入例外*：**新建/编辑表单**必须保留精简明确的字段名（尤其是多日期、多金额等易混淆输入项），严禁仅靠 `placeholder` 充当表单 Label（避免填值或回显后语义丢失）。

详细规范与正反例见 [design-and-prd-rules.md](./references/design-and-prd-rules.md)。

## 工作流（5 步）

### Step 1：读取项目上下文（Context Discovery）
按 [project-discovery.md](./references/project-discovery.md) 按目标模块收敛读取范围（Monorepo 严禁全仓盲扫），区分三种项目形态：
- **已有前端/全栈项目**：提取真实设计 Token、通用布局/组件范式、路由、数据模型与权限规则，严禁脱离项目另造一套冲突风格。
- **纯后端/缺前端项目**：提取真实 Schema、状态枚举与业务校验逻辑，界面翻译为业务文案，视觉采用干净中性基线。
- **0→1 空项目**：建立适合目标行业的最小设计基线，并在「假设与待确认」章节显式标出所有关键假设。
- 输出一段简短的「项目现状摘要」。

### Step 2：对齐需求与边界（Design Alignment）
- 梳理：业务目标、目标角色、核心用户链路、受影响页面/数据、本次**不做什么（Out of Scope）**。
- 如果存在影响核心交互或业务规则的关键歧义，先向用户提问确认，再进入方案设计。

### Step 3：产品方案与业务建模（Solution & Modeling）
- 确定信息架构与页面布局（优先复用项目现有框架；按目标产品形态选择最适合的交互载体，如列表+抽屉、移动端卡片+底部弹窗、看板/图表、分步向导等）。
- 涉及复杂逻辑时，编写**业务规则表**（`BR-XX`）与 **Mermaid 状态机**（`stateDiagram-v2` 或 `flowchart LR`，含特殊字符的节点文案必须加双引号）。
- 规划**设计拨盘**：明确信息密度（B 端工具默认高密度紧凑；C 端/移动端兼顾呼吸感与易点击的触控热区/间距）、动效强度（克制微交互）与主目标视口（桌面端 / 移动端）。
- 列出关键异常与边界状态：`正常态`、`空态`、`加载态`、`异常态`、`无权限/禁用态`（按需覆盖）。

### Step 4：双产物输出（可交互 HTML PRD + 可执行研发 Spec）
同步产出以下两份文件（若目标文件已存在，先确认是增量迭代还是另存新文件，避免误覆盖）：

1. **演示用：分栏式可交互 HTML PRD**（默认 `docs/prd/<feature-slug>.html`）
   - 读取 [html-prd-spec.md](./references/html-prd-spec.md) 与 [prd-shell.html](./templates/prd-shell.html)。`prd-shell.html` 仅为分栏外壳与双向联动骨架，右侧原型内容须完全按本次需求重塑，严禁照搬模板里的单一示例业务。
   - **运行载体与 CDN / 离线兜底**：默认面向浏览器直接打开，允许引入外部 CDN（Tailwind、Lucide、Mermaid），但外部脚本初始化必须带 `try/catch` 隔离；若运行在**严格 CSP 内嵌沙箱或离线内网环境**，改用纯内联 `<style>`（或宿主允许的样式源）与内联 SVG。
   - **规模控制（防截断）**：列表与多状态视图一律用 JS 数据驱动渲染，不手写大量重复静态 DOM；超大跨模块需求按模块拆文件产出，严禁输出半截 HTML。
   - **完整双向联动**：左侧点击 `REQ-XX` / `BR-XX` 时自动切视图/切状态/展开抽屉（窄屏切原型 Tab）再滚动高亮并弹出规则卡；右侧「标注模式」点击 `data-req` 容器反向定位左侧 PRD；顶部支持多视图、状态与桌面/手机视口切换。

2. **研发用：可执行 Spec Markdown**（默认 `docs/prd/<feature-slug>.spec.md`）
   - 读取 [dev-spec-guide.md](./references/dev-spec-guide.md)，输出可供研发团队或 AI 编码 Agent 直接执行的规格文档：变更范围与真实代码锚点、与原型一致的 `REQ-XX` 验收标准（AC）、数据模型与接口契约、**枚举（如 `type`/`status`）与固定选择数据的常量化定义（TypeScript 项目改造为 `enum`）**、`BR-XX` 业务规则与状态机、权限与边界状态、以及按依赖拆分的研发任务与测试清单。
   - **双产物强一致**：HTML PRD 与 Spec Markdown 必须共享同一套 `REQ-XX` / `BR-XX` 编号、状态名、字段与规则阈值。

### Step 5：交付前自检（Self-Check）
逐项核对后再交付给用户：
- [ ] 是否与当前项目形态和目标端匹配（复用既有风格与模型，或空项目已标明基线假设，未生搬硬套无关模板）？
- [ ] 所有页面元素及内部元素是否严格对齐（表格固定操作列悬停背景同步）？
- [ ] 文案是否自然易懂、匹配项目语言、零代码黑话与零真实敏感信息泄露？
- [ ] *（若涉及表格）* 列序是否合理？操作列固定右侧且按钮超出 4 个时低频项收进「更多」（hover 弹出）？单元格单行不换行且截断信息可查看全文？
- [ ] 浏览/筛选区是否已剔除多余描述 Label，同时新建/编辑表单保留了清晰字段名？
- [ ] *（若涉及复杂分支/流转）* 是否同时包含「业务规则表」和「状态机」？
- [ ] HTML PRD 点击左侧任意 `REQ-XX` / `BR-XX`（含隐藏抽屉/弹窗/子视图/空态），右侧是否都能自动展开并精准高亮？分栏/手机视口/窄屏 Tab 切换是否无挤压？
- [ ] 研发 Spec Markdown 是否可执行（含真实代码锚点、可测验收标准、数据/接口契约、枚举与固定选项常量化/TS `enum`、任务拆分），且所有 `REQ-XX` / `BR-XX` 编号、状态与规则阈值与 HTML PRD 完全一致？

## 增量迭代规范（v1.1+ 二次修改）

当用户对已生成的 PRD / Spec 提出修改时：
1. **编号稳定**：保留既有 `REQ-XX`、`BR-XX` 编号不乱跳；新增需求顺延编号，废弃需求标为已移除或清理干净。
2. **四处强制同步**：任何阈值、状态名、字段或规则变更，必须**同时更新**：① HTML 左侧 PRD 与业务规则表 → ② Mermaid 状态机 → ③ HTML 右侧 `REQ_META`、模拟数据及交互逻辑 → ④ 配套的 **Spec Markdown**（AC、契约、规则表与任务清单），严禁出现“演示原型改了、研发 Spec 还是旧版”。
