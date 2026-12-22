# 可视引导（通用 Visual Guide）

苏格拉底追问**能画清的关系就优先用图**，不要只靠文字选项。本文件定义**学科无关**的 `figure` 约定；具体元素词表由插件扩展（数学见 [math-plugin.md](./math-plugin.md) §可视元素）。

Schema：`schema/figure.schema.json`。可出现在：

- `problem.figure` — 题干底图
- `turns[].figure` — 本回合焦点图（可 `base: "problem"` 继承底图）
- `teaching.figure` / `outcome.explanation_fragments[].figure` — 讲解用图

---

## 双通道

| 通道 | 谁用 | 内容 |
|------|------|------|
| **JSON `figure`** | 任意调用方 / 下游渲染器 | **真源**：结构化 elements + highlight + caption |
| **对话渲染** | 聊天里的 Agent | 根据同一 `figure` 画出 **SVG 或 ASCII**（或表格/示意），并点明 highlight |

有自研渲染器的产品可忽略聊天里的图，只读 JSON。无渲染器时，至少展示 `caption` + `highlight` 文字。

---

## 教学纪律

1. **能可视化则先图后问**：对顶角、数轴、面积分割、函数升降等，先给出焦点图，再问一句。
2. **`probe` / `hint`：图 + 一个问题就停**（不要在问题后再塞标准答案）。详见 [teaching-discipline.md](./teaching-discipline.md)。
3. **highlight 跟随脚手架**：hint 高亮关键关系；explain 可画出对应关系或等式两侧。
4. **非图形题可不带 `figure`**；一旦带了，应有 `caption` 或非空 `elements`/`highlight`，避免空壳。

## 几何 / 可画关系：渐进处理（硬规则）

1. 能画清关系的检查点：发出 `probe`/`hint` 前必须带非空 `figure`（`caption` 或 `elements`/`highlight`）；纯符号代数可豁免。
2. 使用 `problem.figure` 作底图；后续回合用 `base: "problem"`（或上一图 id）叠元素，不要每回合重画无关部分当唯一焦点。
3. `highlight` 必须对应当前这一问；hint 加深焦点，explain 可画出对应关系。
4. 可通过省略元素或 `notes`（如 `dim: [...]`）示意「变淡无关部分」；渲染方应尊重。
5. **禁止**在追问阶段要求连续动画运镜、滑动重合、展开扇形——那些属 `edu-math-video` / handdrawn。

---

## `figure` 字段（Core）

| 字段 | 说明 |
|------|------|
| `id` | 可选，稳定 id，供他处引用 |
| `kind` | 粗分类提示：`geometry` \| `number_line` \| `axes` \| `bar` \| `flow` \| `set` \| `table` \| `sketch` \| `image` \| `other` |
| `caption` | 人话说明「这张图在看什么」；渲染失败时的兜底 |
| `base` | `"problem"` 表示叠在 `problem.figure` 上；或其它 figure `id` |
| `elements` | 声明式图元数组；每项至少有 `type`（**开放词表**），可选 `id`；其余字段由插件定义 |
| `highlight` | 本回合焦点：element `id` 或 typed ref（如 `angle:A`） |
| `notes` | 可选渲染提示（缩放、视角等） |

调用方**不认识**某个 `elements[].type` 时：忽略该元素的几何细节，仍应尽量尊重 `caption` / `highlight`。

---

## 插件如何扩展（不改 Core）

在插件文档中列出推荐 `type` 与必填属性即可，例如：

| 场景 | `kind` | 常用 `type` |
|------|--------|-------------|
| 平面几何 | `geometry` | `point`, `segment`, `angle`, `label` |
| 数轴/行程 | `number_line` | `axis`, `mark`, `arrow` |
| 函数 | `axes` | `axes`, `curve`, `point` |
| 分数/面积 | `bar` | `bar`, `region`, `label` |
| 任意示意 | `sketch` | `sketch`（自由 `text`/`path` 说明） |
| 原题插图 | `image` | `image_ref`（裁剪区域说明） |

v1 **数学插件**先把几何 / 数轴常用 type 写进 math-plugin；其它 kind 允许出现，校验器不做类型白名单拒绝。

---

## 最小合法例子（通用 sketch）

```json
{
  "kind": "sketch",
  "caption": "左右两边表示同一关系：左边 A+B，右边 C+D",
  "elements": [
    { "type": "sketch", "id": "eq", "text": "A+B = C+D" }
  ],
  "highlight": ["eq"]
}
```

## 几何回合例子（继承底图）

```json
{
  "id": "fig_vertical",
  "kind": "geometry",
  "base": "problem",
  "caption": "交叉处上下两个角是对顶角",
  "elements": [
    { "type": "angle", "id": "ang_aob", "at": "O", "rays": ["OA", "OB"], "label": "∠AOB" },
    { "type": "angle", "id": "ang_cod", "at": "O", "rays": ["OC", "OD"], "label": "∠COD" }
  ],
  "highlight": ["ang_aob", "ang_cod"]
}
```
