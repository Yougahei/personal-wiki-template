# Personal LLM Wiki Template

一个用来搭建个人 LLM Wiki 的开源模板：Obsidian 负责阅读和浏览，Codex / Claude Code 负责整理、提问、沉淀和维护。

这个模板可以公开；你自己的真实知识库建议放在单独的非公开仓库里。模板只保存结构、规则、脚本和示例，不应该保存你的私人资料。

## 这是什么

你可以把它理解成一个“AI 帮你维护的个人知识库框架”。

- `raw/`：放原始资料，比如网页剪藏、PDF、聊天记录、文档。
- `wiki/`：放整理后的知识，比如资料摘要、概念、问题、项目复盘、综合结论。
- `AGENTS.md` / `CLAUDE.md` / `WIKI.md`：告诉 AI 代理应该怎么维护这个知识库。
- `commands/` / `scripts/` / `agents/` / `hooks/`：给 Codex 和 Claude Code 用的工具层。
- `.obsidian/`：轻量 Obsidian 配置，不包含社区插件代码。

核心思路很简单：不要只是收藏资料，而是让 AI 把资料持续编译成越来越清楚、越来越互相关联的知识。

## 模板和真实知识库的区别

这点很重要。

- 模板仓库：可以公开，保存结构、规则、脚本、命令、示例页面。
- 真实知识库：建议非公开，保存你的真实 `wiki/`、`raw/`、manifest、个人笔记和项目上下文。
- 不要把 raw 原文、私人聊天、工作文档、API key、密码、客户资料提交到公开仓库。

默认 `.gitignore` 会忽略这些内容：

```text
raw/unprocessed/**
raw/processed/**
raw/assets/**
.obsidian/plugins/
.obsidian/workspace.json
.obsidian/cache/
```

也就是说，原始资料默认只留在你的电脑里。公开模板只应该包含框架，不应该包含你的私人内容。

## 快速开始

### 1. 克隆模板

```bash
git clone https://github.com/<your-github-user>/personal-wiki-template.git personal-wiki
cd personal-wiki
```

### 2. 用 Obsidian 打开这个文件夹

在 Obsidian 里选择：

```text
File -> Open vault
```

然后选择你的知识库目录：

```text
<your-vault-path>
```

### 3. 用 Codex 或 Claude Code 打开同一个目录

重点是：Obsidian、Codex、Claude Code 都要看同一个文件夹。

你平时提问时，可以先打开 Codex / Claude Code，然后把项目目录切到：

```text
<your-vault-path>
```

### 4. 把资料放进 raw

网页资料放这里：

```text
raw/unprocessed/web/
```

PDF、Word、Markdown、导出文件放这里：

```text
raw/unprocessed/files/
```

AI 对话、会议记录、聊天记录放这里：

```text
raw/unprocessed/conversations/
```

### 5. 让 AI 整理

在 Codex 或 Claude Code 里说：

```text
Run ingest_raw and organize the new materials into the wiki.
```

或者直接中文说：

```text
帮我把 raw/unprocessed 里的新资料整理进 wiki。
```

### 6. 以后直接提问

```text
Use query_wiki to answer: 我最近关于 AI agent 的主要观点是什么？
```

AI 应该先读：

```text
wiki/hot.md -> wiki/index.md -> 相关知识页面
```

然后基于你的 wiki 回答，而不是临时乱总结。

### 7. 定期检查

```text
Run lint_wiki.
```

它会帮你检查：缺 frontmatter、缺来源、孤立页面、旧 raw 路径、索引没更新等问题。

## 小白版：每天到底怎么用

最简单记法就是两句话：

```text
看到好资料：先丢进 raw/unprocessed/。
要问知识库：用 Codex / Claude Code 打开这个目录，然后用 query_wiki 提问。
```

### 场景一：我看到一篇好文章

1. 用 Obsidian Web Clipper 保存，或者复制成 Markdown。
2. 放进：

```text
raw/unprocessed/web/
```

3. 对 AI 说：

```text
帮我 ingest_raw，把这篇文章整理进 wiki。
```

AI 应该做这些事：

- 创建一页 `wiki/sources/` 资料页。
- 更新相关 `concepts`、`entities`、`synthesis` 或 `questions`。
- 更新 `wiki/index.md`、`wiki/log.md`、`wiki/hot.md`。
- 在 `raw/.manifest.json` 记录处理状态，避免重复处理。

### 场景二：我有一个 PDF 或文档

1. 把文件放到：

```text
raw/unprocessed/files/
```

2. 对 AI 说：

```text
帮我读取这个文件，提炼成 wiki 知识。原文不要提交到 Git。
```

### 场景三：我和 AI 聊出了一段很有价值的内容

1. 保存成 `.md` 或 `.txt`。
2. 放到：

```text
raw/unprocessed/conversations/
```

3. 对 AI 说：

```text
把这段对话整理成可复用的 question / synthesis 页面。
```

### 场景四：我想读自己的知识库

用 Obsidian：

- 从 `wiki/index.md` 开始。
- 看 `wiki/hot.md` 了解最近上下文。
- 用搜索找关键词。
- 用关系图谱看真实知识连接。
- 用 Dataview 做列表和仪表盘。

用 Codex / Claude Code：

```text
Use query_wiki. 从我的 wiki 里找 5 个相关页面，总结这个主题。
```

## 流程图

```mermaid
flowchart TD
    A["看到好资料"] --> B["放进 raw/unprocessed"]
    B --> C["运行 ingest_raw"]
    C --> D["生成 source 资料页"]
    D --> E["更新 concept / entity / question / project / synthesis"]
    E --> F["更新 index / log / hot"]
    F --> G["用 query_wiki 提问"]
    G --> H["答案反过来沉淀进 wiki"]
    H --> B
```

## 页面角色是什么意思

你不需要一开始就完全理解这些分类。它们主要是给 AI 写作时用的。

- `source`：一份资料的证据摘要，比如一篇文章、一个 PDF、一段对话。
- `concept`：可复用的想法，比如“任务拆解”“LLM Wiki”。
- `entity`：具体对象，比如某个人、工具、公司、项目、书、产品。
- `synthesis`：综合多份资料后形成的判断、方法论或阶段性结论。
- `question`：值得长期保存的问题和答案。
- `project`：现实项目的上下文、决策、进展和复盘。
- `meta`：规则、索引、日志、工作流、健康检查。

## 推荐 Obsidian 插件

模板不内置社区插件代码。你需要在 Obsidian 里自己安装，这样公开仓库会更干净。

推荐插件：

- Web Clipper：把网页保存进知识库。
- Dataview：根据 frontmatter 做表格、列表、仪表盘。
- Open in Terminal 或 Lean Terminal：在 Obsidian 里打开终端。

插件代码一般在：

```text
.obsidian/plugins/
```

这个目录已经被 `.gitignore` 忽略，不建议提交到公开模板里。

## 常用命令

你可以直接对 Codex / Claude Code 说：

```text
Run ingest_raw.
Use query_wiki to answer this question.
Run lint_wiki.
Check privacy before commit.
Export a clean template.
```

也可以手动运行脚本：

```bash
python3 scripts/lint-wiki.py
bash scripts/check-privacy.sh
bash scripts/detect-transport.sh --peek
bash scripts/export-template.sh
```

## 隐私和 Git

建议做法：

- 公开模板仓库只放框架。
- 真实知识库放在你自己的非公开仓库。
- 提交 `wiki/`、规则文件、脚本、命令、安全元数据。
- 不提交 raw 原文、插件本体、缓存、密钥。
- 每次发布前人工检查一次。

发布前可以运行：

```bash
rg "secret|token|api_key|password|raw/unprocessed|raw/processed" .
bash scripts/check-privacy.sh
python3 scripts/lint-wiki.py
```

## 导出公开模板

如果你平时维护的是一个真实知识库，但想发布一个干净的开源模板，运行：

```bash
bash scripts/export-template.sh
```

默认会生成：

```text
../personal-wiki-template-export
```

你也可以指定导出位置：

```bash
bash scripts/export-template.sh /path/to/export/personal-wiki-template
```

导出脚本会做这些事：

- 使用 `README.template.md` 作为公开版 `README.md`。
- 删除真实 `wiki/` 内容，只保留示例页面。
- 清空 raw 原文，只保留空目录和安全索引。
- 重置 `raw/.manifest.json`。
- 排除 `.obsidian/plugins/`、workspace、cache。
- 替换个人路径、用户名、私有仓库信息。

## 第一周怎么养成习惯

每天做这几步就够了：

1. 看到好资料，丢进 `raw/unprocessed/`。
2. 让 AI 跑 `ingest_raw`。
3. 用 `query_wiki` 问一个真实问题。
4. 在 Obsidian 里看看关系图谱有没有变清楚。
5. 提交前跑一次 `lint_wiki` 和隐私检查。

一开始不用追求完美。这个系统的价值不是“文件夹很整齐”，而是你的资料会慢慢变成能被反复提问、反复连接、反复升级的知识网络。
