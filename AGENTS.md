# AppleToDo 协作规范

本文件是本仓库的强制协作规范，agent 会话自动加载，人工协作者也应遵循。

## 项目使命

个人日程规划中枢：从 Linear 任务与自然语言输入收集待办，经 AI 规划写入苹果系统日历/提醒事项（EventKit），经 iCloud 全端同步。详见 [PRD](docs/PRD.md)。

## 核心原则

1. **EventKit 是唯一写入层**（ADR-0001）。所有日程数据必须落到系统日历/提醒事项，不自建存储。
2. **简洁工程化**：只写当前需要的东西。禁止无现实用途的抽象层、防御性校验、哈希/完整性冗余、占位框架。依赖最小化：Core 零依赖；CLI 壳仅 swift-argument-parser（ADR-0006）。
3. **决策留痕**：agent 可自行做技术决策，但每个非常规决策必须落一篇 ADR（docs/adr/）。

## Git 规范

- 远端：GitHub 公开仓库（origin，MIT 协议；SSH 专属密钥路由，与 Gitee 账号隔离）；CI 在每次 push 运行。分支策略见下「协作规范与项目变量」。
- Conventional Commits：`type(scope): 中文摘要`（类型前缀、技术名词、`Refs` 等关键记录保留英文），正文用中文说明动机，尾注引用任务 `Refs: NAN-xxx`（owner 要求，2026-11-05 起）。
- 提交门禁：涉及 Swift 代码时 `scripts/gate.sh` 必须通过（build → lint → test，步骤与 CI 一致，lint 工具未装则跳过并提示；脚本自行选好工具链，agent 的非交互 shell 可直接跑）。

## 协作规范与项目变量

遵循 collab 工作流规范（`~/Projects/agent-lab/collab/workflow/README.md`）。日常协作的默认规矩（互动态、issue 归属）已在用户级 `~/.zcode/AGENTS.md`，本文件只声明项目变量与特有规则（这两处文件只在本机可达；读不到时，按本文件写明的规则执行）：

- **GATE**：`scripts/gate.sh`（说明见上「提交门禁」）——涉及 Swift 代码时必须通过（T0，先于任何审查）。
- **分支策略**：日常直推 main——门禁、审查（T2 起含验收）通过后 commit 并 push；重大或实验性变更走短分支 + PR（CI 先行验证）。
- **审查**：按规范 `roles.md` §3 分级（T0–T3，收敛即停；读不到规范时按 ADR-0008「决策」第 2 条的分级摘要执行）；T1 小改免 verifier。审查只读：审查 agent 不修改文件、不执行 git 写操作。
- **信息源**：Linear 项目 AppleToDo（Nankai 团队，key NAN；`P-NAN-4`）；类型：代码项目（Swift / SPM）。
- 原「3 个 agent × 至少 3 轮」提交前审查协议自 2026-11-30 起由上述分级审查取代（ADR-0008）。

## 安全

- 密钥只存 macOS Keychain（服务名 `com.appletodo.llm`），严禁写入仓库、文档、日志或代码。
- 日历/提醒事项的写操作：agent 先跑 dry-run、自检没问题再真写，不再向 owner 逐条确认（owner 2026-12-03 定，取代原「明确确认后才真实写入」）；只有删除类操作执行前仍要确认。细则与回复格式见 appletodo skill。

## Linear 维护

- 任务状态由 agent 维护——限 owner 指派、agent 着手执行的任务：开工置 In Progress，验收通过置 Done 并附证据；采集登记新 issue 时不改已有状态、不代做处理决定。
- Issue 编号在对应 commit 中引用（`Refs: NAN-xxx`）。
