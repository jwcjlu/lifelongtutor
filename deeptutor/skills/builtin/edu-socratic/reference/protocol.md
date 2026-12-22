# edu-socratic 回合协议（Core）

本文定义学科无关的苏格拉底会话状态机、`session.json` / Turn 字段语义，以及调用方主循环。数学学科见 [math-plugin.md](./math-plugin.md)。**可视引导**见 [visual-guide.md](./visual-guide.md)。**教学纪律**（意图护栏、一问一停、收窄再讲、口令）见 [teaching-discipline.md](./teaching-discipline.md)。

Schema 权威来源：`schema/session.schema.json`、`schema/turn.schema.json`、`schema/figure.schema.json`。运行时约束另由 `scripts/validate_session.py` 强化部分规则。

---

## 可视引导（优先用图）

- **能画清的关系就用图**，再追问；不要把本可用图表达的关系只写成纯文字选项。
- `figure` 是**学科无关**槽位；JSON 为真源，Agent 发问时还应渲染 SVG 或 ASCII。
- `probe` / `hint`：展示焦点图后 **只留一个问题** 并等待作答（见教学纪律「一问一停」）。
- 细节见 [visual-guide.md](./visual-guide.md)。

---

## 脚手架与收窄（与教学纪律对齐）

同一概念点推荐：

```
probe → hint（收窄）→（可选再一轮收窄）→ explain
```

约 **2～3 次**失败后再 `explain`；不要一错就讲。`explain` 后仍不会 → `taught` 前进。`mastered` 需站得住的正确作答；刚听完讲解复读正确选项时慎标 `mastered`。

用户口令 `just tell me` / `show progress` / `harder` / `easier` 的语义见 [teaching-discipline.md](./teaching-discipline.md)。

---

## 状态机：Start → Loop → End

```mermaid
stateDiagram-v2
  [*] --> Start
  Start --> Loop: 生成 checkpoints，status=active，发出首个 probe
  Loop --> Loop: 回收作答 → 诊断 → 更新 session → 下一 Turn
  Loop --> End: 满足 completed 或 capped
  End --> [*]
```

| 阶段 | 职责 |
|------|------|
| **Start** | 解析题目 → Agent 自解（数学可选 `math_check`）→ 写入 `problem`、3～6 个概念 `checkpoints`、空 `diagnosis`、初始 `validators` → `status=active` → 对第一个（或当前 `active`）检查点发出 `action=probe`。 |
| **Loop** | 调用方展示上一 Turn → 收集 `response` → Agent 填写本 Turn 的 `diagnosis_delta`、`checkpoint_updates`、`next_action`，追加到 `turns[]`，必要时更新 `diagnosis.active` / `history`。若未结束，把**下一** Turn（或同一 Turn 的 outbound 半部）交给调用方。 |
| **End** | 写入 `outcome`、最终 `status`（`completed` \| `capped`），可选运行 `validate_session.py`。 |

---

## 动作（action）与脚手架阶梯

合法 `action` 枚举（**无** `clarify`）：`probe` \| `hint` \| `explain` \| `check` \| `summarize`。

### 按概念检查点（checkpoint）

针对**当前** `status=active` 的检查点，同一概念点只**升级**脚手架，不空转（升级前优先收窄，见上节）：

```
probe → hint → explain
```

| action | 含义 |
|--------|------|
| `probe` | 开放式追问；出站消息一问一停。 |
| `hint` | 收窄范围、暴露矛盾，仍要求作答；一问一停。 |
| `explain` | 讲解该检查点（通常在多轮失败后）；配合 `teaching`；若仍不会可标 `taught` 并前进。 |

孩子**掌握**当前概念后：通过 `checkpoint_updates` 将该点标为 `mastered`（或经 `explain` 后标 `taught`），下一概念点变为 `active`，再从其 `probe` 开始。

### 概念点全部完成之后

- **`check`**：专门验证**最终数值/表达式答案**（不是 checkpoint）。见 math-plugin。
- **`summarize`**：会话触顶 `capped` 时可用最后一轮收束；也可在收尾阶段简短总结。

全局顺序概括为：

```
（每个 checkpoint：probe → hint → explain）× N
→ check（终验）
→（若 capped）summarize
```

---

## 澄清回合（needs_clarification）

当短文本无法归类到误区标签时，在本 Turn 的 `diagnosis_delta.tags` 中加入 **`needs_clarification`**，并将该标签放入 `diagnosis.active`，**阻塞**检查点推进与脚手架升级。

**下一 Turn 约定：**

1. **`action` 必须为 `probe`**（不是独立 `clarify` action）。
2. **`prompt` 只澄清**上一句孩子话的含义，**不推进、不升级**当前 checkpoint。
3. **计入 `max_turns`**（澄清回合与普通回合一样占额度）。
4. **`validate_session.py` 强制：**上一 Turn 若打出 `needs_clarification`，则**紧邻的下一 Turn** 必须 `action=probe`，且 **`checkpoint_updates` 必须为空**（不得出现任何检查点状态变更；比「禁止 mastered/taught」更严）。

孩子给出可归类作答后：从 `diagnosis.active` 移除 `needs_clarification`，再按正常脚手架决策继续。

### 两回合最小示例（不清 → 澄清 probe）

**Turn 0** — 孩子答看不懂：

```json
{
  "action": "probe",
  "prompt": "你认为斜边 AB 是多少？",
  "accepts_text": true,
  "response": { "text": "不太明白题目" },
  "diagnosis_delta": {
    "tags": ["needs_clarification"],
    "checkpoint_id": "cp_hypotenuse"
  }
}
```

**Turn 1** — 仅澄清，无 `checkpoint_updates`：

```json
{
  "action": "probe",
  "prompt": "哪一部分不清楚？是图形里的字母还是已知条件？",
  "accepts_text": true
}
```

完整样例见 `tests/fixtures/session_clarify_ok.json`。

---

## diagnosis.active 与 diagnosis.history

| 字段 | 语义 |
|------|------|
| **`diagnosis.active`** | 当前仍**生效**的诊断标签集合（如阻塞用的 `needs_clarification`）。回合结束时由 Agent 根据 `diagnosis_delta` 合并/清除。 |
| **`diagnosis.history`** | 按回合追加的**审计轨迹**：每项含 `turn_index`（从 0 起）、`tags`，可选 `note`。用于复盘「哪一回合打了什么标签」，不必与 `active` 一一对应（例如 `mastered` 可记入 history 而不长期留在 active）。 |

推荐做法：每处理完一 Turn，将 `diagnosis_delta` 并入 `history`；再更新 `active`（澄清阻塞、冲突标记等）。

标签枚举与 `scripts/tags.py` 中 `DIAGNOSIS_TAGS` 一致；`other_misconception` 在 delta 或 history 中**必须**带非空 `note`（validator 校验）。

---

## 选项与短文本冲突

若同一 Turn 同时有 `choice_id` 与 `text`，且二者暗示不同误区：

- **以短文本为准**做诊断与记分。
- 在 `diagnosis_delta.tags` 中加入 **`conflict`**，可选 `note` 说明冲突点。

---

## 结束条件：completed vs capped

### `status = completed`

同时满足：

1. 每个 `checkpoints[]` 的 `status` 为 **`mastered` 或 `taught`**（validator 在 `completed` 时检查）。
2. `outcome` 为对象，且 **`outcome.final_correct === true`**。
3. **协议硬规则（数学）：** 若本会话曾将 `validators.status` 设为 **`used`**（即实际跑过 `math_check.py` 且 sympy 可用），且终验答案与 `problem.answer` **不一致**，则**禁止**标 `completed`（应保持 `active` 继续纠错，或诚实标错并调整 `outcome.final_correct`）。

### `status = capped`

- 回合数达到 **`max_turns`**（默认 12），或最后一 Turn 为 **`summarize`**（validator：`len(turns) >= max_turns` 或末动作为 `summarize`）。
- 仍须写出完整 `session.json`（含 `outcome`、各检查点真实状态、`explanation_fragments`）。
- `active` 状态下 `len(turns)` 不得大于 `max_turns`。

### `outcome`

- 进行中：`outcome: null`。
- 结束时：对象，含 `final_correct`、`scaffold_counts`（各 action 计数，结构自由）、`explanation_fragments[]`（`text` 必填，可选 `checkpoint_id`）。

---

## Session 字段语义（对齐 schema）

| 字段 | 类型 / 约束 | 语义 |
|------|-------------|------|
| `id` | string | 会话唯一标识。 |
| `subject` | string | 学科；数学为 `math`。 |
| `status` | `active` \| `completed` \| `capped` | 全局状态，见上文。 |
| `max_turns` | integer ≥ 1，默认 12 | 最大回合数（含澄清回合）。 |
| `problem` | object | 见 math-plugin；`text`、`answer` 必填。 |
| `checkpoints` | array | 本局概念检查点；项含 `id`、`label`、`status`（`pending` \| `active` \| `mastered` \| `taught`）。 |
| `diagnosis` | object | `active[]` + `history[]`。 |
| `validators` | object | `status`: `used` \| `skipped`；可选 `reason`（如 `sympy_not_installed`）。 |
| `turns` | array of Turn | 时间序回合记录。 |
| `outcome` | object \| null | 结束前为 null。 |
| `meta` | object（可选） | 会话级呈现与编排提示；见下节。 |

### Session meta（`meta`）

可选顶层对象，当前仅允许 `board_style`：

| 字段 | 类型 | 语义 |
|------|------|------|
| `board_style` | `chalk` \| `lab` \| `whiteboard` \| `notebook` | 板书/白板视觉风格。省略时由**编排器**按 `problem.grade_band`（学段）推断默认，不由 `validate_session.py` 填默认值。 |

`meta` 中不得出现未定义键；非法 `board_style` 由 `scripts/validate_session.py` 拒绝。

### 编排进入（跳过意图确认）

当调用方已通过 **edu-learn-then-explain** 完成意图路由（用户已明确进入苏格拉底追问/讲解路径），编排器应**跳过** [teaching-discipline.md](./teaching-discipline.md) 中的开局意图确认话术，**直接进入 Start**：解析题目、写入 `problem` / `checkpoints` / `diagnosis` / `validators`、`status=active`，并对首个检查点发出 `action=probe`。可在 Start 时写入 `meta.board_style`（或留空由编排器按学段推断）。

## Turn 字段语义（对齐 schema）

| 字段 | 必填 | 语义 |
|------|------|------|
| `action` | 是 | 本回合 Agent 对孩子的动作类型。 |
| `prompt` | 是 | 对孩子说的话。 |
| `accepts_text` | 是 | 是否接受短文本作答。 |
| `choices` | 否 | 2～4 个选项；每项 `id`、`label`，可选 `misconception_id`（误区子集，见 math-plugin）。 |
| `teaching` | 否 | `explain` 时常用：`checkpoint_id` + `text`。 |
| `response` | 否 | 孩子侧：`choice_id` / `text`（Loop 中由调用方填入后再归档）。 |
| `diagnosis_delta` | 否 | 本回合诊断增量：`tags` 必填；可选 `checkpoint_id`、`note`。 |
| `checkpoint_updates` | 否 | 对 `checkpoints` 的状态补丁列表 `{ id, status }`。澄清下一回合必须省略或 `[]`。 |
| `next_action` | 否 | 建议的下一动作，供调用方或 Agent 规划用。 |

---

## 调用方主循环（伪代码）

```text
session ← load_or_start(problem)          # Start：checkpoints + status=active
while session.status == "active":
    if session.turns 为空或有上一 response 已处理:
        # Agent 根据协议生成「下一问」或当前 outbound Turn
        turn ← agent_next_turn(session)
        append turn to session.turns（若尚未追加 outbound）
    present turn.prompt / choices to child
    child_reply ← UI.collect()
    attach child_reply to session.turns[last] as response
    session ← agent_apply_response(session, child_reply)
        # 更新 diagnosis_delta, checkpoint_updates, diagnosis.active/history
    if len(session.turns) >= session.max_turns:
        session.status ← "capped"
        optional finalize with action=summarize
    elif all checkpoints mastered|taught and final check passed:
        session.outcome.final_correct ← true
        session.status ← "completed"
    save session.json

if session.status in (completed, capped):
    agent_finalize_outcome(session)       # fragments, scaffold_counts
validate_session(session)                 # 可选，退出码非 0 则先修
```

---

## 相关文件

- `schema/session.schema.json`、`schema/turn.schema.json`
- `scripts/validate_session.py`、`scripts/tags.py`
- `tests/fixtures/session_clarify_ok.json`