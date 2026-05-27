---
name: mempalace
version: 2.0.0
author: tao544611-coder
license: MIT
description: |
  MemPalace — 本地 AI 记忆系统。支持语义搜索对话历史、自动采集项目文件、
  跨会话上下文唤醒、知识图谱实体追踪、AAAK 压缩日记。
  安装后自动配置为 WorkBuddy MCP 服务器，提供 29 个 MCP 工具。
  触发条件：用户提到"记忆"、"记忆搜索"、"之前说过"、"我记得"、"帮我回忆"、
  "搜索对话"、"唤醒上下文"、"mine"、"mempalace" 等记忆相关意图。
metadata:
  clawdbot:
    emoji: "🏛️"
    requires:
      bins: ["python"]
    install:
      - id: pip
        kind: pip
        package: mempalace
        label: Install mempalace (pip)
---

# MemPalace — 本地 AI 记忆系统（v2 深度集成版）

> 本地优先、开源免费、无需 API Key。语义搜索召回率 96.6%+。
> 当前集成深度：每日定时采集 + 知识图谱 + AAAK 日记 + 混合唤醒

## Palace 结构（当前项目：Claw）

```
Wing: claw
  ├── Room: skills        — Skill 定义、自动化脚本
  ├── Room: product_data  — 亚马逊产品数据（采样清单、成本分析、ASIN）
  ├── Room: docs          — 项目文档（公众号优化方案、架构方案、调研）
  ├── Room: output        — 生成输出（公众号文章、封面图、HTML）
  └── Room: general       — 其他文件
```

## 核心命令

所有命令通过 `python -m mempalace <command>` 执行。

### 采集内容（Mine）

```bash
# 采集当前项目全部文件（增量，自动按房间分类）
python -m mempalace mine .

# 限定目录采集
python -m mempalace mine ./产品数据/
python -m mempalace mine ./docs/
python -m mempalace mine ./output/
```

### 语义搜索（Search）

```bash
# 全局搜索
python -m mempalace search "关键词"

# 限定房间搜索（更精准）
python -m mempalace search "关键词" --room product_data
python -m mempalace search "关键词" --room docs
```

### 状态查看

```bash
python -m mempalace status
```

---

## 🔥 深度集成：4 大核心机制

### 机制一：混合唤醒策略（每次会话自动执行）

> **原则：自动注入 L0（轻量项目概要），深度信息按需搜索**

会话开始时，自动执行：

```bash
# 步骤 1：加载 L0+L1 唤醒上下文（~170 tokens）
python -m mempalace wake-up --wing claw

# 步骤 2：将结果注入会话上下文的开头
# →  得到项目的关键事实索引
```

会话进行中，当用户问到具体细节时，按需搜索：

```bash
# 用户问产品数据 → 限定 room 搜索
python -m mempalace search "搜索词" --room product_data

# 用户问历史分析 → 全局搜索
python -m mempalace search "搜索词"
```

**判断优先级：**
1. 用户明确提到记忆 → 立刻搜索
2. 话题涉及已存档的工作产出（产品数据、公众号文章等）→ 主动搜索
3. 一般闲聊 → 不搜索，避免 token 浪费

---

### 机制二：AAAK 日记（每次实质性工作结束时写入）

每当完成实质性工作（8+ 工具调用、完成分析/生成、修复 Bug、决策记录），写入一篇 AAAK 日记。

通过 **MCP 工具**写入（无需 CLI）：

```
调用 mempalace_diary_write，参数：
  agent_name: "WHY"
  content: 用 AAAK 格式压缩的当日工作摘要
  wing: "claw" （可选）
```

**AAAK 格式模板：**

```
SESSION:YYYY-MM-DD|完成了什么工作|关键发现/决策|下一步要做什么|重要度(★~★★★)
```

**示例：**
```
SESSION:2026-05-27|analyzed.agentmemory.vs.mempalace|found.mempalace.integration.shallow.3.key.gaps:
no.hooks.no.diary.no.kg|NEXT:implement.depth.integration|★★★
```

**写入时机：**
- 完成数据分析/报告后 ✅
- 完成代码修改/生成后 ✅
- 做出关键决策后 ✅
- 修复重要 Bug 后 ✅
- 日常问候/简单查询 ❌（不写）

---

### 机制三：知识图谱实体追踪（重要信息自动建图）

当会话中涉及以下内容时，通过 MCP 工具 `mempalace_kg_add` 添加实体关系：

```
调用 mempalace_kg_add，参数：
  subject: "实体名称"
  predicate: "关系类型"  (如: uses, decided, analyzed, configured, implements)
  object: "关联实体"
  window: 实体有效时间范围（可选，默认无期限）
```

**触发场景：**

| 场景 | 举例 | 图谱建边 |
|:---|:---|:---|
| 技术决策 | "决定用 jose 代替 jsonwebtoken" | claw → uses → jose |
| 产品关联 | "8103 带工具箱" | 8103 → has_feature → 工具箱 |
| 配置记录 | "安装了 mempalace v3.3.5" | mempalace → version → 3.3.5 |
| 工作关联 | "分析 agentmemory 的 benchmark" | agentmemory → benchmarked_by → WHY |
| 项目关联 | "公众号定位 AI+跨境电商" | 老Z碎碎念 → positioned_as → AI+跨境电商 |

**查询知识图谱：**
```
mempalace_kg_query   → 查询实体关联
mempalace_kg_timeline → 按时间线查看实体演进
mempalace_find_tunnels → 查找跨翼关联
```

---

### 机制四：每日定时采集（12:05 自动运行）

已配置 WorkBuddy 自动化，无需手动操作。

每天 12:05 自动执行：
```
python -m mempalace mine .
```

- ✅ 增量采集，只处理新文件/已修改文件
- ✅ 自动分配到对应 Room
- ✅ 已跳过的文件不会重复处理
- ✅ 不向用户汇报，静默运行

**如果当天有大量新增文件，建议主动 mine 一次：**
```bash
python -m mempalace mine .
```

---

## 完整工作流

### 会话启动时（Agent 自动执行）

```
1. 运行: mempalace wake-up --wing claw
   → 注入 L0+L1 唤醒上下文 (~170 tokens)

2. 如果用户说"继续之前的工作" / "帮我回忆" / 类似意图
   → 搜索: mempalace search "关键词"
```

### 工作中（Agent 自动判断）

```
3. 涉及产品/技术决策
   → mempalace_kg_add 添加实体关系

4. 用户问"之前讨论过什么"
   → mempalace search "关键词"
```

### 会话结束时（Agent 自动执行）

```
5. 如果完成了实质性工作
   → mempalace_diary_write（AAAK 格式）
```

### 每日 12:05（自动化执行）

```
6. mempalace mine .（增量采集文件变更）
```

---

## 安装指南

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

### 4. 安装 Skill

将本项目中的 `SKILL.md` 和 `_meta.json` 复制到 `~/.workbuddy/skills/mempalace/`。

### 5.（可选）配置每日定时采集

在 WorkBuddy 中创建每日自动化（12:05），运行：
```bash
cd <项目目录> && python -m mempalace mine .
```

---

## 项目结构

```
mempalace-workbuddy-skill/
├── SKILL.md          # WorkBuddy 技能指令文件（v2 深度集成版）
├── _meta.json        # 技能元数据
├── README.md         # 本文件
├── CHANGELOG.md      # 版本更新记录
├── install.bat       # Windows 一键安装脚本
└── .gitignore
```

## 版本历史

| 版本 | 日期 | 更新内容 |
|:---|:---:|:---|
| v2.0.0 | 2026-05-27 | 深度集成版：知识图谱 + AAAK 日记 + 混合唤醒 + 多 Room 结构 |
| v1.0.0 | 2026-05-12 | 初始版本：基础 Mine/Search/Wake-up 功能 |

## 工作原理

```
WorkBuddy ──MCP──→ MemPalace (mcp_server.py)
  │                      │
  │                      ├── ChromaDB (向量存储)
  │                      ├── SQLite (知识图谱)
  │                      └── 文件系统 (原始内容)
  │
  └── Skills ──→ SKILL.md 指令 → wake-up + 按需搜索 + 日记 + 图谱
  │
  └── 自动化 ──→ 每日 12:05 自动 mine
```

## 许可证

MIT
