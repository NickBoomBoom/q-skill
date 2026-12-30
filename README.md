# q-skill

跨 Agent 通用的个人 Skills 集合仓库，遵循开放的 **Agent Skills (`SKILL.md`)** 标准，一次编写即可全局导入并被 **Antigravity、Claude Code、Codex CLI、Cursor、Gemini CLI、OpenCode** 等主流 AI 编程工具共同识别和使用。

## 目录结构

```text
q-skill/
├── README.md
├── install.sh              # 一键软链接同步到本机所有已安装 Agent 全局目录
└── skills/
    ├── q-commit/
    │   ├── SKILL.md
    │   └── references/
    └── q-idea/
        ├── SKILL.md
        ├── references/
        └── templates/
```

所有 Skill 统一存放在 `skills/<skill-name>/SKILL.md` 下，开箱兼容 `npx skills` CLI、跨 Agent 软链接以及 Antigravity `skills.json` / Plugin 规范。

## 已收录 Skills

| 唤起名 | 目录 | 说明 |
| :--- | :--- | :--- |
| **`q-commit`** | [`skills/q-commit/`](./skills/q-commit/SKILL.md) | **显式点名唤起**（或由仓库 `AGENTS.md` 指定）。提交前聚焦审阅 Git 变更（排查 bug、回归、边界风险与敏感信息泄露），遇到 `P0`/`P1` 风险时暂停并给出修复计划；确认后按独立功能/意图以安全粒度拆分变更，自动跟随仓库规范或 `git log` 语言生成符合 **Conventional Commits 1.0.0** 的提交（亦支持仅审阅或仅拟定提交草案）。 |
| **`q-idea`** | [`skills/q-idea/`](./skills/q-idea/SKILL.md) | **显式点名唤起**。读取现有项目的设计规范、UI 组件范式、数据模型与业务逻辑，**只产出一个自包含的三合一 `.html` 文件**：① **100% 纯净全屏交互 Demo**（无假顶栏与多余状态切换器，仅配角落可拖拽半透明悬浮胶囊；支持桌面全宽、移动端手机壳或纯后端流程图/契约看板，抽屉与二级弹窗分层独立、目标态交互完整闭环）；② **产品文档页签**（底层原生 Markdown，按业务模块自然撰写，支持一键复制与导出 `*-prd.md`）；③ **研发实现页签**（独立工程板块，沉淀参考源码路径、目标落盘锚点、接口契约/改造诉求、组件映射与枚举常量收口规范，支持一键复制与导出 `*-dev.md`）。 |

## 导入到全局（所有 Agent 通用）

### 方式一：使用 `npx skills` 一键安装（推荐，跨设备/开箱即用）

通过开放的 Agent Skills CLI 直接从 GitHub 全局安装到本机所有已安装的 Agent（Antigravity、Claude Code、Codex、Cursor 等）：

```bash
# 安装本仓库全部 Skill 到全局（所有 Agent）
npx skills add NickBoomBoom/q-skill --all -g

# 或只安装指定 Skill（例如 q-idea）
npx skills add NickBoomBoom/q-skill --skill q-idea -g
```

### 方式二：本地仓库 + `./install.sh` 软链接同步（推荐日常自用维护）

适合你自己持续迭代仓库的场景：修改 `SKILL.md` 或执行 `git pull` 后，**所有 Agent 实时同步生效**，无需重复拷贝或重新安装。

```bash
git clone https://github.com/NickBoomBoom/q-skill.git ~/Documents/code/github/q-skill
cd ~/Documents/code/github/q-skill
chmod +x install.sh
./install.sh
```

`install.sh` 会自动将 `skills/` 下每个包含 `SKILL.md` 的目录软链接到以下全局目录：

| 全局目录 | 适用 Agent | 行为 |
| :--- | :--- | :--- |
| `~/.agents/skills/` | 通用开放标准（Antigravity / Cursor / Gemini CLI / OpenCode 等） | 始终自动创建并链接 |
| `~/.claude/skills/` | Claude Code | 检测到 `~/.claude` 时自动链接 |
| `~/.codex/skills/` | OpenAI Codex CLI | 检测到 `~/.codex` 时自动链接 |
| `~/.cursor/skills/` | Cursor | 检测到 `~/.cursor` 时自动链接 |
| `~/.gemini/config/skills/` | Antigravity | 检测到 `~/.gemini/config` 时自动链接 |

常用参数：
- `./install.sh --all`：无论对应 Agent 是否已安装，全部创建并链接。
- `./install.sh --uninstall`：安全移除本仓库创建的软链接（不影响其他已有 Skill）。
- 后续在本仓库 `skills/` 下新增 Skill 后，重新执行一次 `./install.sh` 即可同步给所有 Agent。

### 方式三：Antigravity 专属声明式配置（可选）

如果你只希望在 Antigravity 中零软链接动态加载整个目录（支持 `include_only` / `exclude` 过滤），可在 `~/.gemini/config/skills.json` 中配置：

```json
{
  "entries": [
    {
      "path": "~/Documents/code/github/q-skill/skills"
    }
  ]
}
```

## 使用方式

导入全局后，所有 Skill 默认**仅在显式点名时激活**（避免在普通编码或日常提交对话中误触发）；激活后的同一会话后续多轮迭代会自动延续该 Skill 的约束。例如：

> 使用 `q-idea`，基于当前项目设计一个审批流配置页面，产出可交互 Demo 与产品/研发文档。

## 新增 Skill 约定

1. 在 `skills/` 下新建 `<skill-name>/` 目录（小写字母 + 连字符）。
2. 编写 `SKILL.md`，在 YAML frontmatter 中声明 `name` 与清晰的触发 `description`（避免绑定某个特定 Agent 的私有语法，保证跨 Agent 通用）。
3. 长规范拆入 `references/`，模板放入 `templates/`，辅助脚本放入 `scripts/`。
4. 更新本 `README.md` 的「已收录 Skills」表格，执行 `./install.sh` 同步本机后提交推送。
