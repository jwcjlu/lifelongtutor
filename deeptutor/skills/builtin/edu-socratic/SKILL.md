---
name: edu-socratic
description: >-
  Use when the user wants Socratic tutoring / 苏格拉底追问 / drill-to-mastery on a
  problem (especially math) with learner answers driving the next question,
  producing structured session.json. Prefer figures when relations can be drawn.
  Trigger: teach/tutor/quiz this problem, 追问, 按反馈讲解. Not for one-off
  "what's the answer" / "explain X" — answer those briefly unless the user wants a session.
metadata:
  tags: teaching, k12, edulab
---

# edu-socratic：苏格拉底追问 → session.json

## 是什么 / 不是什么

**是**：针对一道题，按孩子的作答逐步追问（probe → hint → explain），诊断误区，最后终验答案，产出结构化的 `session.json`（检查点、诊断、回合、outcome）。**能可视化的关系优先用图引导**（通用 `figure`，不限几何）。v1 唯一学科插件是**数学**。

**不是**：不渲染视频、不做完整板书/书籍 UI 引擎。下游（如 `edu-math-video`、`edu-math-book`）可读 `session.json`（含 `figure` / `explanation_fragments`）自行渲染。聊天场景下 Agent 应用 SVG/ASCII **示意**同一份 `figure`，这不算「做板书产品」。

## 意图护栏（开局前必做）

| 用户意图 | 做法 |
|----------|------|
| 要追问 / 辅导做会这道题 / 按反馈讲解 | 进入下方流程，建 `session.json` |
| 只要答案或一句解释 | **短答即可**，不要强行开 session |
| 含糊 | 先问：「直接告诉你，还是用追问带着做？」 |

教学纪律（一问一停、收窄再讲、口令、进度条）见 [reference/teaching-discipline.md](reference/teaching-discipline.md)。

## 目录

```
skills/edu-socratic/
├── SKILL.md
├── reference/protocol.md
├── reference/teaching-discipline.md  # 意图护栏、一问一停、收窄、口令
├── reference/visual-guide.md
├── reference/math-plugin.md
├── schema/session.schema.json
├── schema/turn.schema.json
├── schema/figure.schema.json
├── scripts/validate_session.py
├── scripts/math_check.py
├── scripts/tags.py
├── examples/math-triangle.session.json
└── tests/
```

## Step 0：先自解

1. Agent 先**独立解题**，得到标准答案，写入 `problem.answer`（如 `"2.5"`）。
2. 可选复核（有 sympy 时）：
   `python scripts/math_check.py --expected "2.5" --actual "5/2"`
3. 用过校验器 → `validators.status = "used"`；未跑或无 sympy → `"skipped"` + `reason`（如 `sympy_not_installed`）。不要假装已核验。

## 开局：Start 骨架

```json
{
  "id": "sess_xxx", "subject": "math", "status": "active", "max_turns": 12,
  "problem": { "text": "...", "answer": "2.5" },
  "checkpoints": [
    { "id": "cp_a", "label": "...", "status": "active" },
    { "id": "cp_b", "label": "...", "status": "pending" }
  ],
  "diagnosis": { "active": [], "history": [] },
  "validators": { "status": "skipped", "reason": "not_run_yet" },
  "turns": [],
  "outcome": null
}
```

- 3～6 个**概念** checkpoint，**不含**终验（不要 `cp_final_answer`）。
- 第一个 `active`，其余 `pending`；然后对它发出首个 `action=probe`。

## 回合循环（Turn loop）

1. **能用图则带 `figure`**：写入 JSON，并在对话中渲染 SVG/ASCII；`highlight` 标出本问焦点。几何等**可画清关系**的题须遵循 [reference/visual-guide.md](reference/visual-guide.md)「几何 / 可画关系：渐进处理（硬规则）」——`probe`/`hint` 非空 `figure`、`base: "problem"` 叠焦、禁止追问阶段要求运镜动画。然后展示 `prompt`（可带 2～4 个 `choices`，选项带 `misconception_id`）。**`probe`/`hint` 问完即停**——同条消息不给标准答案、不问第二问。若经 **edu-learn-then-explain** 分流进入，跳过开局意图确认（见 teaching-discipline §1）。
2. 收集 `response`（`choice_id` / `text`），追加到 `turns[]`。
3. 诊断，写 `diagnosis_delta.tags`，并入 `diagnosis.history`，更新 `diagnosis.active`。含糊/半对 → 继续追问，不替孩子补全没说出口的结论。
4. 脚手架：`probe → hint（可再收窄 1 轮）→ 约 2～3 次失败后再 explain`；掌握标 `mastered`（刚听完讲解就答对 → 优先 `taught` 或换角度再测一次）。讲解后仍不会 → `taught` 前进。
5. 特殊规则：
   - **短文本无法归类** → `needs_clarification`；下一回合必须 `action=probe`、`checkpoint_updates` 为空。澄清计入 `max_turns`。
   - **选项与文本冲突** → 以文本为准，加 `conflict`。
   - `other_misconception` 必须带非空 `note`。
6. 全部概念点 `mastered`/`taught` 后，`action=check` 终验。

动作枚举仅 `probe | hint | explain | check | summarize`（无 `clarify`）。

**口令（随时）：** `show progress` / `just tell me` / `harder` / `easier` — 见 teaching-discipline.md。续跑：交回整份 `session.json`。

## 结束条件

- **completed**：所有 checkpoint 为 `mastered`/`taught`，且 `outcome.final_correct == true`。若校验器 `used` 且终答与 `problem.answer` 不符，**禁止** completed。
- **capped**：回合数达到 `max_turns`，或最后一回合为 `summarize`。仍须写完整 `outcome`（含 `explanation_fragments`）。
- 结束时填 `outcome`：`final_correct`、`scaffold_counts`、`explanation_fragments[]`（讲错误/难点的片段写长，已掌握的写短）。

## 脚本命令

在 `skills/edu-socratic` 下执行：

```powershell
$env:PYTHONPATH="."
python scripts/validate_session.py path/to/session.json     # 通过输出 OK，退出码 0
python scripts/math_check.py --expected "5" --actual "sqrt(3**2+4**2)" --label AB
python -m pytest tests -q
```

交付 `session.json` 前务必跑 `validate_session.py`，非 0 先修。

## 参考

- [reference/protocol.md](reference/protocol.md) — 状态机与字段语义
- [reference/teaching-discipline.md](reference/teaching-discipline.md) — 意图护栏、一问一停、收窄、口令、进度条
- [reference/visual-guide.md](reference/visual-guide.md) — 通用可视引导
- [reference/math-plugin.md](reference/math-plugin.md) — 数学检查点、校验、几何元素
- [schema/session.schema.json](schema/session.schema.json)、[schema/turn.schema.json](schema/turn.schema.json)、[schema/figure.schema.json](schema/figure.schema.json)
- [examples/math-triangle.session.json](examples/math-triangle.session.json) — 完整样例（含冲突、澄清、figure、completed）
