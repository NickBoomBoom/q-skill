# q-skill

个人 Antigravity Agent Skills 集合仓库，统一维护、版本管理与跨设备同步常用工作流 Skill。

## 目录结构

```text
q-skill/
├── README.md
└── skills/
    └── q-idea/
        ├── SKILL.md
        ├── references/
        └── templates/
```

所有 Skill 统一放在 `skills/<skill-name>/SKILL.md` 下，方便 Antigravity 通过全局 `skills.json` 自动扫描一层目录加载，也兼容后续直接打包为插件（Plugin）。

## 已收录 Skills

| 唤起名 | 目录 | 说明 |
| :--- | :--- | :--- |
| **`q-idea`** | [`skills/q-idea/`](./skills/q-idea/SKILL.md) | 读取现有项目的设计规范、UI 范式、数据模型与业务逻辑进行产品设计，最终输出**分栏式可交互 HTML PRD**（左侧结构化 PRD + 业务规则表 + Mermaid 状态机，右侧实时可点击原型，支持 `REQ-XX` / `BR-XX` 双向联动高亮、多视图/多状态/手机视口切换）。 |

## 导入到 Antigravity 全局

### 方式一：通过 `~/.gemini/config/skills.json` 引用（推荐）

无需复制文件；后续新增 Skill 或 `git pull` 更新后，全局自动生效。

1. 克隆仓库到本地（例如 `~/Documents/code/github/q-skill`）：

   ```bash
   git clone https://github.com/NickBoomBoom/q-skill.git ~/Documents/code/github/q-skill
   ```

2. 在 `~/.gemini/config/skills.json` 中注册 `skills/` 目录：

   ```json
   {
     "entries": [
       {
         "path": "~/Documents/code/github/q-skill/skills"
       }
     ]
   }
   ```

   如需按需启用或排除某个 Skill，可配合 `include_only` / `exclude`（按目录名精确匹配）：

   ```json
   {
     "entries": [
       {
         "path": "~/Documents/code/github/q-skill/skills",
         "exclude": ["experimental-skill"]
       }
     ]
   }
   ```

### 方式二：软链接单个 Skill 到 `~/.gemini/config/skills/`

如果你只想把仓库里的某一个 Skill 软链到默认全局发现目录：

```bash
mkdir -p ~/.gemini/config/skills
ln -s ~/Documents/code/github/q-skill/skills/q-idea ~/.gemini/config/skills/q-idea
```

### 方式三：升级为 Plugin（适合未来搭配 Rules / Hooks / MCP 一起分发）

后续如果希望把本仓库作为一个整体插件开启/关闭，只需在仓库根目录增加一个 `plugin.json`：

```json
{
  "name": "q-skill",
  "repository": "https://github.com/NickBoomBoom/q-skill"
}
```

然后在 `~/.gemini/config/plugins.json` 中将仓库所在父目录或仓库路径按插件规范注册即可。

## 使用方式

导入全局后，在任意项目的对话中直接提及 Skill 名称即可唤起，例如：

> 使用 `q-idea`，基于当前项目设计一个审批流配置页面，输出可交互 HTML PRD。

## 新增 Skill 约定

1. 在 `skills/` 下新建 `<skill-name>/` 目录（小写字母 + 连字符）。
2. 编写 `SKILL.md`，在 YAML frontmatter 中声明 `name` 与清晰的触发 `description`。
3. 长规范拆入 `references/`，模板放入 `templates/`，辅助脚本放入 `scripts/`。
4. 更新本 `README.md` 的「已收录 Skills」表格后提交推送。
