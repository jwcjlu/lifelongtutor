# 搞懂前可视化契约

设计真源：[docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md](../../../docs/superpowers/specs/2026-12-12-edu-learn-then-explain-design.md) §2

## 三层分工（摘要）

| 层 | 负责 | 不负责 |
|---|---|---|
| `figure`（[edu-socratic](../../edu-socratic/SKILL.md) schema 真源） | 关系、焦点 `highlight`、caption、渐进元素 | 颜色/字体装饰 |
| **板书皮肤**（本文件） | 按 `board_style` 把 edge / aux / key 语义色用于聊天 SVG | 完整 tray / HUD / 猫头鹰 DOM、音轨 |
| 对话通道 | 同一 `figure` + 主题色出 SVG | 与 JSON 无关的第二套图 |

**渐进硬规则**（能画关系必须带图、`highlight` 跟问、变淡无关、禁运镜）见 [edu-socratic/reference/visual-guide.md](../../edu-socratic/reference/visual-guide.md)。本文件**只**约定「皮肤怎么上色」，不重复渐进纪律。

## 板书皮肤色板（`fig.roles`）

聊天里的几何/示意 SVG 用上表三列；**不要**在追问阶段复刻 `themes.js` 里的 tray、stick、rail、HUD、`OWL` 等完整 DOM。

权威来源：`skills/edu-math-video/lesson/engine/themes.js` 各主题的 `fig.roles`。若引擎色漂移，以该文件为准并回写本表。

| style | edge | aux | key | 学段默认 |
|---|---|---|---|---|
| chalk | `#efeee6` | `#94d6ff` | `#ffe36e` | 其他 |
| lab | `#a9b3c2` | `#58c4dd` | `#ffd166` | 高中立体/函数 |
| whiteboard | `#1f3a93` | `#1b8a3a` | `#e03131` | 初中 |
| notebook | `#343a40` | `#1971c2` | `#e8590c` | 小学/初一 |

### 语义用法（追问 SVG）

- **edge / given**：题干已有边、已知量轮廓。
- **aux**：本步辅助构造、引导线、次要标注。
- **key**：当前问题焦点、所求角/边、本回合 `highlight` 对应元素。

`board_style` 写入 `session.json` 元数据；用户可改。会话结束若出片，同一风格 → `lesson.json` 的 `meta.style`（见 [session-to-lesson.md](./session-to-lesson.md)）。

## 相关

- [flow.md](./flow.md) — 一问一停与边界
- [edu-socratic/reference/visual-guide.md](../../edu-socratic/reference/visual-guide.md) — `figure` 字段与几何渐进