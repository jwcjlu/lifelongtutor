# edu-learn-then-explain v1 验收清单

真源：[docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md](../../../docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md) §成功标准 1–6。

**Dry-run 说明（2026-12-12）：** 根据当前文档与自动化测试勾选；未勾项为缺口或仅人工验收。

---

## 成功标准

- [x] **1. 含糊请求先问意图** — `SKILL.md` 意图护栏、`reference/flow.md`；不默认出片。
- [x] **2. 追问路径一问一停** — `SKILL.md` + `edu-socratic/reference/teaching-discipline.md` / `protocol.md` 写明每回合单问、依反馈分支。**缺口：** 无 pytest 断言回合文案纪律。
- [x] **3. 可画关系题的关键 probe/hint 有焦点图变化** — `reference/visual-contract.md`、`edu-socratic/reference/visual-guide.md`；`validate_session` 对空 `figure` 有测。**缺口：** 无自动化校验「渐进显形 / highlight 跟问」是否满足。
- [x] **4. 苏格拉底结束后只问一次完整讲解视频** — `SKILL.md` §追问路径；`capped` 中途出片见 `flow.md` 错误表。**缺口：** 流程靠 Agent 遵守，无端到端测试。
- [x] **5. 选出片：篇幅与风格映射** — `reference/session-to-lesson.md`；`scripts/check_mapping_notes.py`（`meta_style`↔`board_style`、`mastered` beats≤2、`taught` beats≥2）；`tests/test_check_mapping_notes.py` 覆盖合法样例与 style 不一致。**缺口：** pytest 未单独断言 mastered/taught beats 违规；无 session→lesson 编译器/E2E。
- [x] **6. 明确只要讲解视频时直达 video** — `SKILL.md` §直接完整讲解；`edu-math-video/SKILL.md` §与 edu-learn-then-explain。

---

## 建议人工抽检

1. 含糊话术 → 是否只问二选一、未自动建 lesson 项目。
2. 几何例题一局苏格拉底 → 抽查 2～3 个 `probe`/`hint` 的 `figure` 是否相对上回合有可见变化。
3. `examples/angle-b/mapping_notes.json` → `check_mapping_notes.py` 为 `OK`，对照写出来的 `lesson.json` 篇幅是否符合表。
4. 明确「做个讲解视频」→ 不经过 `session.json`，直接进入 `edu-math-video` 第 0 步。

---

## 自动化回归

```powershell
cd skills/edu-socratic; $env:PYTHONPATH="."; python -m pytest tests -q
cd ../edu-learn-then-explain; $env:PYTHONPATH="."; python -m pytest tests -q
```