# 分栏式可交互 HTML PRD 规范（布局方案 A）

本规范定义生成的 HTML PRD 的布局结构、隐藏视图自动展开联动、标注安全规则、运行环境（CDN vs 内置预览 CSP）与防截断策略。

## 1. 整体架构（分栏式文档 + 多视图实时原型）

```text
┌───────────────────────────────────────────────────────────────────────────────┐
│ 顶栏：需求标题 / 版本 | [分栏|仅原型|仅文档] | [标注模式] | 状态切换 | [桌面|手机] │
├───────────────────────────┬───────────────────────────────────────────────────┤
│ 左侧：结构化 PRD 文档      │ 右侧：可点击实时原型                               │
│ (默认 40%，可拖拽并记忆宽度)│ (支持顶部页面/子视图 Tab + 桌面宽屏 / 375px 手机视口)│
│                           │                                                   │
│ 01 背景与目标              │  ┌─ 子视图切换：[列表页] [新建表单] ─────────────┐ │
│ 02 核心需求 (REQ-XX 可点)  │  │ 真实感界面（对齐、单行表格、清晰表单、抽屉详情）│ │
│ 03 业务规则表 (BR-XX 可点) │  │ 所有 data-req 元素可高亮、可交互、可反向溯源    │ │
│ 04 状态流转图 (Mermaid)    │  └───────────────────────────────────────────────┘ │
│ 05 本次不做 & 待确认       │  [底部浮动规则卡：编号 + 规则标题 + 业务与验收说明] │
└───────────────────────────┴───────────────────────────────────────────────────┘
```

## 2. 运行载体与外部 CDN / CSP 边界

### 2.1 默认模式：独立 `.html` 文件（系统浏览器打开）
允许引入外部 CDN：
- Tailwind CSS：`https://cdn.tailwindcss.com`
- Lucide Icons：`https://unpkg.com/lucide@latest`
- Mermaid.js：`https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.min.js`

**容错要求（必做）**：
1. `<style>` 中保留基础字体、背景色与 `.hidden { display: none; }` 等最小兜底样式。
2. `lucide.createIcons()` 与 `mermaid.initialize(...)` 必须放在 `try { ... } catch (e) {}` 中且置于核心业务交互绑定**之后**，确保在严格内网或个别 CDN 超时时，表格渲染、状态切换和 `REQ-XX` 联动依然 100% 可用。

### 2.2 内置预览模式（仅当用户要求在 Antigravity 聊天/侧边栏内嵌渲染时）
Antigravity 内置沙箱的 CSP 会拦截第三方 CDN，此时必须切换为：
- Tailwind 改用唯一放行地址：`https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js`
- 图标与状态机改用**内联 SVG**，不引入 `unpkg` 与 `jsdelivr` 脚本。

## 3. 双向联动与隐藏容器自动展开协议

### 3.1 左 → 右（含隐藏抽屉/子页面/窄屏自动穿透）
左侧每条需求或业务规则卡片通过 `data-req-link="REQ-01"` 绑定，并可按需声明上下文属性（也可写在 JS 的 `REQ_META` 字典中）：
- `data-target-view="form"`：目标元素在哪个子页面/视图（如列表视图 `list` vs 新建表单视图 `form`）。
- `data-target-state="empty"`：目标元素属于哪个状态（`default` / `empty` / `loading` / `error`）。
- `data-target-drawer="CG-20261228-09"`（或弹窗 ID）：目标元素藏在哪个抽屉或弹窗中。

**点击左侧条目时的标准执行顺序**：
1. 若当前处于桌面端「仅文档」模式，自动切回「分栏」；若当前处于窄屏（`< 1024px`）「PRD 文档」Tab，自动切到「可交互原型」Tab。
2. 根据 `targetView`、`targetState`、`targetDrawer` 自动切换子视图、状态并展开对应抽屉/弹窗。
3. 在 `requestAnimationFrame` 后查找所有匹配 `data-req`（支持逗号分隔如 `data-req="REQ-03,BR-02"`）的可见元素，添加 `.req-highlight` 并 `scrollIntoView({ behavior: 'smooth', block: 'center' })`。
4. 弹出规则说明卡片。

### 3.2 右 → 左（标注模式反向定位）
- 开启「标注模式」后，点击右侧任意带 `data-req` 的元素，拦截默认业务点击事件（capture 阶段），若当前是「仅原型」或窄屏原型 Tab，自动展示左侧文档（或同步激活左侧卡片）并弹出规则气泡。

## 4. 标注角标与高亮防裁切规范

为了防止 CSS `::after` 伪元素失效或被 `overflow-hidden` 裁切：
1. **禁止在无伪元素标签与表格行上直接打 `data-req`**：不要把 `data-req` 直接写在 `<input>`、`<select>`、`<textarea>`、`<img>` 或 `<tr>` 上；应写在它们的外层 `<div>` / `<label>` / `<button>` / `<td>` 内部容器上。
2. **使用内嵌描边代替外扩 `outline-offset`**：`.req-highlight` 与 `.annotate-mode [data-req]` 优先使用 `box-shadow: inset 0 0 0 2px ...`，即使元素紧贴 `overflow-hidden` 或滚动表格边缘，高亮框也绝不会被裁掉一半。
3. **角标内贴右上角**：标注模式的编号角标定位在容器**内部右上角**（`top: 2px; right: 2px;`），避免负边距溢出父级 `overflow-hidden`。

## 5. 分栏宽度记忆与响应式无冲突规范

- 拖拽分隔条改变左侧宽度时，将百分比存入 `savedSplitWidth`（默认 `40%`）。
- 从「仅文档（100%）」切回「分栏」时，**必须恢复 `savedSplitWidth`**，禁止遗留 `width: 100%` 导致右侧原型宽度被挤成 `0`。
- 使用统一的 `applyLayout()` 根据 `window.innerWidth >= 1024` 分别接管桌面布局（`split / proto / doc`）和窄屏 Tab（`doc / proto`），监听 `resize` 自动平滑衔接，不混用互相冲突的 Tailwind `hidden` 与残留内联 `display`。

## 6. 规模控制（防单文件截断）

- 表格行、筛选项、详情键值一律使用 JS 数组 + 模板字符串渲染，禁止手写几十行重复 `<tr>`。
- 单个 HTML PRD 聚焦本次需求的核心闭环（建议总行数控制在 450–850 行以内）；若涉及超大型多模块改版，先产出总览导航 + 核心模块，再按模块分文件输出。
