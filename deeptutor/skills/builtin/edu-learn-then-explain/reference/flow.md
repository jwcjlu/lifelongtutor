# edu-learn-then-explain — 产品流

设计真源：[docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md](../../../docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md)

## 架构

```
用户带题进来
        │
        ▼
  edu-learn-then-explain（编排）
        │
        ├─ 追问搞懂 ──► edu-socratic
        │                 · 一问一停，依反馈分支
        │                 · 板书皮肤 + figure 渐进处理
        │                 ▼
        │              session.json (completed|capped)
        │                 ▼
        │              问：要不要完整讲解视频？（仅一次）
        │                 ├─ 要 ──► session→lesson 映射
        │                 │         └─ edu-math-video（预览 → 可选 MP4）
        │                 └─ 不要 ──► 结束
        │
        └─ 直接完整讲解 ──► edu-math-video（现行流程，无 session 个性化）
```

**编排负责**：何时问意图、调谁、可视化契约、session→lesson 篇幅指引。  
**不负责**：回合状态机（socratic）、排版/TTS/渲染（video）。

## 意图表

| 用户意图 | 做法 |
|----------|------|
| 带着做 / 追问 / 搞懂 / 按反馈讲 | `edu-socratic`；**不再**重复 socratic 开局意图确认 |
| 做讲解视频 / 出片 / 上传 | `edu-math-video` |
| 含糊（「讲一下这题」） | 先问二选一；不开 session、不出片，直到用户选定 |

## 一问一停（硬纪律）

编排层与 socratic 共用同一条纪律，Agent 每回合必须遵守：

1. 每回合**只抛一个问题**（可配焦点 `figure`）。
2. 同条消息：不给标准答案、不问第二个问题。
3. 收到孩子作答后，再决定下一动：`probe` / `hint` / `explain` / 推进检查点 / `check`。
4. 违反视为协议违规；修回合后再继续。

口令与脚手架细节见 [edu-socratic/reference/teaching-discipline.md](../../edu-socratic/reference/teaching-discipline.md)。

## 结束后只问一次出片

- 触发条件：`session.json` 状态为 **`completed`** 或 **`capped`**。
- 动作：问一句「要不要完整讲解视频？」
- 选 **否**：保留 `session.json`，任务结束；不自动 TTS、不调用 `make.mjs`。
- 选 **是**：按 [session-to-lesson.md](./session-to-lesson.md) 生成 `lesson.json`，进入 `edu-math-video`。

## 直接完整讲解路径

1. 用户明确要讲解视频 / 出片 / 发给家长，或含糊意图分支中选「直接完整讲解」。
2. 不建苏格拉底 session，不做 session→lesson 映射。
3. 完整遵循 [edu-math-video/SKILL.md](../../edu-math-video/SKILL.md)（第 0 步配音 → 解题 → lesson-flow / handdrawn-flow）。

## 错误与边界

| 情况 | 处理 |
|------|------|
| 意图含糊 | 只问意图二选一；不开 session、不出片 |
| 口令 `just tell me` /「直接告诉我」 | **仅对当前问题**退出追问：本回合可 `explain`+`teaching`，按 `taught`/`mastered` 规则推进或终验；**不是**整局立刻 `capped`，也不是跳过全部剩余检查点。整局仍须落到可校验的 `session.json`（含已有 fragments） |
| 苏格拉底**未结束**就要「完整讲解视频」 | 先说明还可继续追问，或对当前卡点用 `just tell me`；若用户**坚持立刻出片**：将 session 标 **`capped`**（必要时先 **`summarize`** 补全 `outcome` / `explanation_fragments`），**省略**「要不要完整讲解？」二次确认，直接走 session→lesson 映射 + `edu-math-video`；不要求把剩余 probe 问完 |
| session 缺 `explanation_fragments` | 仍可出完整讲法；个性化降级为「无伸缩」 |
| 几何题连续无 `figure` | 编排层视为失败；先补图再问 |
| 违反一问一停 | 协议违规；修回合后再继续 |

## 相关文档

- [visual-contract.md](./visual-contract.md) — 搞懂前 `figure` + 板书皮肤
- [session-to-lesson.md](./session-to-lesson.md) — 检查点 → beat、`meta.style` 沿用