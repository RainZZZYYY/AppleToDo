---
name: appletodo
description: 当用户想查看、创建、修改、删除日历事件或提醒事项（含"日程安排/规划/待办/提醒我/周规划"类意图）时，用 appletodo CLI 操作系统日历与提醒事项（EventKit，iCloud 同步）。Use for any calendar/reminders/schedule intent.
---

# appletodo 日程管理

## 执行环境

- 仓库：`~/Projects/personal/AppleToDo`（`swift run` 在纯 CLT 下可用；`~/.zshrc` 里的 `DEVELOPER_DIR` 只在交互终端生效，agent 会话不带——提交门禁走 `scripts/gate.sh`，脚本自己选工具链）
- **直连优先**：`swift run --package-path ~/Projects/personal/AppleToDo appletodo <命令>`
- **Terminal 兜底**：直连报「未获得日历/提醒事项权限」（accessDenied，后台环境无 GUI 归属被系统静默拒绝）时，自动改走 Terminal 通道（Terminal.app 已获授权；本机已启用「干净退出即关窗」偏好）：

```bash
osascript -e 'tell application "Terminal" to do script "sleep 1; swift run --package-path /Users/rainz/Projects/personal/AppleToDo appletodo <命令> > /tmp/appletodo_out.log 2>&1; echo EXIT=$? >> /tmp/appletodo_out.log; exit"'
# 等 EXIT= 出现后读 /tmp/appletodo_out.log（热缓存约 10 秒）；尾接 exit 自动关窗
# ⚠️ 转义：AppleScript 字符串里的 <命令> 中 shell 双引号必须写成 \"（如 add-reminder \"牙医\" ...），否则 osascript 直接语法错误
# ⚠️ 开头的 `sleep 1;` 不能省：Terminal 窗口刚起时会吞掉第一个字符（swift → wift）；也别用 `cd ~/…`，同样会被吞
# ⚠️ 多条命令或带条件逻辑时不要在 AppleScript 里写循环——引号绕不开、编译不过。写进临时脚本（/tmp/xxx.sh），Terminal 只执行 `zsh /tmp/xxx.sh 参数`
```

## 命令速查

| 命令 | 用途 | 示例 |
|---|---|---|
| `today` / `list [--date yyyy-MM-dd]` | 查某天事件 + 全部未完成提醒 | `list --date 2026-11-08` |
| `add-event <标题> --at <时间> [--duration 分] [--notes ...]` | 新建事件（默认 60 分钟） | `add-event "牙医" --at "2026-11-08 15:00" --duration 90` |
| `add-reminder <标题> [--due <时间>] [--notes ...]` | 新建提醒（截止可省略） | `add-reminder "买书" --due "2026-11-09"` |
| `move <id> --at <时间>` | 事件改期（保时长） | `move <id> --at "2026-11-08 16:00"` |
| `complete <id>` | 完成提醒 | |
| `edit-event <id> [--title] [--notes] [--duration]` | 改事件字段（未传不变；notes 空串=清空） | |
| `edit-reminder <id> [--title] [--notes] [--due / --no-due]` | 改提醒字段（--no-due 清除截止） | |
| `delete-event <id>` / `delete-reminder <id>` | 删除 | |

通用旗标：`--json`（机器输出，ISO8601；错误也输出 `{"error":...}` 到 stderr，退出码 1）；`--dry-run`（全部写命令演练不落盘；新增类命令免任何权限，直连可用）。
日期格式：`yyyy-MM-dd HH:mm` 或 `yyyy-MM-dd`（纯日期按 00:00）。**相对时间（明天/下周三）由你换算为绝对时间再执行。** 只给日期没给时间：默认当天 14:00，同一天第 2 条 15:00、第 3 条 16:00（间隔 1 小时）；默认时间已经过了就不记到过去，先问。

## 安全规则（强制）

1. **创建前查重**：先 `list`，发现同类条目（标题相近/时间重叠）不建，直接报告已有的那条
2. **先演练、agent 自检、再真写，不向 owner 确认**（owner 2026-12-03 定）：每个写操作（含改期/改字段）都先跑 `--dry-run`，对着演练结果自检——标题/备注与要求一致、时间换算正确、已查重、改期的 id 对得上目标条目、只动要求的字段。自检没问题就去掉旗标真写，演练结果不用展示；有任何不对就不执行，直接报告
3. **删除仍需确认**：`delete-event` / `delete-reminder` 执行前复述目标条目（标题 + 时间 + id 末 8 位），确认后才执行；不确认就停
4. **多条写操作可以在一次任务里连续执行**，每条单独输出，失败的单独报告
5. **id 只取自 `--json` 输出**：禁止从人类模式文本行解析 id（排版不稳定）
6. **AppleToDo 之外日历/清单的事件**（如「课程表」）CLI 够不着（只读写 AppleToDo 自己的日历和清单，NAN-197）：需要时写一次性 EventKit 脚本经 Terminal 通道跑，同样先演练后真写、不确认

## 回复格式

日程类任务（记提醒、改时间、移课）做完只回固定格式，不加额外说明、不问「还要不要」：

```
已写入：「<标题>」，截止<今天 / 明天 / 日期 MM-DD> **HH:mm**，id `<前 8 位>-…-末 8 位>`。

<当天 N 条，从 HH:mm 起每小时一条：>

| 时间 | 事项 |
|---|---|
| HH:mm | … |
```

当天有课就补一句（如「晚上 20:30–22:00 是机器人规划课」）。改期类第一行用「已改好：「<标题>」，截止改为 …」。

只有特殊情况才多说：查重发现已有同条目、默认时间已过要问、dry-run 自检没过、写失败、日期/时间有歧义。AppleToDo 项目本身的完善（代码、skill、issue）不适用，照常回复。

## 输出解读（`--json`）

- list：`{"date", "events": [{id,title,start,end,notes}], "reminders": [...]}`；时间 ISO8601（UTC），展示给用户时转为本地时间
- 变更命令：返回落库后的完整实体（id 为 EventKit 规范标识）
- dry-run：实体外包 `"dryRun": true`；`notes` 里的 `[AppleToDo]` 首行是系统自动附加的溯源标记（ADR-0002），不用特意说明
- 错误：`{"error": {...}}`——notFound(id 不存在)/invalidRange(时间非法)/accessDenied(走 Terminal 通道)/noWritableTarget。**注意：权限检查先于 id 查找**——无权限环境下错误 id 也报 accessDenied
