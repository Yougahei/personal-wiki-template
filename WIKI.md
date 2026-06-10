# Personal LLM Wiki Method

本文件定义个人 LLM Wiki 的方法论、页面角色、证据规则和维护流程。

## 1. 核心方法论

传统 RAG 会在每次提问时重新检索原始片段，然后临时拼答案。LLM Wiki 的目标不同：让 LLM 把原始资料持续编译成一个长期存在的 Markdown wiki。

本库采用三层结构：

```text
raw/          原始资料，事实来源，默认只留本地
wiki/         编译后的知识，可重写、可链接、可查询
rules files   AGENTS.md / CLAUDE.md / WIKI.md，告诉代理怎么维护
```

## 2. 页面角色

页面角色是给代理看的写作分工，不是用户必须手动维护的分类系统。

### source

一份资料的证据摘要。可以来自网页、PDF、截图说明、一次 AI 对话、一本书的一章或一个项目记录。

source 页面应该回答：

- 这份资料是什么？
- 它说了什么？
- 哪些事实或观点值得引用？
- 它支撑或反驳了哪些 wiki 页面？

### concept

可复用的想法、原则、方法、框架或术语。

concept 页面应该回答：

- 它是什么？
- 为什么重要？
- 适用边界是什么？
- 有哪些来源支撑？

### entity

具体对象，包括人、组织、产品、工具、项目、书、课程、仓库等。

entity 页面应该回答：

- 这个对象是谁或是什么？
- 与我的知识库有什么关系？
- 它和哪些概念、来源、项目相关？

### synthesis

跨多个来源综合出的结论、判断、方法论或阶段性总结。

synthesis 页面必须有证据，不写空泛观点。

### question

值得保存的问题和答案。它可以来自一次提问，也可以来自长期反复出现的疑问。

### project

现实项目的上下文、目标、决策、进展、复盘和相关资料。

### meta

规则、索引、日志、工作流、健康检查报告。

## 3. 推荐目录

```text
wiki/
├─ hot.md
├─ index.md
├─ log.md
├─ overview.md
├─ sources/
├─ concepts/
├─ entities/
├─ synthesis/
├─ questions/
├─ projects/
└─ meta/
```

## 4. Frontmatter

所有 wiki 页面尽量包含：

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

source 页面额外包含：

```yaml
raw_note: ""
external_url: ""
source_kind: web | file | conversation | transcript | book | paper | other
processing_status: unprocessed | pending_review | processed
content_hash: ""
```

## 5. 命名规则

- wiki 页面优先使用清楚、可读、稳定的文件名。
- 默认使用中文文件名和中文标题，除非是专业术语、产品名、项目名、论文名或仓库名。
- source 文件建议使用 `YYYY-MM-DD 中文短标题.md`，标题里保留必要英文专名，如 `LLM`、`MCP`、`Palantir AIP`。
- 不要把深层路径当成语义。正文优先使用 Obsidian 双链。
- 真实知识关系必须写成正文里的 Obsidian 双链；frontmatter 里的 `related_*` 只是给代理读取的结构化提示。

## 6. 证据规则

- 重要判断优先链接本地 `wiki/sources/` 页面。
- 外部 URL 留在 source 页 frontmatter 或来源信息中。
- synthesis、question、project 的关键结论应有 `supports`。
- 冲突资料写入 `contradicts`，不要静默覆盖。
- 没有证据的判断标记为“待确认”。

## 7. Hot Cache

`wiki/hot.md` 是最近上下文缓存，不是日记。它应保持在 500 字左右，记录：

- 最近处理了什么。
- 当前活跃主题。
- 新增或更新了哪些页面。
- 有哪些待确认问题。

每次 ingest、query、save、approve、lint 后都应更新。

## 8. Manifest

`raw/.manifest.json` 记录 raw 资料的 hash、状态、生成页面和处理时间。它用于防止重复 ingest。

manifest 可以提交远程，但不得包含 raw 正文。

## 9. 不做什么

- 不把这个库变成课程知识库。
- 不复制别人的模板和营销内容。
- 不把 raw 原文默认推到远程。
- 不为每个小想法都建页。
- 不让外部 URL 直接替代本地证据节点。

## 10. v2 工程层

v2 补齐了类似 Claude-Obsidian 的工程能力，但只保留个人知识库需要的部分。

### 保留

- Claude slash command 文件。
- Session hot cache hooks。
- 文件锁脚本。
- transport 检测。
- 本地隐私检查。
- 本地轻量检索。
- lint 健康检查。
- Codex 和 Claude 双技能入口。
- Obsidian 轻量配置和 CSS snippet。

### 不保留

- 公开插件市场发布。
- 社区广告或营销页脚。
- 大体积 Obsidian 社区插件。
- 远程 contextual retrieval。
- 默认自动提交。

### 本地优先约束

所有 v2 工具默认只读写本地文件系统。任何外发 wiki 正文、raw 原文或 embedding 请求，都必须先得到用户明确许可。
