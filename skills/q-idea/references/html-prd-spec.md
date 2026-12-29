# 分栏式可交互 HTML PRD 规范（布局方案 A）

本规范定义生成的 HTML PRD 的布局结构、隐藏视图自动展开联动、标注安全规则、运行环境（CDN vs 内置预览 CSP）与防截断策略。

## 1. 整体架构（分栏式文档 + 多视图实时原型 / 无 GUI 契约看板）

- **有 GUI 需求（Web / 移动端 / 桌面应用等）**：右侧为可点击实时 UI 原型，支持多子视图、状态切换与桌面/手机视口预览。
- **无 GUI 需求（纯后端服务 / 异步任务 / CLI / SDK 等）**：按需将右侧降级为**纯流程图 / 时序链路 / 状态机 / 接口与数据契约交互看板**（例如 Tab 切换「核心流程 & 时序」「接口/命令契约」「数据结构 & 错误码」），各节点或契约卡片同样标记 `data-req="REQ-XX"` 实现左右双向高亮联动，严禁为凑原型而捏造虚假的管理后台页面。

```text
┌───────────────────────────────────────────────────────────────────────────────┐
│ 顶栏：需求标题 / 版本 | [分栏|仅原型|仅文档] | [标注模式] | 状态切换 | [桌面|手机] │
├───────────────────────────┬───────────────────────────────────────────────────┤
│ 左侧：结构化 PRD 文档      │ 右侧：实时 UI 原型（或无 GUI 流程图 / 契约看板）   │
│ (默认 40%，可拖拽并记忆宽度)│ (支持顶部子视图 Tab + 按需桌面宽屏 / 375px 手机视口)│
│                           │                                                   │
│ 01 背景与目标              │  ┌─ 子视图切换：[列表页/主流程] [表单/契约明细] ─┐ │
│ 02 核心需求 (REQ-XX 可点)  │  │ 真实感界面 或 流程/契约卡片                   │ │
│ 03 业务规则表 (BR-XX 可点) │  │ 所有 data-req 元素可高亮、可交互、可反向溯源    │ │
│ 04 状态流转图 (Mermaid)    │  └───────────────────────────────────────────────┘ │
│ 05 本次不做 & 待确认       │  [底部浮动规则卡：置于 <main> 层级，跨窄屏 Tab 可见]│
└───────────────────────────┴───────────────────────────────────────────────────┘
```

## 2. 目标项目组件与视觉风格高保真还原（严禁套用纯原生 HTML 默认皮）

> **核心红线**：`templates/prd-shell.html` 右侧的 HTML 仅用于演示分栏联动协议！当目标项目是**已有前端/全栈项目**或**用户显式指定了目标 UI 组件库（含跨项目重构场景）**时，右侧 `#protoPane` 画布**必须还原目标组件库与目标项目真实的布局外壳、主题 Token 与 UI 组件形态**，绝不能只改一个主题色而产出粗糙的浏览器原生控件或照搬模板的 `slate` 圆角窄卡片。

按 **「用户显式指定的组件库 / 目标落地项目 > 当前项目自动识别」** 确定目标技术栈后，结合当前运行环境选用以下两种高保真还原模式之一：

### 2.1 模式 A：挂载目标项目真实的 UI 组件库 CDN 运行时（常规浏览器环境首选）
当目标项目使用的 UI 组件库提供成熟的浏览器 UMD 构建包（无需本地打包即可在独立 `.html` 中运行）时，**直接在 `#protoCanvas` 内挂载对应框架与组件库渲染真实组件**：

| 目标项目技术栈 | 独立 `.html` 推荐引入的组件库 CDN（示例） | 主题与项目风格对齐要点 |
| :--- | :--- | :--- |
| **Vue 3 + Naive UI** | `https://unpkg.com/vue@3/dist/vue.global.prod.js`<br>`https://unpkg.com/naive-ui/dist/index.prod.js` | 用 `<n-config-provider :theme-overrides="projectThemeOverrides">` 包裹右侧画布，原样传入从项目 `theme.ts` / `App.vue` 读取的圆角、色值覆盖，并使用真实的 `n-tabs`、`n-data-table`（对齐 `size/bordered/striped`）、`n-button`（对齐 `secondary/text` 变体）、`n-tag`、`n-drawer`、`n-modal`、`n-popover`、`n-cascader` 等组件 |
| **Vue 3 + Element Plus** | `https://unpkg.com/vue@3/dist/vue.global.prod.js`<br>`https://unpkg.com/element-plus/dist/index.css`<br>`https://unpkg.com/element-plus/dist/index.full.min.js` | 覆盖 `:root` 中的 `--el-color-primary`、`--el-border-radius-base` 等项目自定义变量，真实渲染 `el-tabs`、`el-table`、`el-drawer`、`el-tag`、`el-button` |
| **Vue 3 + Ant Design Vue** | `vue@3` + `dayjs` + `ant-design-vue/dist/reset.css` + `ant-design-vue/dist/antd.min.js` | 通过 `<a-config-provider :theme="{ token: ... }">` 注入项目真实 Token |
| **React + Ant Design** | `react@18` + `react-dom@18` + `dayjs` + `antd/dist/antd.min.js`（配合轻量 `htm` 或 Babel standalone） | 通过 `<ConfigProvider theme={{ token: ... }}>` 注入项目真实 Token 与 `size` 密度 |

**挂载真实组件库的 3 条关键护栏（必做）**：
1. **弹层/抽屉限制在右侧原型容器内（防遮挡左侧 PRD）**：UI 库的 Drawer / Modal 默认会 `Teleport` / `Portal` 到 `document.body` 全屏铺开，遮住左侧 PRD 文档！必须将其挂载点指向右侧画布容器（例如 Naive UI `<n-drawer to="#protoCanvas" :trap-focus="false">`，Element Plus `:append-to="'#protoCanvas'"`，AntD `getContainer={() => document.getElementById('protoCanvas')}`），并为 `#protoCanvas` 保持 `position: relative; overflow: hidden;`。
2. **`data-req` 标注包裹**：在组件根节点或外层语义容器 `<div data-req="REQ-XX">` 上标注需求编号（避免打在组件内部被吞掉属性的子节点上）。
3. **脚本容错与联动兼容**：左侧 PRD 外壳与联动引擎（分栏拖拽、窄屏 Tab）保持独立原生 JS 运行；右侧 Vue/React 实例挂载放在 `try/catch` 内，对外暴露 `window.__PROTO_API__ = { switchView, switchState, openDrawer }` 供左侧 `focusReq()` 调用，并在状态变更后等待 `nextTick` + 双帧 `requestAnimationFrame` 再执行高亮滚动。

### 2.2 模式 B：1:1 项目 CSS 变量 + 组件级样式层复刻（Component Skin）
当目标项目使用的是无单文件 UMD 包的体系（如 **React + shadcn/ui / Radix UI**、**纯 Tailwind CSS v3/v4 自研组件**、**移动端 App / 小程序**），或运行在**离线内网 / 严格 CSP 沙箱**时：
1. **原样拷贝项目 CSS Token**：将项目 `style.css` / `@theme` / `tailwind.config.*` 中的真实变量（如 `--color-page`、`--color-surface`、`--color-muted`、`--color-primary`、`--color-primary-soft`、圆角、字体与边框色）直接写入 `<style>`（若项目支持亮暗主题，可在原型中同步还原）。
2. **还原真实应用外壳与容器密度**：参照项目 `layouts/` 与既有业务页源码还原侧边导航栏（或工作台顶栏）与满宽业务画布（如 `h-full px-4 pt-3 pb-2`），**禁止无故套用 `prd-shell.html` 示例中的 `max-w-5xl rounded-xl` 居中窄卡片外壳**。
3. **编写项目专属组件变体 CSS（Component Skin）**：对照既有业务页源码，精确还原项目的按钮体系（如实心 `primary` vs 12% 透明浅底无边框 `secondary` vs 纯文字 `text`）、紧凑带边框斑马纹表格、微圆角矩形 Tag、筛选浅底卡片、抽屉与弹窗结构，严禁使用简陋粗糙的浏览器默认原生样式。

### 2.3 外部脚本容错与多语言要求（通用必做）
1. `<style>` 中必须保留基础字体、背景色、`.hidden { display: none !important; }`、`.select-none` 以及顶栏/主体分栏 `flex`、抽屉与气泡浮层定位等**最小骨架兜底样式**。
2. `lucide.createIcons()`、`mermaid.initialize(...)` 及第三方 UI 库初始化必须放在 `try { ... } catch (e) {}` 中，确保个别 CDN 慢加载时核心布局与 PRD 审阅不崩溃。
3. 非中文项目生成 HTML 时，同步将 `<html lang="...">` 及顶栏外壳控件文案替换为目标项目语言。

### 2.4 Mermaid 渲染可见性边界
- Mermaid 状态图/流程图必须放置在**初始可见**的左侧 PRD 文档流中，禁止放入默认隐藏的 Tab 或折叠 `<details>` 内（`display: none` 下 Mermaid 计算的 SVG 宽高可能为 0 导致空白）。

## 3. 双向联动与隐藏容器自动展开协议

### 3.1 左 → 右（含隐藏抽屉/子页面/窄屏自动穿透）
左侧每条需求或业务规则卡片通过 `data-req-link="REQ-01"` 绑定，并可按需声明上下文属性（也可写在 JS 的 `REQ_META` 字典中）：
- `data-target-view="form"`：目标元素在哪个子页面/视图（如列表视图 `list` vs 新建表单视图 `form`）。
- `data-target-state="empty"`：目标元素属于哪个状态（`default` / `empty` / `loading` / `error`）。
- `data-target-drawer="CG-20261228-09"`（或弹窗 ID）：目标元素藏在哪个抽屉或弹窗中。

**点击左侧条目时的标准执行顺序**：
1. 若当前处于桌面端「仅文档」模式，自动切回「分栏」；若当前处于窄屏（`< 1024px`）「PRD 文档」Tab，自动切到「可交互原型」Tab。
2. 根据 `targetView`、`targetState`、`targetDrawer` 自动切换子视图、状态并展开对应抽屉/弹窗。
3. 在 `requestAnimationFrame` 后查找所有匹配 `data-req`（支持逗号分隔如 `data-req="REQ-03,BR-02"`）的可见元素（使用 `el.getClientRects().length > 0` 判断可见性，同时兼容普通元素、`position: absolute` 与 `position: fixed` 弹窗），添加 `.req-highlight` 并 `scrollIntoView({ behavior: 'smooth', block: 'center' })`。
4. 弹出规则说明卡片；重置筛选条件时须同步更新筛选按钮的激活视觉态。

### 3.2 右 → 左（标注模式反向定位）
- `#reqPopover` 置于 `<main>` 容器层级（而非嵌在 `#protoPane` 内部），确保桌面与窄屏切换时均不被误隐藏。
- 开启「标注模式」后，点击右侧任意带 `data-req` 的元素，拦截默认业务点击事件（capture 阶段）：桌面端若处于「仅原型」模式则自动切回「分栏」并滚动高亮左侧对应条目；窄屏下同步激活左侧条目并弹出规则气泡（气泡内支持一键切到「PRD 文档」Tab 查看完整上下文）。

## 4. 标注角标与高亮防裁切规范

为了防止 CSS `::after` 伪元素失效或被 `overflow-hidden` 裁切：
1. **禁止在无伪元素标签与表格行上直接打 `data-req`**：不要把 `data-req` 直接写在 `<input>`、`<select>`、`<textarea>`、`<img>` 或 `<tr>` 上；应写在它们的外层 `<div>` / `<label>` / `<button>` / `<td>` 内部容器上。
2. **使用内嵌描边代替外扩 `outline-offset`**：`.req-highlight` 与 `.annotate-mode [data-req]` 优先使用 `box-shadow: inset 0 0 0 2px ...`，即使元素紧贴 `overflow-hidden` 或滚动表格边缘，高亮框也绝不会被裁掉一半。
3. **角标内贴右上角**：标注模式的编号角标定位在容器**内部右上角**（`top: 2px; right: 2px;`），避免负边距溢出父级 `overflow-hidden`。

## 5. 分栏宽度记忆、手机视口模拟与响应式无冲突规范

- 拖拽分隔条改变左侧宽度时，将百分比存入 `savedSplitWidth`（默认 `40%`），并在拖拽过程中禁用页面文本选中（`select-none`），防止拖出蓝色选区。
- 从「仅文档（100%）」切回「分栏」时，**必须恢复 `savedSplitWidth`**，禁止遗留 `width: 100%` 导致右侧原型宽度被挤成 `0`。
- 使用统一的 `applyLayout()` 根据 `window.innerWidth >= 1024` 分别接管桌面布局（`split / proto / doc`）和窄屏 Tab（`doc / proto`），监听 `resize` 自动平滑衔接，不混用互相冲突的 Tailwind `hidden` 与残留内联 `display`。
- **手机视口模拟防挤压**：桌面宽屏下切到「手机（375px）」视口时，浏览器 `sm:` 媒体查询仍按桌面宽度生效，因此须在 `.viewport-mobile` 下强制单列或使用 CSS 容器查询，避免双列表单/搜索栏在 375px 内被挤变形。
- **动态渲染防注入**：用户表单提交或动态拼装 `innerHTML` 时，所有文本与属性插值必须经过 `escapeHtml` 转义，防止引号或尖括号破坏 DOM。

## 6. 规模控制（防单文件截断）

- 表格行、筛选项、详情键值一律使用 JS 数组 + 模板字符串渲染，禁止手写大量重复静态 `<tr>` 或卡片节点。
- 单个 HTML PRD 聚焦本次需求的核心闭环；若涉及超大型跨模块改版，先产出总览导航 + 核心模块，再按模块分文件输出，避免单文件过长导致输出截断。
