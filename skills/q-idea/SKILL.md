---
name: q-idea
description: >-
  Explicitly invoked ONLY when the user directly mentions `q-idea` (or `/q-idea`).
  Do NOT auto-trigger on generic feature design, UI redesign, or PRD/spec requests
  unless `q-idea` is named (once activated, follow-up iterations in the same
  conversation continue applying this skill). Performs codebase-grounded product
  and technical design, outputting ONE self-contained HTML deliverable that
  integrates: (1) a pure full-screen interactive prototype (with a draggable
  corner floating pill and zero fake topbar/state-switcher pollution), (2) a
  clean modular Product Document tab backed by raw Markdown with one-click copy
  and `.md` export, and (3) a separate Engineering Implementation tab backed by
  raw Markdown (capturing reference code paths, target anchors, API contracts,
  component mappings, and enum/constant rules) with one-click copy and `.md` export.
---

# q-idea · 单文件全闭环产品原型、可导出产品文档与研发实现

> **触发边界**：仅当用户显式点名 `q-idea`（或 `/q-idea`）时激活；激活后的同一会话内，针对该产物的后续多轮打磨（包括用户顺手补充的交互调整、参考源码路径或技术实现要求）继续遵循本规范（若长对话发生上下文压缩，先重读本文件及相关参考章节）。

基于目标项目的真实组件风格与业务逻辑进行设计，**只交付一个自包含的 `.html` 文件**（优先遵循目标项目既有文档目录约定，无约定时默认落盘 `docs/prd/<feature-slug>.html`；“自包含”指不拆分本地外部 JS/CSS/MD 文件、单文件可独立分发打开，**而非禁止加载标准公共 CDN 运行时**），内部聚合三大纯净板块：

1. **100% 纯净交互原型（默认全屏视图）**：**无假顶栏、无“正常/空/加载/异常”全局状态下拉框、无页面切片下拉框**，仅在角落保留一个**可拖拽半透明悬浮小胶囊**（`产品文档 | 研发实现`），100% 沉浸式还原目标系统的真实界面（桌面端全宽工作台 / 移动端居中手机视口；纯后端 / CLI / SDK 等无 GUI 需求按需呈现可交互流程图与接口契约看板）。
2. **产品文档页签（`#prd-markdown` · 支持一键复制与导出 `*-prd.md`）**：底层直接存原生 Markdown，按业务模块自然叙事（背景与范围边界 → 页面信息架构图 → 分模块核心功能与交互规则 → 权限与待确认项），**不打 `REQ-XX` 碎片标注卡片，不堆砌源码细节**。
3. **研发实现页签（`#dev-markdown` · 单独一块 · 支持一键复制与导出 `*-dev.md`）**：底层直接存原生 Markdown，**不重复抄写产品文档的业务描述**，专门高密度沉淀：**参考源码与目标落盘路径对照、既有接口核对与后端新增/改造标记、UI 组件库映射、枚举与常量集中收口规范、实施拆分与关键边界测试**。用户在打磨 Demo 期间顺手提到的任何参考路径与技术实现，实时归入此板块。

---

## 核心设计铁律（含边界护栏）

1. **界面纯粹，零多余状态污染**：
   - 严禁在业务页面上方强塞 Demo 控制台顶栏或 `stateSwitcher` 状态下拉框；空态（如搜索无结果）、局部加载（同步/保存进度）和异常校验全部由真实业务操作自然触发。
   - **分层弹层铁律**：抽屉（`Drawer`）与二级/三级弹窗（`Modal` / 确认框）**必须使用各自独立的状态与分层挂载容器**，严禁用单一枚举变量（如 `overlay = 'edit' | 'confirm'`）互斥切换导致打开二级弹窗时底层抽屉消失或草稿闪烁。
2. **完整目标态真交互（严禁阉割置灰 · 严禁合并弹窗糊弄）**：
   - 原型演示的是**目标产品方案**：即使某功能在生产落地时需新增/改造后端接口，**交互原型也必须在前端内存中把完整目标流程做通**（辅以轻量提示条并在 `研发实现` 标明接口前置诉求），**严禁借口“等待后端接口”把核心按钮直接 `disabled` 阉割**。
   - 涉及本地文件上传/解析（如 Excel 导入）或模板下载/导出时，除支持真实文件选择外，**推荐提供「使用示例文件 / 示例清单」一键体验按钮**并用 `Blob` / 仿真进度跑通闭环。
   - 方案中明确独立列出的业务抽屉与弹窗（如差异对比同步、范围配置、双重校验删除确认、草稿保存前撤销、主子表多级 `rowSpan` 合并等）必须逐一独立做实，**严禁把多个不同弹窗硬塞进一个通用简陋壳子，严禁只弹 `toast` 不改数据或用点击文字硬切状态跳过弹窗**。
3. **严格对齐与视觉自解释**：
   - 页面级基准线与组件内部基准线严格对齐；固定列行悬停背景同步变色；数字编号、金额、进度、日期统一等宽（`tabular-nums`）。
   - 筛选与展示区剔除多余前置废话标签（建议采用「上层浅底筛选卡片 + 下层左选右批工具栏」分离布局）；**新建/编辑表单必须保留清晰的字段 Label**，严禁仅靠 `placeholder` 充当表单标签。
4. **单一功能入口，严禁同页重复**：
   - 同一可见视图内，同一功能或筛选维度只保留唯一入口（无重复新建/批量按钮、无分段 Tab 与状态下拉重复、无首列与操作列重复打开详情、无表单顶部返回与底部取消并存）。
5. **高密度表格列序与收起（当涉及表格时）**：
   - 列序遵循认知流：`（可选勾选/展开）→ 识别主体 → 类型/状态 → 核心指标/归属 → 弹性备注/时间 → 操作（固定最右）`；高频操作（2–4 个）单行外露，低频流转与置底红色高危删除收进「更多 ▾」分组菜单；单元格默认单行省略配悬浮全文（非表格场景按 C 端/移动端/看板形态自然布局，不强套表格）。
6. **业务说人话，技术归研发板块，严禁元指令污染交付物**：
   - 原型 UI 与 `产品文档` 说自然人话（专业角色保留通用业务术语），技术路径与枚举定义统一写进 `研发实现`。
   - **防污染红线**：严禁把 Agent 内部执行信息（Step 1 读取的本地文件列表、CDN/UMD 渲染模式说明、`node --check` 零死控件自检条款、`v1.1/v1.2` 改版过程日志）写进 `产品文档` 或 `研发实现` 正文！

详细规则见 [design-and-prd-rules.md](./references/design-and-prd-rules.md)、[html-prd-spec.md](./references/html-prd-spec.md) 与 [dev-spec-guide.md](./references/dev-spec-guide.md)。

---

## 工作流（5 步）

### Step 1：读取项目上下文与真实组件风格（Context & UI Discovery · 硬门禁）
按 [project-discovery.md](./references/project-discovery.md) 收敛读取范围（Monorepo 严禁全仓盲扫）。**UI 组件库与风格优先级：用户显式指定 / 输入文档声明的目标落地项目与组件库 > 当前项目源码自动识别**。
- **已有前端/全栈项目或跨项目迁移（强制源码精读，严禁仅 `ls` 目录就写原型）**：
  写 HTML 前必须实际读取目标落地项目的 **4 类真实源码**：① `package.json`（框架与 UI 组件库）；② 全局主题与 CSS 变量（`App.vue` / `theme.*` / `style.css`）；③ 布局外壳与可复用共享组件（`layouts/*`、`components/*`）；④ 至少 1–2 个既有代表性业务页面（提取真实的筛选卡片、按钮变体、表格边框/密度、Tag 与抽屉/弹窗范式）。跨项目迁移时，从源项目提取业务逻辑与既有接口契约，UI 严格对齐目标落地项目。
- **纯后端 / CLI / SDK 或 0→1 空项目**：纯后端提取真实 Schema/接口/枚举（无 GUI 需求则将画布设计为流程图与契约看板）；0→1 项目采用匹配的干净设计基线并在待确认项标明假设。
- *注意*：读取结论仅在聊天回复中简短告知用户，并将其中的源码参考锚点与组件映射归入 `#dev-markdown`，**严禁把“已读取文件清单/渲染策略”塞进 `#prd-markdown` 产品文档**。

### Step 2：分级需求核对（Adaptive Alignment）
- **输入已详尽明确**（如附带功能方案或清晰指令）：**不打断、不盘问**，仅对阻塞级矛盾做 1 次极简确认，其余细微未决项取合理默认值记入「待确认」，直接构建。
- **输入较模糊 / 存在高杠杆分叉**：先查代码消解已知事实（代码可查的严禁反问用户），每轮最多问 **1–3 个**核心决策点且必附**推荐选项**，消解歧义即止。

### Step 3：产品建模与工程映射（Modeling & Architecture）
- 规划页面信息架构（主视图、分层抽屉与独立弹窗栈）、终端视口（`desktop` 全宽 / `mobile` 390px 壳）与记录级仿真数据结构。
- 梳理 `产品文档` 的模块化业务结构（含复杂流程的业务规则表或 Mermaid 状态图），以及 `研发实现` 的参考源码路径、接口复用/改造边界与集中常量/枚举清单。

### Step 4：生成单文件三合一可交互 HTML
读取 [html-prd-spec.md](./references/html-prd-spec.md)、[dev-spec-guide.md](./references/dev-spec-guide.md) 与外壳骨架 [prd-shell.html](./templates/prd-shell.html)（模板仅提供无顶栏画布、可拖拽 `#qiFloatPill` 悬浮胶囊及双 Markdown 渲染/导出引擎，**严禁照抄模板的最小占位 UI**）：
1. **构建高保真交互原型（`#protoPane`）**：
   - **默认强制优先模式 A（真实 CDN 运行时）**：只要目标项目使用具备浏览器 UMD/ESM CDN 的 UI 组件库（如 Vue 3 + Naive UI / Element Plus / Ant Design Vue、React + Ant Design）和/或原子 CSS 引擎（如 Tailwind CSS 浏览器 CDN），且用户未显式要求离线/零外链，**必须**引入对应运行时 CDN 并注入项目真实主题 Token 渲染，**严禁**以“单文件自包含”“可能离线”或“UMD 接入麻烦”为由擅自降级为手写原生 DOM/CSS 皮肤（亦不得删除文档区 `marked`/`mermaid` CDN）；
   - **仅在硬前提满足时回落模式 B（1:1 Token + 组件级 CSS 复刻）**：目标组件体系本身无单文件浏览器运行时（如 shadcn/ui、纯自研组件、移动端小程序/原生端），或用户/环境明确要求离线/严格 CSP 零外链；
   - 确保抽屉层与二级/三级弹窗层独立挂载、每条记录子数据隔离、所有独立业务弹窗与示例文件体验入口完整闭环。
2. **编写原生 `产品文档`（`<script type="text/markdown" id="prd-markdown">`）**：
   - 按清晰业务模块撰写完整产品功能方案（Mermaid 节点含特殊字符须加双引号；代码块若含结束脚本标签须转义为 `<\/script>`）。
3. **编写原生 `研发实现`（`<script type="text/markdown" id="dev-markdown">`）**：
   - 高密度沉淀参考代码路径、目标落盘清单、接口契约与新增/改造接口标记、组件映射、**集中常量/枚举收口定义（严禁散落魔法数字）**与关键边界测试矩阵，不重复抄写产品描述。

### Step 5：交付前强制自检（Self-Check）
- [ ] 是否**只产出了一个自包含 `.html` 文件**，默认全屏展示纯净业务原型（无假顶栏、无 `stateSwitcher` 状态下拉框、无 `viewSwitcher` 切片下拉），角落悬浮胶囊可拖拽且能正常切换 `产品文档` / `研发实现` 并一键复制与导出 `.md`？
- [ ] *（已有前端项目 / 指定组件库）* 是否真实读取了目标项目 4 类源码并高保真还原了目标组件库与主题细节？**当目标栈具备浏览器 CDN 运行时（如 Vue 3 + Naive UI / Element Plus / AntD 及配套 Tailwind CSS）且用户未要求离线时，`<head>` 是否真实引入并挂载了对应运行时 CDN（而非擅自降级为手写原生 CSS/DOM 皮肤）？**
- [ ] **弹层与交互完整性审计**：① 提取内联 JS 脚本（排除 `type="text/markdown"`）执行 `node --check` 零语法错误；② 抽屉层与二级确认/选择弹窗层状态彻底分离（打开子弹窗不会顶掉底层抽屉）；③ 方案中的独立弹窗（如差异对比、范围设置、高危确认、草稿撤销、合并单元格子表）均逐一独立做实，未合并糊弄，未借口“等后端接口”把核心目标交互置灰阉割；④ 筛选、重置、分页与增删改查草稿隔离全部真实生效？
- [ ] **双文档纯净与编码规范审计**：① `#prd-markdown` 按业务模块自然叙事（无 `REQ-XX` 碎片卡片、无代码黑话）；② `#dev-markdown` 准确收录了所有参考源码路径、接口契约/改造诉求与枚举常量收口规范，且未重抄产品文案；③ 两份文档均**零 Skill 元指令、零读文件日志、零历史修订补丁痕迹**？

---

## 多轮打磨与增量迭代规范

当用户在后续对话中继续调整交互细节，或顺手补充研发参考路径、接口契约与实现约束时：
1. **三处精准归位同步**：
   - 界面布局、交互流程或状态变更 → 同步更新 **交互原型** 与 **`#prd-markdown`（产品文档）**；
   - 用户提及的参考源码路径、复用组件、接口地址、字段核对结论、后端改造诉求或枚举约束 → 同步写入 **`#dev-markdown`（研发实现）**（若同时影响界面表现，一并更新交互原型）。
2. **始终保持干净终态**：每次修改直接将文件内容更新为自洽、完整的最新终稿，**严禁在文档中残留旧版废弃设计或追加 `v1.1 修改了某某` 等过程补丁说明**。
