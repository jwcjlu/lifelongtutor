---
name: edu-learn-then-explain
description: >-
  Use when the user wants to understand a problem first (苏格拉底追问搞懂) with optional
  full explainer video afterward, or when intent is ambiguous between tutoring
  (追问辅导) and 讲解视频/出片. Orchestrates edu-socratic then optionally
  edu-math-video via session→lesson mapping. Not a renderer — no TTS, make.mjs, or MP4.
metadata:
  tags: teaching, k12, edulab
---

# edu-learn-then-explain：先搞懂，再可选完整讲解

## 是什么 / 不是什么

**是**：编排层——决定意图分流、何时调用 `edu-socratic` / `edu-math-video`、搞懂前可视化契约、`session.json` → 轻量个性化 `lesson.json` 的映射纪律。

**不是**：不渲染视频、不跑板书构建流水线、不替 socratic 重定义状态机、不替 video 改引擎。

设计真源：[docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md](../../docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md)

## 插件安装（独立包）

本编排 + `edu-socratic` 可作为 marketplace **独立插件**安装（不含出片引擎）：

```
/plugin marketplace add wy51ai/edulab
/plugin install edu-learn-then-explain
```

完整讲解视频是**同伴依赖**：再 `/plugin install edulab`，或环境中已有 `edu-math-video`。说明见 [plugins/edu-learn-then-explain/README.md](../../plugins/edu-learn-then-explain/README.md)。

## 意图护栏

| 用户意图 | 做法 |
|----------|------|
| 带着做 / 追问 / 搞懂 / 按反馈讲 | 进 **edu-socratic**（**跳过** socratic 开局「直接告诉还是追问」意图问，直接 Start + 首问） |
| 做讲解视频 / 出片 / 发给家长上传 | 进 **edu-math-video**（现行流程） |
| 含糊（「讲一下这题」等） | **先问**二选一：追问搞懂 vs 直接完整讲解；不默认出片 |

## 追问路径（苏格拉底 → 可选出片）

1. **board_style 按学段**：小学 `notebook`、初中 `whiteboard`、高中立体/函数 `lab`、其他 `chalk`；写入 session 元数据（与 video 一致），用户可改。
2. **一问一停**：每回合只问一个问题（可配焦点图）；同条消息不给标准答案、不问第二问。依孩子 `choice_id` / `text` 再分支 `probe` / `hint` / `explain` / `check`。纪律细节见 [edu-socratic/reference/teaching-discipline.md](../edu-socratic/reference/teaching-discipline.md)。
3. **渐进 figure**：可画清关系的检查点须有 `figure`；几何按渐进显形 / highlight 跟问 / 变淡无关——见 [reference/visual-contract.md](reference/visual-contract.md) 与 socratic `figure` schema（真源在 socratic，本 skill 不平行定义）。
4. **结束后只问一次视频**：`session.json` 为 `completed` 或 `capped` 后，问一句「要不要完整讲解视频？」选否即结束。
5. **会话中已坚持立刻出片**：若用户中途执意要完整讲解，见 [reference/flow.md](reference/flow.md) 错误表——`capped` + 必要时 `summarize`，**省略**上述二次确认，直接映射出片。
6. **选出片**：按 [reference/session-to-lesson.md](reference/session-to-lesson.md) 写 `lesson.json`（`meta.style` = 追问阶段 `board_style`；`mastered` 压缩、`taught`/误区加长），再执行 **edu-math-video**（预览 → 用户要才 MP4）。

全程遵循 **edu-socratic** 的协议与校验；交付前 `validate_session.py`。

## 直接完整讲解路径

用户意图明确为出片 / 讲解视频，或含糊分支中选「直接完整讲解」→ 只读 **edu-math-video** SKILL，不经个性化 session 映射。

## 目录

```
skills/edu-learn-then-explain/
├── SKILL.md
└── reference/
    ├── flow.md
    ├── visual-contract.md
    └── session-to-lesson.md
```

## 参考

- [reference/flow.md](reference/flow.md) — 架构、意图、一问一停、边界与直达 video
- [reference/visual-contract.md](reference/visual-contract.md) — 搞懂前三层分工与几何渐进规则
- [reference/session-to-lesson.md](reference/session-to-lesson.md) — checkpoint → beat 映射与篇幅伸缩
- [skills/edu-socratic/SKILL.md](../edu-socratic/SKILL.md) — 交互与 `session.json`
- [skills/edu-math-video/SKILL.md](../edu-math-video/SKILL.md) — 预览与可选 MP4