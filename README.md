# 🏛️ MemPalace WorkBuddy Skill

> 将 [MemPalace](https://github.com/mempalace/mempalace) 本地 AI 记忆系统无缝集成到 WorkBuddy 中。

## 功能

一键将 MemPalace 安装为 WorkBuddy 技能 + MCP 服务器，让你和 WorkBuddy 的**所有对话历史都能被语义检索**：

- ✅ **语义搜索**：用自然语言搜索之前的对话，召回率 96.6%+
- ✅ **自动存档**：每次会话结束后自动采集内容到记忆库
- ✅ **跨会话唤醒**：新会话自动加载历史上下文
- ✅ **分层索引**：Wing → Room → Drawer 三级结构，搜得快且准
- ✅ **零 API Key**：完全本地运行，数据不离本机

## 快速安装

### 1. 安装 MemPalace

```bash
pip install mempalace
```

### 2. 初始化 Palace

在 WorkBuddy 项目目录中：

```bash
cd <你的项目目录>
python -m mempalace init . --yes
python -m mempalace mine .
```

### 3. 配置 MCP 服务器

编辑 `~/.workbuddy/mcp.json`：

```json
{
  "mcpServers": {
    "mempalace": {
      "command": "python",
      "args": ["-m", "mempalace.mcp_server"]
    }
  }
}
```

保存后，WorkBuddy 自动连接 MemPalace MCP 服务器。

### 4. 安装 Skill

将本项目中的 `SKILL.md` 和 `_meta.json` 复制到：

- **用户级**：`~/.workbuddy/skills/mempalace/`
- **项目级**：`<项目目录>/.workbuddy/skills/mempalace/`

## 核心命令

| 命令 | 功能 | 使用场景 |
|------|------|---------|
| `mempalace init <dir> --yes` | 初始化 Palace | 每个项目做一次 |
| `mempalace mine <dir>` | 采集内容 | 每次会话结束存档 |
| `mempalace search "关键词"` | 语义搜索 | "之前说过 XXX？" |
| `mempalace wake-up` | 唤醒上下文 | 新会话加载背景 |
| `mempalace status` | 查看统计 | 了解已索引的内容量 |

## 项目结构

```
mempalace-workbuddy-skill/
├── SKILL.md          # WorkBuddy 技能指令文件
├── _meta.json        # 技能元数据
├── README.md         # 本文件
├── install.bat       # Windows 一键安装脚本
└── .gitignore
```

## 工作原理

```
WorkBuddy ──MCP──→ MemPalace (mcp_server.py)
  │                      │
  │                      ├── ChromaDB (向量存储)
  │                      ├── SQLite (知识图谱)
  │                      └── 文件系统 (原始内容)
  │
  └── Skills ──→ SKILL.md 指令自动调用 mine/search/wake-up
```

## 许可证

MIT
