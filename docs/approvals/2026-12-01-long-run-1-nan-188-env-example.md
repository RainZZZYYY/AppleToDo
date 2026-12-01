# 批次审批 1/1 · NAN-188 .env.example（2026-12-01 闲时跑 20261201-1）

> 批次：`long-run/20261201-1` 全部 2 个 commit（b536147 + 本文档自身的入库 commit）· 对应任务：NAN-188
> 分支：`long-run/20261201-1`（自 main `9a93895` 线性生长）· 状态：**通过（2026-12-01）**

> 背景：collab 规范 v1.4「长任务无人值守」首次实跑验证——owner 不在场，由平台闲时队列触发、本会话全自动执行，本批交付同时承担验证「无人值守是否被审批卡住」的取证。

## 〇、运行概况

| 项 | 内容 |
|---|---|
| run-id / 启动模式 | 20261201-1 / 闲时跑（开跑时刻 2026-12-01 02:39:25，deadline 03:19:25，未触线） |
| 权限模式读数 | `yolo`——登记时会话读数 `yolo`；开跑后在主代理 shell 重跑 `session-mode.sh` 仍输出 `yolo`（exit 0） |
| 运行期间被审批卡住 | **没有**——全程所有工具调用（Bash 命令、文件读写、2 个审查子代理、1 个验收子代理）均直接返回结果，无一次审批弹窗、无一次调用被拒绝或挂起等待人工批准；v1.4 的「登记时显式传 `permissionMode: "yolo"`」得到证实 |
| 对外动作 | 零写入：未 push、未合并、未开 PR；Linear 只读（NAN-188 状态未动，待签核后按项目 AGENTS.md 更新）；未触发 CI |

## 一、commit 明细

### b536147 · chore(env): 新增 .env.example（集成测试开关模板）（NAN-188）

- 仓库根新增 `.env.example`，10 行：8 行注释 + 1 空行 + 1 行空值键 `APPLETODO_INTEGRATION_TESTS=`（等号后留空）。注释含用途（集成测试开关：置 1 启用 5 个用例，未设置经 XCTSkipUnless 跳过）、ADR-0003 决策 4 约束（仅本地执行、不进 CI、写 iCloud 的 AppleToDoTests 日历/清单、teardown 自清理）、行内注入运行示例（Swift 无标准 .env 加载器）
- 未改任何已有文件（README、CHANGELOG、.gitignore、测试代码均未动；`.gitignore` 的 `!.env.example` 例外已随 ed17f64 / NAN-176 就位，新文件直接被跟踪）
- 门禁：`scripts/gate.sh` 共跑 3 次（改动前基线 / 首版改动后 / P2-1 修正后），均 exit 0——`Executed 29 tests, with 5 tests skipped and 0 failures`（5 skipped 恰为未设开关时跳过的 5 个集成用例，与文件用途自洽）
- 审查轨迹：T2 双审（A1 正确性 + A3 一致与安全，两个新起只读 reviewer 并行），**第 1 轮收敛，零 P0/P1**。A1：9 条声明逐一实际取证（grep / cat / git check-ignore / Package.swift 等）全部为真，报 2 条 P2；A3：对 collab file-management §1.5、项目 AGENTS.md、ADR-0003、.gitignore 逐项对账 11 项全部一致，密钥扫描零命中（`od -c` 验证等号后确为空）
- P2 处置：**P2-1 采纳**——注释「测试写入 iCloud 的 AppleToDoTests 日历」补为「日历/清单」，对齐 ADR-0003 原文（测试同时写事件日历与提醒清单），提交前修正并复跑门禁；**P2-2 未采纳**——「首次运行弹权限框」提示不加，测试文件头注释（第 4 行）已注明，模板保持精简，记 backlog
- 已知限制 / 复核点：无。纯文本模板，无运行时行为变化；门禁三次均为缓存热态（秒级）

### （本文档自身的入库 commit）· docs(approvals): 闲时跑 20261201-1 批次审批文档

- commit ② 仅新增本文件；hash 无法自含（文档先于自身 commit 写成），见 `git log`
- 拟用提交信息：`docs(approvals): 闲时跑 20261201-1 批次审批文档（NAN-188）`

## 二、blocked 清单与卡点

无。全部步骤按计划走完：运行前检查 → 基线门禁 → 写文件 → T2 审查（1 轮收敛）→ P2-1 修正 → commit ① → 本文档 → verifier 验收 → commit ②。

## 三、附带决策

1. **审查先于提交**：按 lanes §1.3 流水线「执行 → 审查 → verifier → 提交」的顺序，改动先过 T2 再落 commit，避免返工引入 amend（改写历史需 owner 确认，无人值守禁做）；批次文档（commit ②）是汇总与签核载体本身，不进 T2 审查范围，由 owner 审批。
2. **P2 处置**见 commit 明细（P2-1 采纳、P2-2 记 backlog）。
3. **「唯一环境变量」口径**：A3 注记——`scripts/gate.sh:9` 的 `DEVELOPER_DIR` 是工具链变量（带默认值、指向 Xcode），非项目 env 契约，不登记进模板；与 collab file-management §1.5 实例列只登记 `APPLETODO_INTEGRATION_TESTS` 的口径一致。
4. **CI 与 push**：本分支门禁绿；合并进 main 后的 push 由 owner 批准后进行（lanes §1.4），push 触发 CI 预期绿（改动不涉及 Swift 代码）。

## 四、合并方式

分支自 main `9a93895` 线性生长、main 在此期间无新提交，建议快进合并：

```sh
git checkout main && git merge --ff-only long-run/20261201-1
```

- 若审批前 main 已前进：改用常规 `git merge`（产生合并 commit）或先 rebase 再快进，由 owner 定。
- 驳回备选：整批驳回 = 不合并，分支保留待议（删除分支 `git branch -D long-run/20261201-1` 属不可逆操作，需 owner 确认后执行）；仅驳回文档 commit 而保留 b536147 = `git checkout main && git cherry-pick b536147`，差异在本节注明。

## 五、审批记录

| 项 | 内容 |
|---|---|
| 结论 | 通过 |
| 意见 | owner 于 2026-12-01 凌晨会话内批准（「通过」）；随后 `--ff-only` 合并进 main（`9a93895..7ea84ce`），合并后门禁复跑绿 |
| 日期 | 2026-12-01 |
