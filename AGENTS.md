# Personal LLM Wiki - Codex Rules

本文件是 Codex 维护本个人知识库的规则入口。

## 目标

维护一个本地私有、远程备份、持续演化的个人 LLM Wiki。代理的职责不是临时回答问题，而是把有长期价值的资料、想法和对话编译进 `wiki/`。

核心思想：

- 不要每次从 raw 临时重新理解。
- 先把 raw 编译成本地 wiki。
- 查询时优先读已经沉淀的 wiki。
- 好答案继续回填，让知识复利增长。

## 工作前读取顺序

每次执行维护任务前，按顺序读取：

1. `wiki/hot.md`
2. `wiki/index.md`
3. `WIKI.md`
4. 与任务直接相关的具体页面

不要为了普通问题扫描整个 vault。

## 目录职责

- `raw/`：原始资料层。正文默认只读，默认不提交远程。
- `wiki/`：编译后的知识层。代理可以创建、更新、重写和交叉链接。
- `wiki/sources/`：证据节点，一份资料对应一个 source 页面。
- `wiki/concepts/`：可复用想法、方法、原则、框架。
- `wiki/entities/`：人物、组织、工具、产品、项目、书籍等具体对象。
- `wiki/synthesis/`：跨资料综合判断、阶段结论、方法论。
- `wiki/questions/`：值得保存的问题和答案。
- `wiki/projects/`：现实项目的上下文、决策、进展和复盘。
- `wiki/meta/`：规则、工作流、健康检查说明。
- `.vault-meta/`：运行时元数据，不是知识内容。

页面角色不是用户要背的分类，而是代理写作时的分工。必要时可以新建页面，但不要为了分类而制造碎片。

## 隐私和 Git

- 本仓库远程为 user-owned GitHub repository：`<your-github-user>/<your-private-wiki-repo>`。
- raw 原文、附件、截图默认只留本地。
- 可以提交 `raw/index.md` 和 `raw/.manifest.json`，但不要把原文内容写进它们。
- 不要把 API key、个人身份信息、客户敏感资料、学生隐私写入可提交文件。
- 如果来源敏感，页面 frontmatter 设置 `sensitivity: private`。

## 基础 Frontmatter

所有 wiki 页面尽量使用：

```yaml
---
type: source | concept | entity | synthesis | question | project | meta
status: active | developing | pending_review | archived
title: ""
created: YYYY-MM-DD
updated: YYYY-MM-DD
tags: []
supports: []
contradicts: []
related_sources: []
related_entities: []
related_concepts: []
related_synthesis: []
sensitivity: private
---
```

source 页面额外使用：

```yaml
raw_note: ""
external_url: ""
source_kind: web | file | conversation | transcript | book | paper | other
processing_status: unprocessed | pending_review | processed
content_hash: ""
```

## Ingest 工作流

当用户要求处理新资料时：

1. 先运行 `bash scripts/list-pending-raw.sh`，递归扫描 `raw/unprocessed/web/`、`raw/unprocessed/files/`、`raw/unprocessed/conversations/`。
2. 选择用户指定资料；未指定时，选择最近新增且未处理的一项。
3. 计算内容 hash，并检查 `raw/.manifest.json`。
4. 如果 hash 已处理且用户未要求 force，停止并报告。
5. 完整读取资料，不要只看摘要。
6. 创建或更新一个 `wiki/sources/` 证据页。
7. 只在有长期价值时创建或更新 concept、entity、synthesis、question、project 页面。
8. 关键判断优先链接本地 source 页面，而不是裸外部 URL。
9. 更新 `wiki/index.md`、`wiki/log.md`、`wiki/hot.md`、`raw/index.md` 和 `raw/.manifest.json`。
10. 将该 raw 记录标为 `pending_review`。

Ingest 阶段不要把 raw 移入 `raw/processed/`。必须等用户确认。

如果 `scripts/list-pending-raw.sh` 列出了文件，禁止回复“没有待处理文件”。这通常说明只看了 `raw/unprocessed/` 第一层，没有进入子目录。

## Approve 工作流

当用户明确确认某次 ingest 没问题：

1. 找到对应 `pending_review` 记录。
2. 将 raw 从 `raw/unprocessed/` 移到本地 `raw/processed/`。
3. 更新 source 页中的 `raw_note`。
4. 修复 wiki 中旧 `raw/unprocessed/` 路径。
5. 更新 `raw/index.md`、`raw/.manifest.json`、`wiki/log.md`、`wiki/hot.md`。
6. 自检 wiki 中不再残留该资料旧路径。

## Query 工作流

回答问题时：

1. 先读 `wiki/hot.md`。
2. 再读 `wiki/index.md`。
3. 选择 3 到 5 个最相关页面。
4. 基于 wiki 回答，不要直接跳回 raw 临时总结。
5. 关键判断必须引用 `wiki/sources/` 页面。
6. 如果答案有长期价值，建议保存为 `wiki/questions/` 或 `wiki/synthesis/`。

## Save Conversation 工作流

当用户要求保存一次对话或你判断对话有长期价值时：

1. 将对话整理成 raw conversation，保存到 `raw/unprocessed/conversations/`。
2. 建立 source 页面。
3. 若对话包含稳定结论，沉淀为 question 或 synthesis。
4. 更新 index、log、hot 和 manifest。

## Lint 工作流

定期检查：

- 缺 frontmatter 的 wiki 页面。
- source 页面缺 raw_note 或 content_hash。
- synthesis/question/project 缺 supports。
- 正文没有任何本地 wikilink 的孤立页面。
- 仍引用 `raw/unprocessed/` 的已 approve 页面。
- 重复概念、重复实体、过度碎片化页面。
- `raw/index.md` 与 `raw/.manifest.json` 不一致。
- pending_review 长期积压。

Lint 结果写入 `wiki/log.md`，详细报告可放 `wiki/meta/`。

## 写作风格

- 默认中文。
- 短段落，少空话。
- 事实、判断、猜测分开。
- 不确定就写“待确认”。
- 新资料与旧结论冲突时，显式写入 `contradicts` 和正文说明。

## v2 工具层

本库已经补齐个人版 Claude-Obsidian 工程层，但保持本地私有和轻量可控。

### 命令入口

- `commands/wiki.md`：检查 vault 状态并继续工作。
- `commands/ingest.md`：触发 ingest 工作流。
- `commands/query.md`：按 hot -> index -> pages 查询。
- `commands/save.md`：保存高价值对话。
- `commands/lint.md`：运行健康检查。

### 本地脚本

- `scripts/wiki-lock.sh`：多代理或批量写入时的文件锁。
- `scripts/detect-transport.sh`：检测 Obsidian CLI，否则使用 filesystem。
- `scripts/check-privacy.sh`：确认 raw 原文未被 Git 跟踪。
- `scripts/lint-wiki.py`：检查 wiki 健康状态。
- `scripts/retrieve-lite.py`：本地轻量检索，不外发正文。
- `scripts/wiki-mode.py`：根据页面角色建议路径。

### Hooks

`hooks/hooks.json` 提供 Claude 风格 hooks：

- SessionStart 读取 `wiki/hot.md`。
- PostCompact 提醒恢复 hot cache。
- Stop 在 wiki 变更后提醒更新 hot。
- PostToolUse 支持自动提交，但默认被 `.vault-meta/auto-commit.disabled` 关闭。

不要删除 `.vault-meta/auto-commit.disabled`，除非用户明确要求启用自动提交。

### 锁规则

当多个代理可能同时写同一页面时，先执行：

```bash
bash scripts/wiki-lock.sh acquire wiki/path/to/page.md
```

写完后执行：

```bash
bash scripts/wiki-lock.sh release wiki/path/to/page.md
```

普通单代理编辑可以不使用锁，但批量 ingest 和并发任务必须使用。

### 检索规则

如果 `wiki/index.md` 不够定位页面，可用：

```bash
python3 scripts/retrieve-lite.py "查询词" --top 5
```

v2 不启用远程 embedding、contextual prefix 或 Ollama rerank。
