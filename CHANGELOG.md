# Changelog

## v2.0.0 (2026-05-27) — 深度集成版

### 🎉 新增特性

- **知识图谱实体追踪**（`kg_add`/`kg_query`/`kg_timeline`）
  - Agent 在会话中自动为技术决策、产品信息、配置记录建立实体关系
  - 支持时间窗口管理（过期实体自动失效）
  - 支持跨翼关联查询（`find_tunnels`）

- **AAAK 压缩日记**（`diary_write`/`diary_read`）
  - 每次完成实质性工作后自动写入压缩摘要
  - AAAK 格式：`SESSION:YYYY-MM-DD|任务|关键发现|下一步|重要度`
  - 约 50-100 tokens/条，年度日记总成本 ~$0

- **混合唤醒策略**（`wake-up` + 按需 `search`）
  - 会话启动自动注入 L0 上下文（~170 tokens）
  - 深度信息按需搜索，避免 token 浪费
  - 三级搜索优先级：明确记忆请求 > 话题关联 > 不搜

- **多 Room 结构**
  - 新增 `product_data`（亚马逊产品数据）、`docs`（项目文档）、`output`（生成输出）三个 Room
  - 限定 Room 搜索，结果更精准

### 🔧 改进

- SKILL.md 升级至 v2.0.0，完整覆盖四大机制的 Agent 指令
- `mempalace.yaml` 更新为 5 Room 结构，覆盖用户主要工作目录
- 安装指南增加每日定时采集配置说明

### 🐛 修复

- 无

---

## v1.0.0 (2026-05-12) — 初始版本

### 🎉 首个发布

- 基础安装：pip 安装 + MCP 配置 + SKILL 注册
- 文件采集：`mempalace mine .` 增量采集项目文件
- 语义搜索：`mempalace search "关键词"` 检索记忆库
- 上下文唤醒：`mempalace wake-up` 加载 L0+L1 上下文
- 基础 Room 结构：skills + general
- Windows 一键安装脚本（install.bat）
- WorkBuddy 自动化支持
