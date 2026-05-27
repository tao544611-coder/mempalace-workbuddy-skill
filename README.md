# 🏛️ MemPalace WorkBuddy Skill — v2 深度集成版

> 将 [MemPalace](https://github.com/mempalace/mempalace) 本地 AI 记忆系统无缝集成到 WorkBuddy 中。
>
> **v2.0.0 新增**：知识图谱实体追踪、AAAK 压缩日记、混合唤醒策略、多 Room 结构

## 特性

一键将 MemPalace 安装为 WorkBuddy 技能 + MCP 服务器，让 WorkBuddy 拥有**永久记忆**：

- ✅ **语义搜索**：用自然语言搜索之前的对话，召回率 96.6%+（LongMemEval 基准）
- ✅ **知识图谱**：自动建立实体关系，追踪技术决策、产品关联、配置记录
- ✅ **AAAK 日记**：每次完成实质性工作后，Agent 自动写入压缩摘要日记
- ✅ **混合唤醒**：会话启动自动注入 L0 上下文（~170 tokens），深度信息按需搜索
- ✅ **多 Room 结构**：按主题分类记忆（产品数据、文档、输出、技能等），搜索更精准
- ✅ **每日定时采集**：12:05 自动 mine，静默运行，无需手动操作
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

将本项目中的 `SKILL.md` 和 `_meta.json` 复制到 `~/.workbuddy/skills/mempalace/`。

### 5.（可选）配置每日定时采集

在 WorkBuddy 中创建每日自动化（12:05），运行：

```bash
cd <项目目录> && python -m mempalace mine .
```

## 核心命令

| 命令 | 功能 | 使用场景 |
|------|------|---------|
| `mempalace mine .` | 增量采集项目文件 | 每日定时 / 手动存档 |
| `mempalace search "关键词"` | 语义搜索 | "之前说过 XXX？" |
| `mempalace search "关键词" --room <房间名>` | 限定房间搜索 | 只在产品数据中搜索 |
| `mempalace wake-up --wing <翼名>` | 唤醒上下文 | 新会话加载背景 |
| `mempalace status` | 查看统计 | 了解已索引的内容量 |
| `mempalace kg_query` | 查询知识图谱 | 查看实体关联关系 |

## 深度集成功能

### 🧠 知识图谱
Agent 自动在会话中为技术决策、产品信息、配置记录建立实体关系，形成可遍历的知识网络。

### 📓 AAAK 日记
每次完成实质性工作后，Agent 以压缩格式写入当日工作摘要，下次会话加载 ~170 tokens 即可恢复全部上下文。

### 🔄 混合唤醒
- 会话启动：自动注入 L0 级上下文（项目概要、关键事实）
- 会话进行：用户问到细节时按需深度搜索
- 目标：轻量启动 + 精准召回

### 🏗️ 多 Room 结构示例

```
Wing: claw
  ├── Room: skills        — Skill 定义、自动化脚本
  ├── Room: product_data  — 产品数据（采样清单、成本分析、ASIN）
  ├── Room: docs          — 文档（公众号方案、架构方案、调研报告）
  ├── Room: output        — 输出（文章、封面图、HTML 预览）
  └── Room: general       — 其他文件
```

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
