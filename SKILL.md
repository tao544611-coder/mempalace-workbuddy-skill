---
name: mempalace
version: 1.0.0
author: tao544611-coder
license: MIT
description: |
  MemPalace — 本地 AI 记忆系统。支持语义搜索对话历史、自动采集项目文件、
  跨会话上下文唤醒。安装后自动配置为 WorkBuddy MCP 服务器，提供 29 个 MCP 工具。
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

# MemPalace — 本地 AI 记忆系统

> 本地优先、开源免费、无需 API Key 的 AI 记忆系统。语义搜索召回率 96.6%+。

## 先决条件

```bash
pip install mempalace
```

安装会自动下载约 79MB 的嵌入模型（首次 mine 时下载）。

## 架构概念

MemPalace 使用分层存储结构：

```
Wing（翼）→ Room（房间）→ Drawer（抽屉）
人物/项目      主题         原始内容
```

- 每个 WorkBuddy 项目/工作域可以是一个独立的 **Wing**
- 主题分类为 **Room**（如：广告分析、游戏本调研、旅行计划）
- 采样的内容段为 **Drawer**（逐字存储，不做摘要）

## 核心命令

所有命令通过 `python -m mempalace <command>` 执行。

### 初始化（每个项目做一次）

```bash
cd <项目目录>
python -m mempalace init <目录> --yes
```

自动检测目录结构和实体，生成 `mempalace.yaml` 配置。

### 采集内容（Mine）

```bash
# 采集项目文件（文档、笔记、代码）
python -m mempalace mine <目录>

# 采集对话记录
python -m mempalace mine <目录> --mode convos --wing <项目名>

# 采集当前工作目录
python -m mempalace mine .
```

### 语义搜索（Search）

```bash
# 全局搜索
python -m mempalace search "查询关键词"

# 限定范围搜索
python -m mempalace search "查询关键词" --wing <翼名> --room <房间名>
```

返回结果包含：来源文件、余弦相似度分数、匹配内容片段。

### 上下文唤醒（Wake-up）

```bash
# 获取全局上下文
python -m mempalace wake-up

# 获取特定项目上下文
python -m mempalace wake-up --wing <翼名>
```

输出约 600-900 token 的 L0+L1 唤醒上下文。

### 状态查看

```bash
python -m mempalace status
```

显示每个 Wing/Room 的抽屉数量。

## MCP 服务器配置

在 `~/.workbuddy/mcp.json` 中添加：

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

配置后，WorkBuddy 会自动连接 MemPalace MCP 服务器，提供 29 个 MCP 工具：

| 工具类别 | 包含功能 |
|---------|---------|
| Palace 读写 | 创建/读取/更新/删除 Drawer |
| 知识图谱 | 实体添加、查询、作废、时间线 |
| 跨翼导航 | 在多个 Wing 之间切换搜索 |
| 抽屉管理 | 列表、统计、清理 |
| 代理日记 | 每个 Agent 的独立日记读写 |

## 工作流集成

### 每会话结束时执行

当 Agent 完成实质性工作后，自动运行：

```bash
python -m mempalace mine <项目目录>
```

确保当前会话的内容被记忆，下次会话可检索。

### 新会话开始时执行

当用户需要历史上下文时：

```bash
python -m mempalace wake-up --wing <项目名>
python -m mempalace search "相关关键词" --wing <项目名>
```

将结果注入对话上下文。

## 示例场景

### 场景一：回忆之前的产品讨论

```
用户：我们之前讨论过为什么要调高 7012 的竞价吗？
Agent：让我查一下记忆库...
→ 执行 mempalace search "7012 竞价" --wing claw
→ 返回之前关于 7012 广告竞价的讨论记录
```

### 场景二：新会话加载上下文

```
用户：继续之前的工作
Agent：让我唤醒之前的上下文...
→ 执行 mempalace wake-up --wing claw
→ 注入上次会话的关键信息
```

### 场景三：自动存档当前会话

```
Agent：本次工作完成，自动存档会话内容...
→ 执行 mempalace mine .
→ 保证下次会话可检索到本次内容
```

## 注意事项

- MemPalace **不做摘要**，所有内容**逐字存储**
- 默认使用 `all-MiniLM-L6-v2` 嵌入模型（~79MB）
- 首次 `mine` 需要下载模型，后续增量很快
- 数据存储在 `~/.mempalace/palace/`（默认位置）
- Palace 配置文件位于项目目录的 `mempalace.yaml`
- 不需要任何 API Key 或外部服务
- 核心命令 `init` 需要交互确认（使用 `--yes` 跳过）

## 故障排除

| 问题 | 解决方案 |
|------|---------|
| 找不到 `mempalace` 命令 | `pip install mempalace` |
| 首次搜索慢 | 正常，模型首次加载约 3-5 秒 |
| 搜索不到内容 | 先运行 `mempalace mine <目录>` 采集数据 |
| MCP 服务器连接失败 | 检查 `~/.workbuddy/mcp.json` 配置 |
