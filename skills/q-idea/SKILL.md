---
name: q-idea
description: >-
  Invoke as `q-idea` to perform codebase-grounded product design and output a
  split-pane interactive HTML PRD (structured PRD on the left, live clickable
  prototype on the right with bidirectional requirement highlighting). Reads the
  existing project's design system, UI patterns, data models, and business logic
  first. Use when the user mentions `q-idea` or asks to design a new feature,
  redesign a workflow/page, write a PRD, or generate an interactive HTML
  prototype/PRD based on the current codebase.
---

# q-idea · 产品设计与可交互 HTML PRD

基于项目现有设计与业务逻辑进行产品设计，最终交付一份**分栏式可交互 HTML PRD**（左侧结构化需求文档，右侧可点击实时原型，点击需求编号自动高亮对应区域并弹出规则说明）。

## 核心设计铁律（含边界护栏）

1. **严格对齐**：页面级与组件内部元素，若无特殊视觉要求，必须严格保持对齐（基准线、网格、列宽、表单与卡片内边缘对齐；文本左对齐，数值/金额右对齐并启用 `tabular-nums`）。
2. **文案说人话，严禁泄露实现细节**：
   - 默认面向非技术人员，简洁直白；严禁暴露数据库列名、英文枚举常量、接口字段名、技术报错码或堆栈。
   - *专业产品例外*：若项目目标用户本身为开发者/财务/物流等专业角色，保留其日常通用领域术语（如 `Webhook`、`SKU`），但错误提示与引导仍须用自然人话。
3. **表格高密度与合理列序**：
   - 列序遵循认知流：`（可选功能列：勾选/展开/拖拽）→ 识别主体 → 核心状态 → 关键指标/金额/数量 → 归属/负责人 → 时间 → 操作（固定最右）`。（*例外*：审计日志/资金流水表允许将「发生时间」置首）。
   - 单元格默认**单行展示**（`whitespace-nowrap truncate` + `title` 悬停看全文），除非用户明确要求，禁止换行撑高行高；同时**所有可能被截断的字段必须在详情抽屉/弹窗中完整展示并可复制**（兼顾触屏无 hover 场景）。
4. **复杂业务必须建模**：涉及多条件分支、金额/配额计算或生命周期流转时，必须输出**业务规则表**（条件 / 动作 / 异常与兜底 / 影响范围）和**状态机**（状态、触发事件、流转条件、终态与可逆性）。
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
- 确定信息架构与页面布局（优先复用项目现有框架）。
- 涉及复杂逻辑时，编写**业务规则表**（`BR-XX`）与 **Mermaid 状态机**（`stateDiagram-v2` 或 `flowchart LR`，含特殊字符的节点文案必须加双引号）。
- 规划**设计拨盘**：明确信息密度（B 端默认高密度紧凑）、动效强度（克制微交互）与目标视口（桌面端 / 移动端 375px）。
- 列出关键异常与边界状态：`正常态`、`空态`、`加载态`、`异常态`、`无权限/禁用态`（按需覆盖）。

### Step 4：生成分栏式可交互 HTML PRD
- 读取 [html-prd-spec.md](./references/html-prd-spec.md) 与 [prd-shell.html](./templates/prd-shell.html)。
- **运行载体与 CDN 规则**：
  - 默认生成供系统浏览器打开的独立 `.html`（建议保存至项目 `docs/prd/<feature-slug>.html` 或用户指定路径），允许引入外部 CDN（Tailwind、Lucide、Mermaid），但所有外部脚本初始化必须带 `try/catch` 隔离，保证单一 CDN 失败不影响核心交互。
  - 若用户明确要求在 Antigravity 内置预览/聊天内嵌打开，须遵守内置沙箱 CSP：仅使用 `https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js`，图标与状态图改用内联 SVG，不引第三方脚本。
- **规模控制（防截断）**：列表与多状态视图一律用 JS 数据驱动渲染，不在 HTML 中手写大量重复静态 DOM；若需求横跨超过 4 个大型独立模块，先交付主框架 + 核心模块或按模块分文件产出，严禁输出半截 HTML。
- **必须实现完整双向联动**：
  - 左侧点击任意 `REQ-XX` / `BR-XX`：若目标元素位于隐藏的子页面、弹窗、详情抽屉或特定异常态中，**必须自动切页/切状态/展开抽屉（窄屏下自动切到原型 Tab）**，再滚动高亮目标并弹出规则气泡。
  - 右侧在「标注模式」下点击带 `data-req` 的容器：反向定位并高亮左侧对应 PRD 条目。
  - 右侧顶部支持**多视图切换**（如涉及多页/弹窗）、**状态切换器**与**桌面/手机视口切换**。

### Step 5：交付前自检（Self-Check）
逐项核对后再交付给用户：
- [ ] 是否与当前项目形态匹配（复用既有风格与模型，或空项目已标明基线假设）？
- [ ] 所有页面元素及内部元素是否严格对齐（数值列右对齐 + 等宽数字，固定操作列悬停背景同步）？
- [ ] 文案是否自然易懂、零代码黑话泄露？
- [ ] Table 列序是否合理？单元格是否全部单行不换行，且截断信息在详情中完整可看可复制？
- [ ] 浏览/筛选区是否已剔除多余描述 Label，同时新建/编辑表单保留了清晰字段名？
- [ ] 复杂业务是否同时包含「业务规则表」和「状态机」？
- [ ] 点击左侧任意 `REQ-XX` / `BR-XX`（包括藏在抽屉/弹窗/子视图/空态里的条目），右侧是否都能自动展开并精准高亮？
- [ ] `仅文档 / 分栏 / 仅原型` 及窄屏 Tab 来回切换是否布局正常无挤压？

## 增量迭代规范（v1.1+ 二次修改）

当用户对已生成的 HTML PRD 提出修改时：
1. **编号稳定**：保留既有 `REQ-XX`、`BR-XX` 编号不乱跳；新增需求顺延编号，废弃需求标为已移除或清理干净。
2. **三处强制同步**：任何阈值、状态名、字段或规则变更，必须**同时更新**：① 左侧 PRD 正文与业务规则表 → ② Mermaid 状态机 → ③ 右侧 `REQ_META` 气泡字典、模拟数据及交互判断逻辑，严禁出现“左边文档改了、右边原型还是旧数据”。
