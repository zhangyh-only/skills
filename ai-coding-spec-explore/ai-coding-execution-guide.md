# AI Coding 执行规程 —— 设计了什么 · 怎么运转（团队宣讲版）

> 这不是"一个工作流工具"，而是**我们让 AI 写代码这件事如何可控地跑起来的一套过程**：
> AI 在编码时遵守什么、改完怎么验、跑偏怎么发现、稳定后怎么沉淀。
> 本文面向团队同事，讲清三件事：**要解决什么问题 → 设计了什么 → 怎么运转**。
> （配套：决策依据见 `ai-coding-workflow-design.md`；安装方式见 `ai-coding-workflow-setup/`。）

---

## 1. 为什么要做（三个真问题）

| 痛点 | 现象 | 根因 |
|---|---|---|
| **AI 不守规范** | 让它守注释/命名/分层约定，它经常视而不见 | 规范是"按需触发"的 skill，但编码时时刻刻在发生→触发不了（机制错配） |
| **AI 改完不能自验** | Java 微服务本地跑不起来，AI 写完只会说"已完成" | 运行时依赖全在云端，本地闭环断 → 只能人推预发、看结果、再反馈 |
| **完成度/遵守度/偏离度说不清** | 不知道 AI 到底做完没、守没守、跑没跑偏 | 没有可执行的验收基准，只能靠人肉 review 兜底 |

一句话：**瓶颈不在模型能力，在我们有没有把"AI 友好的工程过程"搭起来。**

---

## 2. 核心思想（先建立心智模型）

### 2.1 两条正交的轴
AI coding 的工作分两条方向，别混：

```mermaid
flowchart LR
  subgraph 前向流["前向流（一次变更，易逝）"]
    A1[讨论需求] --> A2[定 spec] --> A3[出计划] --> A4[执行]
  end
  subgraph 后向沉淀["后向沉淀（跨变更，常驻）"]
    B1[项目事实] --- B2[团队约定] --- B3[功能域设计]
  end
  前向流 -. 稳定后回沉 .-> 后向沉淀
```

### 2.2 遵守靠"生成时"，检测只是兜底
规范遵守不能押在事后 review（那是兜底、会浪费返工）。要在**生成那一刻**就让 AI 知道规则，再用闸门兜底：

```mermaid
flowchart LR
  S0["① 开工：把全文规范<br/>推进 AI 上下文"] --> S1["② 编码：一次写对"]
  S1 --> S2["③ 改完：linter 即时拦<br/>当场修"]
  S2 --> S3["④ 合并前：CI 必过<br/>不通过不许合"]
  S3 --> S4["⑤ 收尾：review<br/>只兜机器判不了的语义"]
```

### 2.3 软 → 硬的强制梯子
"让 AI 守规矩"靠把必做项从"软提示"挪到"硬闸门"：

| 机制 | 可靠性 | 谁触发 | 放什么 |
|---|---|---|---|
| 文档里写一句 | 软（可能忽略） | 模型自觉 | 偏好、地图 |
| skill 描述匹配 | 中 | 模型按需 | 显式意图 |
| slash 命令 | 高 | 人手动 | 判断节点 |
| **hook（钩子）** | 很高 | **自动** | **机械硬步骤（注入/lint/拦截）** |
| **CI 必过** | 最高 | 自动 | 合并前最终闸 |

---

## 3. 设计了什么（五层体系）

```mermaid
flowchart TB
  L4["L4 执行评估　完成度 · 遵守度 · 偏离度"]
  L3["L3 长期资产　feature-spec（域设计）+ ADR（决策）"]
  L2["L2 变更流程　superpowers（计划/执行/TDD）+ openspec（前向 spec）"]
  L1["L1 常驻上下文　AGENTS.md：地图 + 行为基线 + 规范指针"]
  L0["L0 本地 Harness　让 AI 能本地自验证（地基·最高杠杆）"]
  L4 --- L3 --- L2 --- L1 --- L0
  L0 == 决定 ==> L4
```

- **L0 地基**：本地能一条命令跑起来（接口抽象 + Profile 隔离 + verify 脚本）。没有它，"完成度"无从客观度量。
- **L1 常驻**：每次都要遵守的硬规范 + 行为基线，常驻上下文（推，不靠触发）。
- **L2 流程**：大改动走 superpowers 计划/执行；需求驱动用 openspec 起 change。
- **L3 资产**：代码稳定后用 feature-spec 沉淀域设计；跨域决策记 ADR。
- **L4 评估**：完成度（验收脚本命中率）/ 遵守度（对照规范）/ 偏离度（动了计划外的东西）。

---

## 4. 怎么运转（运行时全流程：设计 → 执行 → 收尾）

一个开发任务分三段——**① 设计**（superpowers 前段，人把关；小改动可跳过）、**② 执行**（hook 自动护航）、**③ 收尾沉淀**。背后自动发生了什么：

```mermaid
sequenceDiagram
  participant U as 你
  participant SP as AI·superpowers
  participant H as Hook（自动）
  participant G as 闸门（lint/verify）
  Note over U,G: ① 设计（大改动才走；小改动直接跳到 ②）
  U->>SP: 提出需求 / 目标
  SP->>U: brainstorm：引导式 Q&A 澄清需求、定边界
  SP->>U: write-plan：出计划（验收标准写成可执行）<br/>需求驱动则 /new-change 起 openspec spec
  U->>SP: 审批计划 / spec（人把关）
  Note over U,G: ② 执行（hook 自动护航）
  H->>SP: 注入【项目规范全文】+【进行中 spec】
  SP->>H: 改文件前（PreToolUse）
  H-->>SP: 命中红线 → 拦
  SP->>H: 改完一个文件（PostToolUse）
  H->>G: 跑 lint-one
  G-->>SP: 违规 → 回灌当场修
  SP->>H: 想收工（Stop）
  H->>G: 跑 verify（没过不让收工）
  Note over U,G: ③ 收尾沉淀
  SP->>U: 完成 + 遵守度 / 偏离度（可调 code-reviewer）
  U->>U: /archive-change → feature-spec 沉淀 → ADR
```

> **小改动**（日常 bug fix、小调整）跳过①，直接进②：注入规范 → 编码 → lint → verify。**大改动**（框架升级、跨模块特性）才走完整的 brainstorm → write-plan → 审批，再进执行。这也对应第 7 节"不同工作用不同力度"。

### 4.1 规范是怎么"被读到并用上"的
文档躺在 `docs/conventions/` 是死的——靠 **hook 在编码时自动把它注入上下文**：

```mermaid
flowchart LR
  P["你发编码 prompt"] --> UPS["UserPromptSubmit hook<br/>（自动触发）"]
  UPS --> R1["读 ~/.claude/conventions.md<br/>（全局个人偏好）"]
  UPS --> R2["读 项目 docs/conventions/*<br/>（本项目规范，优先）"]
  R1 --> CTX["注入进 AI 上下文"]
  R2 --> CTX
  CTX --> AI["AI 带着规则编码"]
```

### 4.2 前向 / 后向两份文档怎么接力（openspec × feature-spec）

```mermaid
flowchart LR
  C["起 change<br/>openspec：要建什么（前向意图）"] --> I["实现<br/>superpowers + harness 护航"]
  I --> A["archive<br/>合并进 openspec/specs（需求真相）"]
  I --> F["代码稳定<br/>feature-spec 扫码沉淀（实现真相）"]
  A -. 跨域决策毕业 .-> ADR["docs/adr（why 唯一权威）"]
  F -. 只链接不复制 .-> ADR
```

---

## 5. 怎么落地（双层 + 一键安装）

### 5.1 机制全局、内容随项目
```mermaid
flowchart TB
  subgraph 机制层["机制层（~/.claude，全局共享，dotfiles 迁移）"]
    M1[hooks 脚本] --- M2[settings hooks] --- M3[全局个人偏好]
  end
  subgraph 内容层["内容层（每个 repo，随项目 git）"]
    C1[AGENTS.md] --- C2[docs/conventions] --- C3[lint-one.sh] --- C4[openspec/]
  end
  机制层 -- "全局脚本去项目里按固定路径找内容" --> 内容层
```
- 机制写一次、所有项目共用；它去**当前项目**找内容，所以你守的天然是这个项目的规矩。
- 换设备：clone dotfiles（机制）+ clone 项目（内容），两条 git 线。

### 5.2 安装器：manifest 驱动，覆盖"任意缺失"
安装不是无脑拷贝——它遍历一份**期望终态清单**，逐项探测、缺什么补什么：

```mermaid
flowchart TD
  ENV["① 机器画像<br/>detect-env.sh"] --> MAN["② 加载 manifest<br/>（期望终态清单）"]
  MAN --> DET{"③ 逐项 detect（四态）"}
  DET -->|已达成/不适用| SKIP[跳过]
  DET -->|缺 / 占位空壳| TYPE{"templatable?"}
  TYPE -->|是·可模板| AUTO["template-copy / merge / install<br/>（自动落地）"]
  TYPE -->|否·项目专属| PROJ["organize → derive → author<br/>（整理/推导/访谈，禁伪造）"]
  AUTO --> VER["④ 复验 + 失败回滚"]
  PROJ --> VER
```
- **一句话安装**：把 `ai-coding-workflow-setup/` 复制进 skills 目录，在项目里说"安装这套工作流"。
- 新东西要覆盖 = 往 manifest 加一行，流程零改动。

---

## 6. 你会用到哪些工具

| 工具 | 角色 | 状态 |
|---|---|---|
| AGENTS.md / CLAUDE.md | L1 常驻规范与地图 | 每项目一份 |
| superpowers | L2 计划/执行/TDD | 保留（已装） |
| openspec | L2 前向 spec（大/需求驱动改动） | 采用 |
| feature-spec | L3 后向域设计沉淀 | 保留 |
| docs/conventions + linter + CI | 规范三道闸 | 每项目接 |
| 安装器 skill | 一键装/迁移/整理 | 复制即用 |
| spec-kit | —— | 不用（太重、重叠） |

---

## 7. 不同工作，用不同的力度（别一刀切）

| 工作类型 | 该上 | 不该上 |
|---|---|---|
| 公司业务系统**框架升级** | 全套，重点 L0 + 偏离度复核 | —— |
| **在运行项目日常开发** | L0 + L1 + 轻 L2 + 遵守度抽查 | 重 spec |
| **AI 技术预研** | 仅 L1（轻）；事后 ADR | 前置 spec、规范负担 |
| **demo 课题** | L1 + 轻计划 | 规范强制、偏离度 |
| **运维工具** | 仅护栏（别动生产） | 几乎所有流程 |

---

## 8. 换工具 / 换设备还能用吗

- **可平移**（价值都在这）：`docs/conventions`、`scripts/lint-one.sh`、linter 配置、`AGENTS.md`、`openspec/`、CI。换 Codex/通义灵码/Cursor 直接带走。
- **要换**（薄外壳）：Claude 的 hook → 换成对方的等价机制（Cursor 用 glob 规则、Codex 原生读 AGENTS.md）。
- **不变**：`mvn verify` / CI 必过与工具无关，永远兜底。

---

## 9. 名词速查（给同事）

- **hook（钩子）**：工具在固定时刻（你发消息/AI 改文件前后/收工）自动跑的脚本。注入靠它、拦截靠它。
- **linter / 检查器**：自动对照规则给代码挑错（Checkstyle=Java、ESLint=JS、ruff=Python…）。
- **架构测试**：检查结构/依赖规则（"A 模块不许依赖 B"），如 ArchUnit。
- **CI 必过（required check）**：合并前服务器自动跑检查，不过不许合——平台强制，不靠人记得。
- **openspec / feature-spec**：前者写"要建什么"（前向），后者扫代码记"现在怎么搭的"（后向）。
- **manifest**：安装器的"期望终态清单"，逐项探测缺啥补啥。
- **Harness**：让 AI 能本地自验证的工程环境（本地能跑、能测、能看结果）。

---

> 反馈/改进：本规程是活的——遇到 AI 反复犯的错，就把它固化成一条规范（A 桶→编译进 linter），下次自动拦。这套"踩坑→固化→自动防"的闭环，才是它真正变强的方式。

---

## 附：静态图（PNG，贴 wiki / IM 用）

> 上面的 Mermaid 在 GitHub / IDE / Obsidian 自动渲染；下面是同款 PNG（2x 高清），方便贴进不渲染 Mermaid 的地方（Slack / 企业微信 / 钉钉 / Confluence）。源在 `guide-assets/*.html`，改完跑 `bash guide-assets/regenerate.sh` 重生成。

### 五层体系
![五层体系](guide-assets/01-five-layers.png)

### 规范怎么被遵守：三道闸 + 兜底
![三道闸](guide-assets/02-three-gates.png)

### 运行时全流程
![运行时全流程](guide-assets/03-runtime-flow.png)

### 安装器 manifest 驱动
![manifest 安装](guide-assets/04-manifest-install.png)
