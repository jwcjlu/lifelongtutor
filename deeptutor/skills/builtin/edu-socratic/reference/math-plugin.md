# 数学插件（Math plugin）

v1 唯一学科插件：在 Core 状态机之上，规定如何拆**概念检查点**、如何挂误区选项、何时调用 `math_check.py`，以及 `problem` 字段约定。协议总览见 [protocol.md](./protocol.md)。

---

## problem 字段

| 字段 | 必填 | 说明 |
|------|------|------|
| `text` | **是** | 题目陈述（Markdown 或纯文本均可，由调用方渲染）。 |
| `answer` | **是** | 标准最终答案字符串（与 `math_check --expected` 一致，如 `"2.5"`）。Agent 开局应先自解，再用校验器复核。 |
| `grade_band` | 否 | 学段标签，如 `junior`。 |
| `image_note` | 否 | 无图时的图形说明，或「见图：…」的文字描述，补全 `text` 未画出的信息。 |

Schema 不允许 `problem` 上额外字段。

---

## 概念检查点（checkpoints）：3～6 个，不含终验

开局由题解推导 **3～6 个概念 checkpoint**，覆盖审题到关键中间结论，**不要把「最终数值对不对」做成 checkpoint**。

推导原则：

1. **审题 / 条件**：识别已知、未知、图形关系（漏条件 → `missed_condition`）。
2. **方法 / 定理**：选对公式或性质（选错 → `wrong_formula`）。
3. **关键中间量**：如先求斜边、半周长等（可在回合中用校验器核中间表达式，仍属概念掌握，不是单独「终验 checkpoint」）。
4. **不要**添加 id 类似 `cp_final_answer` 的检查点；最终对错只通过 **`action=check`** 回合完成。

每个 checkpoint：`id`（稳定英文 snake）、`label`（对孩子友好的短句）、`status` 初始一般为 `pending`，第一个为 `active`。

---

## 三角形斜边中线例题：推荐 checkpoint 列表

题目（与 fixtures 一致）：直角三角形 ABC，∠C=90°，AC=3，BC=4，CD 为斜边中线，求 CD。标准答案 `2.5`。

| id | label | 概念焦点 |
|----|--------|----------|
| `cp_hypotenuse` | 用勾股定理求斜边 AB | 中间量 AB=5 |
| `cp_median_def` | 认出 CD 是斜边 AB 上的中线 | 几何角色，非算术 |
| `cp_median_theorem` | 斜边中线等于斜边的一半 | 定理应用 |
| `cp_compute_cd` | 由 AB 推出 CD 的算式 | 代数到 `5/2`，仍可在 check 前用 probe 确认式子 |

共 4 个概念点；全部 `mastered`/`taught` 后，再发 **`action=check`**：「CD 的长度是多少？」终验数值。

---

## 最终答案：仅通过 action=check

- 概念 checkpoints 全部完成后，使用 **`action=check`**，`prompt` 明确要最终量（如 CD）。
- 孩子可用短文本或选项；Agent 将自称答案与 `problem.answer` 比较。
- 若启用 sympy：对孩子给出的表达式跑 `math_check.py`（见下），并把 `session.validators.status` 设为 `used`；不一致则 **`outcome.final_correct=false`**，且**不得** `status=completed`（见 protocol）。
- 校验器不可用（`skipped`）时，协议可继续，但 Agent 须在 `validators.reason` 中说明，且不假装已机器核验。

---

## 可视元素（数学插件 · 推荐 type）

通用 `figure` 纪律见 [visual-guide.md](./visual-guide.md)。数学题**优先带图**；下列 `elements[].type` 为 v1 推荐（开放词表，未列出的 type 不拒收）：

| type | 常用属性 | 用途 |
|------|----------|------|
| `point` | `id`, `label`, `x`, `y`（可选） | 顶点 |
| `segment` | `id`, `from`, `to` | 边 / 辅助线 |
| `angle` | `id`, `at`, `rays`, `label` | 已知角 / 所求角 |
| `label` | `id`, `text`, `at` | 旁注 |
| `number_line` / `mark` / `arrow` | 位置与方向 | 行程、数轴 |
| `axes` / `curve` | 范围、表达式说明 | 函数草图 |
| `bar` / `region` | 比例、着色 | 分数 / 面积 |
| `sketch` | `text` | 抽象关系（如 A+B=C+D） |
| `image_ref` | `note` | 指向原题插图某区域 |

几何题：`problem.figure` 放底图；各 Turn 用 `base: "problem"` + `highlight` 标出本问焦点（对顶角、∠B 等）。

---

## 误区 id 与 diagnosis 标签

选项上的 `misconception_id` 必须是下列之一（与 `diagnosis_delta.tags` 共用词典的子集）：

| misconception_id / 标签 | 含义 | 典型选项文案 |
|-------------------------|------|----------------|
| `missed_condition` | 漏读条件或图形关系 | 「不用看直角」 |
| `wrong_formula` | 公式或定理用反、用错 | 「用面积公式求 CD」 |
| `endpoint_error` | 端点、范围、谁是斜边等取值错误 | 「AB=7」 |
| `unit_error` | 单位混淆或忘单位 | 「2.5 厘米」当题目无单位时若判错 |
| `idk` | 「我不会」 | 固定选项 |
| `other_misconception` | 其他误解 | **必须**在 delta 写 `note` |

**仅出现在 diagnosis、不在 misconception_id 上的标签**（`scripts/tags.py` → `DIAGNOSIS_TAGS`）：

| 标签 | 用途 |
|------|------|
| `mastered` | 该检查点已掌握 |
| `taught` | 已讲解后放行 |
| `needs_clarification` | 短文本无法归类，阻塞推进 |
| `conflict` | 选项与短文本矛盾，以文本为准 |

完整集合：

```text
mastered, taught, needs_clarification, conflict,
missed_condition, wrong_formula, endpoint_error,
unit_error, idk, other_misconception
```

---

## math_check.py：何时调用、如何调用

脚本路径：`skills/edu-socratic/scripts/math_check.py`。在 skill 根目录或 `scripts/` 下执行均可。

行为摘要：

- 有 sympy：比较 `--expected` 与 `--actual`（可含 `sqrt`、分数等），stdout 为 JSON `{ "ok", "status", "label"?,"reason"? }`；不等时进程退出码 `2`。
- 无 sympy：`status=skipped`，`ok=true`，退出码 `0`；会话应记 `validators: { "status": "skipped", "reason": "sympy_not_installed" }`。

### 开局：复核标准答案

Agent 自解后，可用心算结果与 `problem.answer` 交叉验证：

```bash
python scripts/math_check.py --expected "2.5" --actual "5/2"
```

### 回合中：中间量（概念 checkpoint）

当孩子给出中间结论（如 AB=5），在诊断时可选调用：

```bash
python scripts/math_check.py --expected "5" --actual "sqrt(3**2+4**2)" --label AB
```

```bash
python scripts/math_check.py --expected "5" --actual "6" --label AB
```

`--label` 仅写入 JSON 便于日志，不参与比较逻辑。中间量对错应影响 `diagnosis_delta`（如 `wrong_formula` / `endpoint_error`），**不**替代 `action=check`。

### 终验：最终答案

`action=check` 回合内，对孩子最终作答：

```bash
python scripts/math_check.py --expected "2.5" --actual "5/2"
```

```bash
python scripts/math_check.py --expected "2.5" --actual "3"
```

任一次成功使用且 `ok=false` 时：设置 `validators.status=used`，`outcome.final_correct=false`，禁止 `completed`。

也可在代码中 `from scripts.math_check import check_answer` 直接调用（与 CLI 同语义）。

---

## 与 Core 的衔接清单

1. Start：写 `problem` + 3～6 概念 `checkpoints` + `validators`（未跑则 `skipped`）。
2. Loop：选项 `misconception_id` 映射上表；澄清规则见 protocol。
3. 全部概念点完成后：`probe`/`hint`/`explain` 不再用于新点，改 `check` 终验。
4. End：写 `outcome`；若用过校验器且终验失败，保持诚实状态，不标 `completed`。

---

## 相关文件

- `scripts/math_check.py`、`scripts/tags.py`
- `tests/test_math_check.py`
- `tests/fixtures/session_minimal_valid.json`、`session_clarify_ok.json`