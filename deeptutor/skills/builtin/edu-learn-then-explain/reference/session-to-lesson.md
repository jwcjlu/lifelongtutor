# session → lesson 映射

设计真源：[docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md](../../../docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md) §3

**触发：** 苏格拉底 `session.json` 为 `completed` 或 `capped`，且用户选择完整讲解视频。  
**不触发：** 用户直达 `edu-math-video`（明确出片、不经追问）— 跳过本文件与 `mapping_notes.json`。

## 映射表

| session 信号 | lesson 写法 |
|---|---|
| checkpoint **`mastered`** | 对应 beat **压缩**：约 1 句或合并进短 beat；`beats` 建议 ≤2 |
| checkpoint **`taught`** / 误区多 | 对应 beat **加长**；优先引用 `outcome.explanation_fragments` |
| `meta.board_style` | `lesson.json` **`meta.style` 必须一致**（与追问阶段皮肤相同） |
| `problem` + 答案 | `meta.answer` 取自 `outcome.final_correct` 或 `problem.answer`；**`intro` 仍读原题**（`intro_from_problem: true`） |
| session 各回合 **`figure`** | 图形尽量对齐 session 结构与 `highlight`；可合并到 scene，勿凭空改关系 |
| **缺** `explanation_fragments` | 仍可出**完整讲法**；个性化伸缩降级为「无伸缩」— 不因缺片段拉长或省略 beat |

## checkpoint ↔ beat

- **默认：** 按 `session.checkpoints[]` **顺序 1:1** 与 lesson 的 beat/scene 成组（`checkpoint_id` 稳定对齐）。
- **可合并：** 连续多个 **`mastered`** 可并入同一 scene 的短 beat，避免碎屏。
- **`taught`：** 单独成组，且 **≥2 beats**（展开讲清误区或推导）。
- 禁止在实现计划外自造平行结构；合并须能在 `mapping_notes.json` 里逐行说明。

## Agent 工作流

1. 读完已校验的 `session.json`（`validate_session.py`）。
2. 起草 **`mapping_notes.json`**（见下方必填字段）。
3. 运行 **`python scripts/check_mapping_notes.py mapping_notes.json`** → 必须 `OK`。
4. 再写 **`lesson.json`**（遵循 [edu-math-video/SKILL.md](../../edu-math-video/SKILL.md)）。
5. 进入 **edu-math-video**（预览 → 用户要才 MP4）。

`check_mapping_notes.py` 是书写清单，**不是** lesson 编译器；它不读 `session.json` 全文，只防漏字段与明显篇幅矛盾。

### `mapping_notes.json` 必填

| 字段 | 说明 |
|---|---|
| `session_id` | 与 session 一致 |
| `board_style` | 追问阶段皮肤 |
| `meta_style` | 拟写入 `lesson.meta.style`，**须与 `board_style` 相同** |
| `intro_from_problem` | 必须为 `true`（intro 读原题） |
| `checkpoint_beats` | 非空数组；每项 `checkpoint_id`、`status`、`beats`（int ≥1）、可选 `note` |

`status` 取值与 session checkpoint 一致：`mastered` \| `taught` \| `pending` \| `active`。

## 示例

见 [examples/angle-b/](../examples/angle-b/) — 五年级求 ∠B 的 `mapping_notes`（完整 session 可后补）。

## 相关

- [flow.md](./flow.md) — 结束后只问一次出片、中途坚持出片走 `capped`
- [visual-contract.md](./visual-contract.md) — `meta.style` 与板书色一致