# K12 AI 学习助手 — 架构设计文档

## 项目背景与动机

基于 DeepTutor 的 agent-native 架构，构建面向小学生的 AI 学习助手（类似可汗学院风格）。学生通过可自定义的 AI 老师，以对话方式学习全科内容。产品包含一个 Flutter 学生端 App、一套符合课程大纲的内容体系、以及一个教师形象定制系统。

DeepTutor 已经提供了最核心的能力——自适应掌握度循环（含确定性门控）、生产级 LLM agent 循环、流式 WebSocket 协议、以及插件扩展模型。我们的策略是**扩展而非替代**。

## 目标

1. **有个性的 AI 老师** — 学生可以选择或创建老师形象，包括独特的声音、外观和教学风格。老师的人设贯穿每次互动
2. **课程驱动的自适应学习** — 按年级/学科组织的知识树，配备掌握度门控、间隔重复和进度追踪
3. **适合儿童的 Flutter App** — 触控优先、语音优先、游戏化、对 6-12 岁安全
4. **最大化复用 DeepTutor** — 重用 mastery_path、AgentLoop、WebSocket 协议、可视化和插件系统。新能力以 extension 方式构建

## 非目标（v1）

- 教师/家长后台（v2）
- 离线模式（v2）
- 多学生班级管理（v2）
- 教师自建内容（v2）
- 第三方课程市场（v2）

## 反目标

- 不取代 DeepTutor 的 agent loop 或 capability 协议——只扩展，不分叉
- 不构建新的 LMS——DeepTutor 的 session/turn 模型本身就是课程交付机制
- 不做开放式聊天机器人——每次交互都受课程引导，年龄适配

## 约束条件

- 必须以 DeepTutor 扩展方式运行，不能 fork
- Flutter App 通过现有 WebSocket 协议（v2.0）通信
- 满足中国未成年人保护合规要求
- LLM 成本需控制在消费级定价范围内
- 语音交互延迟需达到对话级别体验（TTFA < 2 秒）
- **多学生同时使用**：不同学生有独立的账号、学习进度、课程教材
- **多教材/多课程体系**：不同学生可能使用不同版本的教材（人教版、北师大版等），每个学生的课程内容和知识点结构可以不同

## 多学生与多教材：现有基础设施分析

DeepTutor 已有完整的**多用户隔离**和**内容空间**机制，我们直接在此基础上构建：

### 已有的多用户隔离体系

**1. 用户身份模型**（`deeptutor/multi_user/models.py`）

已有角色定义：`admin`、`teacher`、`student`、`user`。K12 产品直接使用 `student` 角色。`UserRecord` 包含 id、username、role、avatar、disabled 等字段。`CurrentUser` 携带 `scope: UserScope` 用于路径隔离。

**2. 用户数据物理隔离**（`deeptutor/multi_user/paths.py`）

```
data/                    ← admin 工作区根
├── user/                ← admin 自身数据（设置、配置）
├── users/<uid>/         ← 每用户独立空间（K12 学生每人一个）
│   ├── knowledge_bases/ ← 学生专属知识库（教材内容索引）
│   ├── memory/          ← 学生 L3 记忆（学习偏好、历史表现）
│   ├── sessions/        ← 学生的学习会话
│   ├── settings/        ← 学生个人设置
│   └── notebooks/       ← 学生笔记和题目本
├── partners/<id>/       ← 伙伴（虚拟用户）空间
└── system/              ← 系统级数据（认证、授权、审计日志）
```

每个用户的 session、memory、knowledge base、settings、notebook 天然隔离在各自的 `data/users/<uid>/` 目录下。用户身份通过 `ContextVar<CurrentUser>` 按请求传递，WebSocket 连接在认证后将用户 token 绑定到连接生命周期。

**3. 内容工作空间**（`deeptutor/services/workspace/`）

除了用户级别隔离，DeepTutor 还有 Workspace 概念用于同一用户下的不同使用场景。每个 workspace 有独立的 `content_root` 和 `.deeptutor/data/` 私有存储。知识库标识也在 workspace 范围内：`workspace:<workspace_id>:kb:<name>`。

### 与 K12 产品需求的映射

| K12 需求 | 现有机制 | 使用方式 |
|----------|----------|----------|
| 多学生同时在线 | 每用户独立 `data/users/<uid>/` 空间 | 每个学生一个 `student` 角色账号 |
| 不同学生的进度隔离 | `LearningStore` 已按 path_id 按键操作 | 每个学生的 path_id 指向自己的 workspace |
| 不同教材/课程体系 | Workspace + knowledge base 隔离 | 每个教材版本 = 一个知识库 + 一个课程配置 |
| 学生选教材 | 知识库列表/分配 API（已有 admin grant 机制） | 学生账号分配一个或多个教材知识库 |
| 会话持久化 | SQLite + PocketBase session store（用户级） | 无需修改 |
| 学习记忆（L3） | 用户级 memory store（`data/users/<uid>/memory/`） | 直接使用，存储学习偏好和诊断信息 |

### 教材/课程体系的可配置性设计

每个**教材版本**（如"人教版三年级数学上册"）对应：

1. **一个知识库** — 包含教材内容（课本扫描件/PDF、教师用书、练习题）。按现有 KB 管理机构存储和索引。
2. **一份课程配置 YAML** — 定义该教材的知识树结构（单元 → 知识点 → 掌握度要求）。
3. **一个 persona 集合** — 该教材版本的推荐教师人设（可选）。

学生选择教材后，系统创建该学生在对应教材上的 `LearningProgress`，后续所有 mastery 教学循环在该 progress 上运行。

**教材 vs 课程体系的关系：**

```
课程体系（如"中国义务教育数学 2022 课标"）
├── 人教版 三年级上册
│   ├── 第一单元：时、分、秒
│   │   ├── 知识点：认识秒
│   │   ├── 知识点：时间单位的换算
│   │   └── 知识点：经过时间的计算
│   ├── 第二单元：万以内的加法和减法（一）
│   │   └── ...
│   └── ...
├── 北师大版 三年级上册
│   ├── 第一单元：混合运算
│   │   └── ...
│   └── ...
└── 苏教版 三年级上册
    └── ...
```

每个教材版本的知识树结构可能完全不同（单元划分、知识点顺序、侧重点），所以教材是独立的课程配置实体，而非简单的"同一课标的不同视图"。

## 方案对比

### 方案 A：Fork DeepTutor 后重写（已排除）

Fork 代码库，删除所有与 K12 无关的部分，从零重写教学引擎。

**权衡：** 完全掌控，但永远失去上游更新。仅 mastery 引擎就有约 4000 行经过实战验证的代码。Fork 意味着维护两套代码。

### 方案 B：纯插件方式（已排除）

完全以 DeepTutor 插件形式构建——新 capability、tool、前端页面，不修改任何核心文件。

**权衡：** 解耦干净，但多项 K12 特性需要更深层集成。语音 I/O 需要流式协议的改动。Persona v2 需要认证和资源存储的改动。会被插件沙箱限制。

### 方案 C：能力扩展 + 新建 Flutter 前端（选定）

在 DeepTutor 的 capability registry 中新增 K12 能力（与 mastery_path、course_study 同模式）。构建 Flutter App 作为现有 Web 前端之外的新 API 消费者。最小化修改核心代码（仅 persona 系统扩展、语音管线流式化）。

**权衡：** 与 DeepTutor 核心有适度耦合。但这正是 DeepTutor 自身的设计模式——每个 capability 都是独立管道，插入 orchestrator。我们新增能力的方式与现有 13 个完全一致。

## 代码库关键发现

### Persona 系统（已存在，可直接扩展）

DeepTutor 已有完整的人设系统，不仅仅是 `persona_context` 一个字段：

- **存储方式：** Persona 以 `PERSONA.md` 文件存储，带 YAML frontmatter，路径为 `data/user/workspace/personas/<name>/`
- **两级可见性：** 管理员预设（只读，共享）+ 用户自建 persona（可编辑）。同名用户 persona 会覆盖管理员预设
- **内置预设：** `peer`（学伴）、`teacher`（教师）、`research-assistant`（研究助理）随产品发布
- **会话持久化：** Persona 选择按 session 保存
- **Prompt 注入：** `PersonaService.load_for_context()` 将 persona 正文包装为 `## Active Persona\nEmbody the persona below...`，设置 `context.persona_context`，最终作为 `PromptBlock("persona_style", ...)` 注入系统提示

**对 K12 的意义：** 不需要从零构建 persona 系统。我们扩展现有系统：在 PERSONA.md frontmatter 中新增 K12 相关字段（grade_range、subjects、tone 预设），发布管理员预设的教师 persona，在现有 REST API（`/api/personas`）之上构建 Flutter 教师创建器 UI。

### Skill 系统 + EduHub 技能市场（已存在）

- Skill 是 `SKILL.md` 操作手册，模型通过 `read_skill` 工具按需加载
- EduHub 分类体系已包含 K12 阶段：`preschool`（学前）、`primary`（小学）、`junior-high`（初中）、`senior-high`（高中）
- Skill 支持 `always: true`（强制规则）、`references/`（补充材料）、`requires: {bins: [...], env: [...]}`（能力门控）
- 可通过 EduHub 发布，track 为 `academics`

**对 K12 的意义：** K12 教学方法论可以打包为 skill 并在 EduHub 上发布。"苏格拉底数学导师"skill 指导模型的提问方式；"阅读理解教练"skill 提供基于评分标准的反馈。这就是内容分发渠道。

### WebSocket 协议 v2.0（生产级别，可直接使用）

Turn 生命周期：`queued → running → waiting_input → completed/failed/cancelled`。服务端发送带类型的 `StreamEvent` 对象，每个事件有单调递增的 `seq` 编号。Flutter 需要关注的事件类型：`content`（流式文本）、`tool_call`/`tool_result`（答题卡片与批改结果）、`thinking`（推理过程，可隐藏）、`progress`（阶段/状态更新）、`result`（最终输出）、`done`（turn 结束）。中途交互通过 `submit_user_reply`（答题回复）和 `user_input`（自由输入）实现。断线恢复通过 `resume_from` + `after_seq` 实现。

**对 Flutter 的意义：** 协议完整且自描述。每个 `StreamEvent` 都有 `type` 判别字段。Flutter 客户端将事件类型映射到 UI 更新：`content` → 追加到聊天气泡，带 quiz 元数据的 `tool_call` → 显示答题卡片，`sources` → 显示引用，`done` → 显示"课程完成"状态。

### 音频/语音管线（部分存在，需要流式化改造）

- `audio_overview` capability 生成批处理双人语音（非交互式）
- TTS 适配器覆盖 6+ 供应商：OpenAI、Azure、MiniMax（MiniMax）、Volcengine（火山引擎）、DashScope（阿里百炼）、Gemini
- STT 语音输入：Volcengine、OpenAI 兼容接口、DashScope
- `synthesize_speech(text, voice, response_format)` 是主 TTS 入口

**对 K12 的意义：** TTS 管线已就绪。缺少的是流式 TTS（分块输出而非批处理）和交互式 STT → LLM → TTS 循环。我们构建 `k12_voice` capability，将现有适配器包装在流式协议中。

### Mastery 引擎（完全可复用，零改动）

- 16 个 mastery 工具适用于任意 `LearningProgress` 模型
- 硬性分类型门控：记忆型/程序型 = 0.9 定量阈值，概念型/设计型 = 定性评估（费曼讲解法，由导师判定）
- 间隔重复调度器 `SpacedRepetitionScheduler`
- 题目银行同步，支持复习历史
- 含来源验证的备课证据系统
- 学习者画像系统，含信息收集流程

**对 K12 的意义：** 零改动。我们通过 `K12KnowledgePoint` 扩展 `LearningProgress` 以承载课程元数据，使用完全相同的工具。门控机制、间隔重复、题目注册/批改全部与课程体系无关。

## 系统架构

```
┌─────────────────────────────────────────────────────────────────┐
│                     Flutter 学生端 App                            │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────────────┐  │
│  │  登录    │ │ 学习首页 │ │ 上课页面 │ │  教师创建器        │  │
│  │  认证    │ │          │ │          │ │  (捏脸+选声音)     │  │
│  └──────────┘ └──────────┘ └──────────┘ └────────────────────┘  │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────────────┐  │
│  │ 课程     │ │ 答题卡片 │ │ 个人成就 │ │  设置              │  │
│  │ 浏览器   │ │          │ │ 与徽章   │ │  (家长管控)        │  │
│  └──────────┘ └──────────┘ └──────────┘ └────────────────────┘  │
│                                                                  │
│  WebSocket 客户端  ←→  REST API（session CRUD, persona CRUD）     │
└──────────────────────────────┬──────────────────────────────────┘
                               │ wss://<host>/ws  (协议 v2.0)
                               │
┌──────────────────────────────▼──────────────────────────────────┐
│                     DeepTutor 后端                                │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              TurnApplicationService                         │  │
│  │              TurnEngine → ChatOrchestrator                  │  │
│  └──────────────────────────┬─────────────────────────────────┘  │
│                             │                                    │
│  ┌──────────────────────────▼─────────────────────────────────┐  │
│  │              Capability Registry（能力注册中心）              │  │
│  │  ┌──────────┐ ┌──────────────┐ ┌─────────────────────────┐  │  │
│  │  │ mastery_ │ │ k12_course   │ │ k12_lesson              │  │  │
│  │  │ path     │ │ (继承自      │ │ (继承自 chat loop，     │  │  │
│  │  │ (复用)   │ │  course_study│ │  注入 persona 人设)     │  │  │
│  │  └──────────┘ └──────────────┘ └─────────────────────────┘  │  │
│  │  ┌──────────┐ ┌──────────────┐ ┌─────────────────────────┐  │  │
│  │  │ visualize│ │ k12_voice    │ │ k12_exam_analysis       │  │  │
│  │  │ (复用)   │ │ (交互式      │ │ (试卷诊断→薄弱点→巩固   │  │  │
│  │  │          │ │  TTS/STT)    │ │  计划→间隔重复复习)     │  │  │
│  │  └──────────┘ └──────────────┘ └─────────────────────────┘  │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │              Tool Registry（新增 K12 工具）                   │  │
│  │  k12_curriculum · k12_grade_level · k12_gamification        │  │
│  │  k12_safety_check · k12_teacher_persona · k12_voice_speak   │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

## 组件详细设计

### 1. 新增后端 Capability（能力）

#### k12_course（继承 course_study 模式）

继承 `TurnCapability`，管理 K12 教材选择和课程导航：

```python
class K12CourseCapability(TurnCapability):
    manifest = CapabilityManifest(
        name="k12_course",
        description="K12 教材感知的课程导航与教材管理",
        stages=["sensing", "recommending", "handing_off"],
        tools_used=["k12_textbook_list", "k12_textbook_enroll",
                     "k12_textbook_status", "k12_kp_search",
                     "course_handoff", "rag"],
    )
```

**功能：** 
- 列出可用教材（按年级、学科筛选）
- 学生选择教材后，创建对应的 `LearningProgress` 和 `mastery_path_id`
- 感知学生当前教材、进度，推荐下一节应学知识点
- 通过 handoff 交给 `k12_lesson` 进行教学

与 `course_study` 的关键差异：数据源是教材版本知识树而非任意课程；支持学生同时注册多本教材；教材选择影响后续所有 mastery 教学循环。

#### k12_lesson（继承 mastery_path 模式）

核心教学能力。复用 `mastery_path` 的 `MasteryLoopPipeline`，加入 K12 专用适配：

```python
class K12LessonCapability(TurnCapability):
    manifest = CapabilityManifest(
        name="k12_lesson",
        description="K12 个性化自适应课程",
        stages=["responding"],
        tools_used=[
            *MASTERY_TOOL_NAMES,  # 完整复用 mastery 工具集
            "k12_voice_speak",
            "k12_safety_check",
            "k12_gamification",
            "visualize",          # 图表和动画
        ],
    )
```

**相对 mastery_path 的关键适配：**
- 系统提示由 `persona_context`（教师人设）+ 年级适配语气指南组装
- 备课从 K12 课程知识点提取，而非任意来源
- 出题做年龄适配（更简单的语言、更多视觉选项）
- 每次模型输出通过 `k12_safety_check` 过滤
- 掌握度成就触发游戏化事件

#### k12_voice（语音交互）

交互式 TTS/STT 能力，用于语音优先交互：

```python
class K12VoiceCapability(TurnCapability):
    manifest = CapabilityManifest(
        name="k12_voice",
        description="K12 课程的交互式语音输入输出",
        stages=["listening", "processing", "speaking"],
        tools_used=["k12_voice_speak", "k12_voice_listen"],
    )
```

**架构：**
- STT：Flutter 采集音频 → 通过 WebSocket 以 base64 attachment 发送 → 后端通过 OpenAI Whisper 或 Azure Speech 转写
- TTS：后端将文本转为音频分块，以 base64 编码事件流式推送 → Flutter 顺序播放
- 需要新增流式事件类型，或在现有 `content` 事件中增加 `content_type: "audio/base64"` 元数据

#### k12_teacher_persona（扩展现有 persona 系统）

DeepTutor 已有 persona 系统。我们在此基础上扩展 K12 特有的元数据和教师创建器 UI。

**对现有 PersonaService 的扩展：**
- PERSONA.md 新增 frontmatter 字段：`grade_range`、`subjects`、`tone`、`explanation_style`、`avatar_preset`、`voice_id`
- 新增 REST 端点：`GET /api/personas/presets?grade=3&subject=math`（按条件筛选预设）
- 新增操作：`PUT /api/personas/{name}/avatar`（上传自定义形象资源）

**使用现有 `/api/personas` 接口：**

```
GET    /api/personas                        — 列出所有（已有）
POST   /api/personas                        — 创建自定义 persona（已有）
GET    /api/personas/{name}                 — 获取 persona 详情（已有）
PUT    /api/personas/{name}                 — 更新 persona（已有）
DELETE /api/personas/{name}                 — 删除自定义 persona（已有）
GET    /api/personas/presets?grade=3&subject=math  — 筛选预设（新增）
PUT    /api/personas/{name}/avatar          — 上传自定义形象（新增）
```

**Persona 数据模型：**

```python
class TeacherPersona:
    id: str
    name: str                          # "李老师"、"科学队长"
    is_preset: bool                    # 内置预设 vs 用户自建
    avatar: TeacherAvatar              # 视觉外观
    voice: TeacherVoice                # TTS 语音配置
    style: TeachingStyle               # 提示词工程参数
    subjects: list[str]                # 数学、语文、英语、科学
    grade_range: tuple[int, int]       # (1, 6)
    created_by: str                    # 学生 ID

class TeacherAvatar:
    avatar_type: Literal["preset", "custom"]
    preset_id: str | None              # "teacher_female_01"、"robot_buddy"
    custom_assets: dict | None         # 自定义 2D 形象精灵/动画
    primary_color: str                 # #FF6B6B
    secondary_color: str               # #4ECDC4

class TeacherVoice:
    provider: Literal["azure", "openai", "elevenlabs"]
    voice_id: str                      # "zh-CN-XiaoxiaoNeural"
    speaking_rate: float               # 0.9（对小朋友稍慢）
    pitch: float                       # 1.0

class TeachingStyle:
    tone: Literal["encouraging", "playful", "calm", "energetic"]
    explanation_style: Literal["story_based", "example_driven", "visual", "step_by_step"]
    language_complexity: Literal["simple", "moderate"]  # 词汇难度
    use_emoji: bool                    # 是否在文本中使用表情符号
    praise_frequency: Literal["high", "moderate", "low"]
    humor_level: Literal["high", "moderate", "low"]
```

tone 取值说明：`encouraging`（鼓励型）、`playful`（幽默型）、`calm`（温和型）、`energetic`（活力型）
explanation_style 取值说明：`story_based`（故事化）、`example_driven`（举例驱动）、`visual`（视觉化）、`step_by_step`（逐步推导）

**提示词组装：** `TeachingStyle` + `TeacherPersona.name` → 注入为 `UnifiedContext` 中的 `persona_context`。系统提示中生成如下块：

```
你是{teacher.name}，一位{style.tone}的小学老师。
你的教学风格是{style.explanation_style}。使用{style.language_complexity}词汇，
适合{grade}年级学生。
当学生正确回答时，你以{style.praise_frequency}的热情回应。
{该风格的 few-shot 示例}
```

#### k12_exam_analysis（试卷分析与巩固计划）⭐ 核心差异化功能

这是 K12 产品最区别于普通 AI 学习工具的能力。学生上传考试/练习试卷（拍照或 PDF），系统自动解析题目、映射到教材知识点、诊断薄弱环节、生成个性化巩固计划和复习日程。

**完整流水线：**

```
拍照/上传试卷 → OCR/文档解析 → LLM 逐题提取与分析
     ↓
题目 → 教材知识点映射（通过 k12_kp_search + RAG 匹配教材内容）
     ↓
每道题的对错 × 知识点归属 → 薄弱点热力图
     ↓
错误归因（知识性/理解性/粗心/应用型） + 知识点关联分析
     ↓
生成巩固计划（针对薄弱知识点的复习/练习/重测）+ 间隔重复日程
```

```python
class K12ExamAnalysisCapability(TurnCapability):
    manifest = CapabilityManifest(
        name="k12_exam_analysis",
        description="试卷上传→解析→知识点诊断→巩固计划生成",
        stages=["parsing", "extracting", "mapping", "diagnosing", "planning"],
        tools_used=[
            "k12_exam_parse",       # OCR/文档解析
            "k12_exam_extract",     # LLM 逐题提取
            "k12_kp_search",        # 知识点映射
            "k12_exam_diagnose",    # 薄弱点诊断与归因
            "k12_exam_plan",        # 生成巩固/复习计划
            "mastery_build",        # 将计划写入 mastery_path
            "rag",                  # 检索教材原文辅助判断
        ],
    )
```

**各阶段详解：**

**阶段 1：试卷解析（parsing）**

处理输入类型：
- 拍照上传（JPG/PNG/HEIC）→ 通过 `k12_exam_parse` 工具调用 OCR 服务
- PDF 文件 → 利用 DeepTutor 已有的文档解析管线（`add_documents.py` + MinerU 解析器）
- 已有 `question_extractor.py` 专门处理 MinerU 解析后的试卷 markdown，可直接复用

输出：结构化的题目列表（题号、题型、题目文本、选项、图表引用）

**阶段 2：题目提取与知识点映射（extracting + mapping）**

LLM 对每道题进行：
1. 提炼考查的核心知识点
2. 通过 `k12_kp_search` 在学生当前教材的知识树中搜索匹配的知识点 ID
3. 判断题目难度（easy/medium/hard）
4. 识别题目类型（选择题/填空题/计算题/应用题/开放题）

输出：每道题与教材知识点的对应关系 `[(question_id, kp_id, confidence)]`

**阶段 3：诊断分析（diagnosing）**

对错题进行归因分类，复用 DeepTutor 已有的 `ErrorType` 体系：

```python
# DeepTutor 已有的错误分类（deeptutor/learning/models.py）
class ErrorType(str, Enum):
    KNOWLEDGE_STRUCTURAL = "structural"      # 知识结构性缺陷（根本不会）
    UNDERSTANDING_DEVIATION = "deviation"    # 理解偏差型（学歪了）
    APPLICATION_ERROR = "application"        # 应用错误（会但做错了）
    METACOGNITIVE = "metacognitive"          # 元认知型（不知道自己不会）
```

额外新增 K12 专属维度：
- 粗心/审题失误（careless）—— 小学高频错误类型
- 计算错误（calculation）—— 数学专属
- 时间不足（time_pressure）—— 考试策略问题

诊断输出：
```python
class ExamDiagnosisReport:
    student_id: str
    textbook_id: str
    exam_title: str                    # "三年级数学期中考试"
    exam_date: str                     # "2026-12-15"
    total_score: int
    student_score: int
    accuracy_rate: float               # 整体正确率

    # 按知识点聚合的诊断
    kp_breakdown: list[KpDiagnosis]    # 每知识点的得分率与错误归因

class KpDiagnosis:
    kp_id: str                         # 教材知识点 ID
    kp_name: str                       # "万以内加减法"
    total_questions: int               # 该知识点下题目数
    correct: int
    accuracy: float                    # 该知识点正确率
    errors: list[DiagnosedError]       # 该知识点下的错题详情
    weakness_level: Literal["critical", "moderate", "mild", "mastered"]
    # critical = 正确率 < 50%, moderate = 50-79%, mild = 80-99%, mastered = 100%

class DiagnosedError:
    question_id: str
    question_preview: str              # 题干摘要
    student_answer: str                # 学生的错误答案
    correct_answer: str                # 正确答案
    error_type: ErrorType              # 复用 DeepTutor 错误分类
    error_subtype: str                 # "careless" / "calculation" / "time_pressure"
    related_kps: list[str]             # 关联的前置知识点（链式薄弱）
    suggested_fix: str                 # LLM 生成的针对性建议
```

**阶段 4：巩固计划生成（planning）**

基于诊断结果生成两部分计划：

1. **巩固计划**（立即执行）—— 薄弱知识点的针对性练习
   - 为每个 critical/moderate 薄弱点生成一组练习题目
   - 利用 DeepTutor 已有的 `mastery_build` 工具创建补充学习路径
   - 将错题存入 `question_bank`，标记来源为 "exam_import"

2. **复习计划**（长期维护）—— 基于间隔重复的复习日程
   - 利用已有的 `SpacedRepetitionScheduler` 为薄弱知识点安排复习
   - 按照知识类型（MEMORY=短间隔, PROCEDURE=中, CONCEPT/DESIGN=长）设定复习节奏
   - 生成可追踪的复习任务列表

```python
class ConsolidationPlan:
    diagnosis_id: str
    created_at: float
    immediate_actions: list[StudyAction]    # 立即执行的巩固任务
    review_schedule: list[ReviewTask]       # 间隔重复日程（复用已有 ReviewTask）
    target_complete_date: str               # 建议完成日期

class StudyAction:
    action_type: Literal["relearn", "practice", "retest"]
    kp_id: str
    kp_name: str
    priority: int                          # 1=最高（critical）
    description: str                       # "重新学习万以内进位加法的计算规则"
    suggested_minutes: int
    quiz_count: int                        # 建议练习题目数
```

巩固计划直接写入 `LearningProgress` — 已有的 `mastery_build` 工具可以创建新的知识模块并插入 `modules` 列表，`mastery_revise` 可以修改现有模块的知识点顺序。学生在学习界面看到的巩固内容与正常上课使用同一个 mastery 引擎。

**关键复用点：**

| 阶段 | 复用 DeepTutor 的什么 |
|------|----------------------|
| 试卷解析 | `question_extractor.py`（已有 MinerU 试卷解析 + LLM 题目提取）|
| 文档处理 | `add_documents.py` PDF 解析管线 |
| 知识点映射 | RAG 检索 + k12 教材知识树的 `k12_kp_search` 工具 |
| 错误分类 | `ErrorType` 枚举（4 种错误类型）|
| 题目存储 | `question_bank` 工具（record 动作写入错题本）|
| 学习路径创建 | `mastery_build` 工具（创建补充学习模块）|
| 知识结构编辑 | `mastery_revise` 工具（调整已有路径的知识点顺序）|
| 间隔重复 | `SpacedRepetitionScheduler` + `due_reviews`（自动调度）|
| 掌握度追踪 | `mastery_status` + `LearningProgress`（同一追踪体系）|
| 评估记录 | `AssessmentRecord` + `record_assessment`（统一评估存储）|

**用户流程：**

1. 学生（或家长）在 App 中选择当前教材 → 拍照上传试卷
2. 系统 30 秒内完成解析和诊断（流式展示进度："正在识别题目…" → "正在分析知识点…" → "正在生成诊断报告…"）
3. 展示诊断报告卡片：
   - 成绩概览（分数、正确率、班级/年级排名如可用）
   - 知识点热力图（红黄绿）
   - 每个薄弱知识点的错题详情和 AI 建议
4. 一键生成巩固计划 → 计划写入学习首页的"待完成"列表
5. 学生按计划逐一攻克薄弱点 → 掌握度更新 → 薄弱点变成 mastered

这个功能是 K12 产品相对通用 AI 聊天工具的**核心护城河**——不是简单地问 AI "我哪里不会"，而是将试卷诊断、知识点映射、错误归因、巩固计划、掌握度追踪串联成完整的闭环。

| 工具 | 用途 | 对接系统 |
|------|------|----------|
| `k12_textbook_list` | 列出可用教材（可按年级/学科筛选） | 教材目录 |
| `k12_textbook_enroll` | 学生选择一本教材开始学习 | StudentProfile + LearningStore |
| `k12_textbook_status` | 查看学生在各教材上的学习进度 | StudentProfile |
| `k12_kp_search` | 在教材知识树中搜索知识点 | 教材 YAML 索引 |
| `k12_exam_parse` | OCR/文档解析试卷（拍照或 PDF）| 文档解析管线 + 视觉 LLM |
| `k12_exam_extract` | LLM 逐题提取题目信息和答案 | 题目提取器 |
| `k12_exam_diagnose` | 错题归因、薄弱点热力图、错误分类 | ErrorType + KP 映射 |
| `k12_exam_plan` | 生成巩固计划（练习+复习日程）| mastery_build + SRS |
| `k12_safety_check` | 检查 LLM 输出是否适合学生年龄 | 每次回复前调用 |
| `k12_gamification` | 发放积分、徽章、连续打卡 | 游戏化存储 |
| `k12_teacher_persona` | 加载当前激活的教师人设配置 | 注入到 context |
| `k12_voice_speak` | 将 TTS 音频加入流式播放队列 | 语音管线 |

### 3. 课程与教材数据模型

#### 教材体系设计

每个**教材版本**是一个独立的课程实体，包含知识树结构、关联的知识库、以及可选的教师人设推荐：

```python
class Textbook(BaseModel):
    """一本教材的定义"""
    id: str                              # "pep-math-g3-v1"（人教版数学三年级上）
    name: str                            # "人教版数学三年级上册"
    subject: str                         # "math"
    grade: int                           # 3
    semester: Literal["上", "下", "全"]
    standard: str                        # "cn_curriculum_2022"
    language: str                        # "zh"
    publisher: str                       # "人民教育出版社"
    kb_name: str                         # 关联的知识库名称
    kb_workspace_id: str                 # 知识库所在 workspace
    cover_image: str                     # 封面图 URL
    description: str                     # "适合三年级学生的数学教材..."
    knowledge_tree: list[TextbookModule] # 教材独有的知识树
    recommended_personas: list[str]      # 推荐的教师人设名称列表
    metadata: dict                       # 扩展元数据

class TextbookModule(BaseModel):
    """教材中的一个教学单元"""
    id: str                              # "pep-m3-u1"（unit 1）
    name: str                            # "时、分、秒"
    order: int                           # 排序位置
    knowledge_points: list[K12KnowledgePoint]
    # 每个单元可引用教材 KB 中的具体页面范围
    source_pages: str | None             # "第2-15页"
    source_asset_ids: list[str]          # 教材 KB 中对应的 PDF 页面/图片资源

class K12KnowledgePoint(KnowledgePoint):
    """扩展现有 KnowledgePoint，增加 K12 教材元数据"""
    textbook_id: str                     # 所属教材
    module_id: str                       # 所属单元
    difficulty: int                      # 本年级内难度 1-5
    estimated_minutes: int               # 建议教学时长（分钟）
    prerequisite_grade_kps: list[str]    # 跨年级前置知识点
    visual_aids: list[str]               # 必需的图表、动画
    voice_scripts: list[str]             # TTS 话术模板
    quiz_templates: list[str]            # 适配年龄的出题模板
```

#### 学生选教材与进度隔离

```python
class StudentProfile(BaseModel):
    """学生的 K12 学习档案"""
    user_id: str                         # 对应 CurrentUser.id
    nickname: str                        # 学生在 App 中的昵称
    grade: int                           # 当前年级
    enrolled_textbooks: list[StudentTextbook]  # 已选教材与进度
    active_textbook_id: str | None       # 当前正在学习的教材

class StudentTextbook(BaseModel):
    """学生在一本教材上的学习状态"""
    textbook_id: str                     # 教材 ID
    mastery_path_id: str                 # 对应 LearningProgress 的存储 key
    started_at: float                    # 开始学习时间
    last_studied_at: float               # 最近学习时间
    overall_mastery: float               # 整体掌握度 0-1
    completed_kps: int                   # 已掌握知识点数
    total_kps: int                       # 总知识点数
```

**隔离实现方式：**

每个学生一本教材 = 一个独立的 `mastery_path_id`。`LearningStore.load(path_id)` 和 `.mutate(path_id, ...)` 已经天然按 path_id 隔离学习进度。不同学生的 `mastery_path_id` 指向各自 `data/users/<uid>/` 下的存储，物理隔离。

教材内容以 YAML 文件存储在版本受控的目录中。构建步骤将每个教材内容索引到对应的知识库中供 RAG 检索：

```
deeptutor/k12/curriculum/
└── cn_curriculum_2022/
    ├── math/
    │   ├── pep/                         # 人教版
    │   │   ├── grade_3_a.yaml           # 三年级上册
    │   │   ├── grade_3_b.yaml           # 三年级下册
    │   │   └── ...
    │   ├── bnu/                         # 北师大版
    │   │   └── ...
    │   └── jiangsu/                     # 苏教版
    │       └── ...
    ├── chinese/
    └── english/
```

### 4. Flutter App 模块设计

#### 导航结构

```
App
├── 登录认证（手机号/邮箱 + 未成年人需家长授权）
├── 学习首页
│   ├── 老师问候（动画形象 + "你好，{nickname}！"）
│   ├── 继续学习（上次课程，带教材名称和进度）
│   ├── 连续打卡天数与积分
│   ├── 待完成列表（巩固计划中的任务）
│   ├── 学科卡片（数学、语文、英语、科学）
│   ├── 快速入口：拍照上传试卷
│   └── 可切换当前教材
├── 试卷上传与分析（核心差异化功能）
│   ├── 拍照/相册选择/PDF 上传
│   ├── 选择试卷所属教材
│   ├── 实时分析进度（"正在识别…" → "正在诊断…"）
│   ├── 诊断报告展示
│   │   ├── 成绩概览卡片
│   │   ├── 知识点热力图（红黄绿气泡/网格）
│   │   ├── 错题详情列表（按知识点分组）
│   │   └── AI 学习建议
│   ├── 一键生成巩固计划
│   └── 诊断历史列表
├── 教材选择器
│   ├── 按年级/学科浏览可用教材
│   ├── 教材详情（出版社、目录、知识点数）
│   ├── "开始学习"按钮（创建该教材的学习进度）
│   └── 已选教材列表与进度概览
├── 课程浏览器
│   ├── 当前教材的单元 → 课时树形结构
│   ├── 每课进度指示（未开始/学习中/已掌握）
│   └── 锁定/可学习状态（前置知识点未掌握则锁定）
├── 上课播放器
│   ├── 老师形象（2D 动画精灵）
│   ├── 聊天气泡区域（流式文本）
│   ├── 语音输入按钮（按住说话）
│   ├── 答题卡片（选择题、画图题、朗读题）
│   ├── 白板区域（可视化展示、教材页面引用）
│   └── 课程进度条
├── 教师创建器
│   ├── 预设形象画廊
│   ├── 自定义：面部、服装、声音、教学风格
│   └── 预览（示例对话）
├── 个人成就
│   ├── 徽章与成就
│   ├── 学习统计（各教材掌握度、学习时长）
│   └── 打卡日历
└── 设置
    ├── 教材管理（添加/切换教材）
    ├── 时长限制（家长设置）
    └── 语音设置
```

#### WebSocket 客户端

Flutter App 使用现有 v2.0 WebSocket 协议：

```dart
// 连接
final ws = WebSocket.connect('wss://host/ws');
ws.listen(_handleServerEvent);

// 开始上课
ws.send(jsonEncode({
  'type': 'start_turn',
  'capability': 'k12_lesson',
  'message': '我们继续上数学课吧',
  'session_id': sessionId,
  'grade': 3,
  'subject': 'math',
  'teacher_persona_id': teacherId,
  'attachments': [
    {'type': 'audio', 'base64': audioBase64, 'mime_type': 'audio/webm'}
  ],
  'protocol_version': '2.0'
}));

// 处理流式事件
void _handleServerEvent(Map event) {
  switch (event['type']) {
    case 'content':     // 流式文本 → 追加到聊天气泡
    case 'tool_call':   // 答题卡片 → 展示互动卡片
    case 'tool_result': // 批改结果 → 更新进度
    case 'audio':       // TTS 音频块 → 播放
    case 'done':        // Turn 结束 → 更新 UI 状态
  }
}

// 提交答题
ws.send(jsonEncode({
  'type': 'start_turn',
  'capability': 'k12_lesson',
  'message': '',
  'session_id': sessionId,
  'mastery_card_answer': {
    'question_id': questionId,
    'text': 'B'  // 或自由文本答案
  },
  'protocol_version': '2.0'
}));
```

协议已为这些场景设计好——`StartTurnCommand` 携带 `mastery_card_answer` 用于答题回复，`StreamEvent` 携带 `type: "content"` 用于流式文本。我们只需为 TTS 分块增加 `audio` 内容类型。

### 5. 语音管线

```
学生说话 → Flutter 录音（webm/opus）→ WS 附件发送 → 后端 STT（Whisper / Azure Speech）
→ LLM 生成回复 → 文本进入聊天气泡
→ LLM 回复文本 → TTS（Azure / OpenAI / ElevenLabs，使用 TeacherVoice 配置）
→ 音频分块以 WS 事件流式推送 → Flutter 顺序播放
```

"按住说话"交互设计：
- Flutter 使用 `record` 包采集音频
- 语音活动检测（VAD）裁剪静音
- 音频以 base64 attachment 随 start_turn 发送
- 回复 TTS 可切换开关（设置中可选）

### 6. 宠物养成激励系统

对小学生的激励机制，养宠物的驱动力远超积分和徽章——任务不是"必须完成的作业"，而是"喂饱我的小恐龙/小猫咪"的食物。

#### 核心设计

宠物是学生的学习伙伴，成长完全由学习行为驱动：

```
学习行为 → 获得"食物/道具" → 喂养宠物 → 宠物成长/进化 → 解锁新外观/互动
```

关键原则：
- 宠物**只奖不罚**——不学习宠物不会饿死，但学习了宠物会变开心
- 成长**可视化**——每一步都有反馈（宠物变大、变色、学会新动作）
- **与学科绑定**——数学课养数学龙，语文课养语文猫，英语课养英语鹦鹉。每科一只，鼓励全科均衡
- **社交轻量**——可以看朋友的宠物，但不能比较排名（避免焦虑）

#### 数据模型

```python
class Pet(BaseModel):
    """一只宠物"""
    id: str                              # "pet_xiaoming_math"
    student_id: str                      # 所属学生
    subject: str                         # "math" / "chinese" / "english" / "science"
    species: str                         # "dragon" / "cat" / "parrot" / "rabbit" / "robot"
    name: str                            # 学生给宠物起的名字 "小火"
    
    # ---- 成长 ----
    level: int                           # 1-50
    experience: int                      # 当前等级经验值
    stage: Literal["egg", "baby", "child", "teen", "adult", "mythic"]
    # egg(0)→baby(1-5)→child(6-15)→teen(16-30)→adult(31-45)→mythic(46-50)
    evolved_at: dict[str, float]         # 每次进化的时间戳
    
    # ---- 外观 ----
    appearance: PetAppearance            # 颜色、配饰、特效
    unlocked_skins: list[str]            # 已解锁的外观变体
    
    # ---- 状态 ----
    happiness: int                       # 0-100，学习后增加
    fed_at: float                        # 上次"喂食"时间
    last_interaction: float              # 上次互动时间
    
    # ---- 关联的学科成就 ----
    subject_mastery_count: int           # 该学科已掌握的知识点数
    total_study_minutes: int             # 该学科学习总时长（分钟）
    
class PetAppearance:
    base_color: str                      # "#FF6B6B"
    pattern: str                         # "stripes" / "spots" / "solid"
    accessory: str                       # "glasses" / "crown" / "scarf" / ""
    size: float                          # 0.5-1.5（随 level 增长）
    idle_animation: str                  # "bounce" / "sway" / "float"
    special_effect: str                  # "sparkle" / "glow" / "fire" / ""

class PetAction(BaseModel):
    """宠物的一次互动事件"""
    id: str
    pet_id: str
    action_type: Literal[
        "fed",              # 喂食（完成学习任务）
        "leveled_up",       # 升级
        "evolved",          # 进化
        "new_skin",         # 解锁新外观
        "played",           # 互动玩耍
    ]
    triggered_by: str                    # 触发该事件的学习行为描述
    timestamp: float

class PetStore(BaseModel):
    """学生的宠物集合"""
    student_id: str
    pets: dict[str, Pet]                 # subject → Pet（每科一只）
    pet_food: int                        # 剩余食物数量
    pet_toys: list[str]                  # 已解锁的玩具
```

#### 学习→奖励换算

| 学习行为 | 奖励 | 设计意图 |
|----------|------|----------|
| 完成一次上课（≥10分钟） | +1 食物 | 基本激励，每天学了就有 |
| 正确回答一道题 | +5 经验值 | 鼓励认真答题 |
| 掌握一个知识点 | +50 经验值，可能触发进化 | 重要里程碑 |
| 完成一次试卷诊断 | +3 食物，+30 经验值 | 鼓励自我检测 |
| 连续 3 天学习 | 随机玩具一个 | 养成习惯奖励 |
| 连续 7 天学习 | 稀有外观皮肤 | 大奖，维持长期习惯 |
| 薄弱知识点巩固完成 | +2 食物，+20 经验值 | 鼓励"啃硬骨头" |

换算比控制：每天正常学习（1-2 节课 + 答题）获得约 50-100 经验值。level 1→50 需要约 5000 经验值（约 2-3 个月升满级）。进化阶段 egg→baby 在第一天就能完成（给即时满足感），后续阶段需要更长时间。

#### 进化触发

```
蛋(egg)     → 学习满10分钟即可孵化 →  小动物(baby)
小动物(baby) → 掌握该科第1个知识点    →  幼崽(child)
幼崽(child) → 掌握第5个知识点           →  少年(teen)
少年(teen)  → 掌握第10个知识点          →  成年(adult)
成年(adult) → 掌握第25个知识点          →  神话(mythic)
```

每个阶段的宠物外观有明显变化——不仅变大，还有颜色变化、新增特效。进化时播一段短动画，让学生感受到"我的宠物长大了"。

#### Flutter 端呈现

```
┌────────────────────────────────────────────┐
│        🏠 首页 — 宠物区域                    │
│                                            │
│    ┌──────────┐  ┌──────────┐              │
│    │  🐉 小火  │  │  🐱 喵喵 │              │
│    │  Lv.12   │  │  Lv.8    │              │
│    │  ★★★★☆  │  │  ★★★☆☆  │              │
│    │  [喂食]  │  │  [喂食]  │              │
│    └──────────┘  └──────────┘              │
│                                            │
│    🍖 x3   今天学了2节课，获得了3个食物      │
│    [喂给小火]  [喂给喵喵]                   │
└────────────────────────────────────────────┘
```

点击宠物进入**宠物详情页**：

```
┌────────────────────────────────────────────┐
│         🐉 小火 · 数学龙                     │
│         Lv.12 少年期                        │
│                                            │
│        [ 宠物动画区域 — 2D spine/rive ]      │
│         (点击可以互动，宠物会做动作)          │
│                                            │
│   经验值 ████████░░ 120/200                 │
│   开心值 😊😊😊😊😐 78/100                 │
│                                            │
│   📊 你的数学成就                            │
│   已掌握 5 个知识点 | 学习 320 分钟          │
│                                            │
│   🎨 外观收集                               │
│   ✅ 火焰色  ✅ 星星花纹  🔒 彩虹色          │
│                                            │
│   📜 成长记录                               │
│   12月19日 — 掌握了"万以内进位加法" → 进化成少年│
│   12月15日 — 连续7天学习 → 解锁星星花纹        │
│   12月10日 — 完成期中试卷诊断                 │
│   ...                                       │
│                                            │
│   [🎮 和小火玩]  [🍖 喂食 (x3)]              │
└────────────────────────────────────────────┘
```

#### 宠物商店

用积累的"星星"（稀有货币，连续打卡获得）兑换特殊物品：

```
宠物商店
├── 🎨 皮肤：火焰龙 (10⭐) / 星空龙 (20⭐) / 彩虹龙 (50⭐)
├── 🎀 配饰：眼镜 (3⭐) / 围巾 (5⭐) / 皇冠 (10⭐)
├── 🎪 玩具：皮球 (3⭐) / 飞盘 (5⭐) / 秋千 (10⭐)
└── ✨ 特效：光晕 (10⭐) / 拖尾火花 (20⭐) / 彩虹足迹 (50⭐)
```

#### 与现有系统的集成

| 现有系统 | 集成方式 |
|----------|----------|
| `GamificationState` (积分/徽章) | 宠物系统是 gamification 的升级替代——积分变成食物/经验值，徽章变成进化阶段和皮肤 |
| `k12_gamification` 工具 | 在原有触发点上增加宠物事件：答题正确 → 经验值，知识点掌握 → 检查进化条件 |
| `mastery_status` | 宠物等级通过 `mastery_status` 读取该科知识点掌握数来确定 |
| `k12_archive_status` | 宠物的"成长记录"时间线直接读取学习历程数据 |
| SRS 复习调度 | 到期复习任务在宠物页面显示为"小火饿了，给它喂一点复习吧" |

**新增工具：**

| 工具 | 用途 |
|------|------|
| `k12_pet_status` | 查询学生的宠物集合状态 |
| `k12_pet_feed` | 消耗食物喂养指定宠物（触发经验值和可能的进化） |
| `k12_pet_shop` | 查询/兑换宠物商店物品 |
| `k12_pet_equip` | 为宠物装备皮肤/配饰/特效 |

由于宠物系统是纯前端驱动的计算结果（所有状态由已有学习数据推导，不需要额外 LLM 调用），这四个工具主要用于 Flutter 端读取和更新宠物状态。在教学循环中，AI 老师可以偶尔提到宠物——"你答对了这道题，小火的开心值又涨了！"——但宠物不是教学对话的核心。

### 7. 内容安全

两层过滤：

**输入安全：** 在 LLM 看到学生消息之前，`k12_safety_check` 运行快速分类器（关键词 + 轻量模型），检测个人隐私信息、不当言论、自伤倾向。标记的消息返回预设的安全回复。

**输出安全：** LLM 生成回复后，后处理检查：
- 不适龄内容（暴力、成人话题）
- 个人隐私信息泄露
- 不安全建议

标记的回复替换为安全兜底回复。模型不会看到替换内容——流在事件层面被拦截。

检查运行位置：在 `k12_lesson` capability 内部，作为每轮模型的 `augment_kwargs`，匹配 mastery loop 的输出检查模式。

### 8. 长期学习档案与跨年级积累

这是 K12 产品区别于"用完即走"AI 工具的根本能力。学生在系统中学习数年——从三年级到六年级，从小学到初中——所有数据需要持久化、可追溯、跨年级关联。

#### 现状分析

DeepTutor 已有的数据持久化能力：

| 存储层 | 持久化内容 | 生命周期 | 跨路径可见 |
|--------|-----------|----------|-----------|
| `LearningStore` (SQLite) | 每个 `path_id` 的 `LearningProgress`（知识点、掌握度、答题记录、learning_evidence） | 永久 | 仅本 path |
| `AssessmentRecord` + 题目银行 | 所有答题记录（`question_bank` 工具） | 永久 | 跨 session，可按用户查询 |
| Session Store (SQLite/PocketBase) | 对话记录、消息列表 | 永久 | 用户级 |
| Memory Store (L3) | recent/profiles/scope/preferences | 永久 | 用户级 |
| `StoreScope` | 按 `owner_id` 隔离——每个用户的数据天然独立 | 永久 | 用户级 |

**已有但未充分利用的能力：**

- `LearningStore.list_topic_snapshots(status="active")` — 已支持列出某用户的所有活跃 topic
- `LearningStore.count_learning_evidence(book_id, kp_id)` — 已支持按知识点统计学习证据
- `AssessmentRecord` — 已有 `mastery_path_id` + `knowledge_point_id` 交叉引用字段
- `LearningEvidence` — 已有 `origin_type`、`origin_ref` 字段支持追踪证据来源

**缺失的能力：**

- **跨 path 的知识掌握状态聚合** — 学生学了 3 本教材，没有一个统一的"这个学生在【万以内加减法】上的历史表现"视图
- **年级迁移** — 从三年级升到四年级时，三年级的 mastery_path 变成了历史数据，新的四年级教材需要知道哪些前置知识点已掌握
- **跨教材薄弱点追踪** — 同一知识点（如"分数概念"）可能在多个教材中反复出现，需要追踪长期掌握趋势
- **学习历程时间线** — 缺少按时间维度浏览学生学习轨迹的能力

#### 设计：学习档案系统（Learning Archive）

在现有 `LearningStore` 之上构建一层学习档案，不改变底层存储结构，而是增加聚合查询和迁移逻辑：

```python
class LearningArchive:
    """学生长期学习档案，跨教材/跨年级"""

    def get_kp_history(self, user_id: str, kp_canonical_id: str) -> KpHistory:
        """查询同一知识点在所有教材中的历史表现"""
        ...

    def get_kp_trend(self, user_id: str, kp_canonical_id: str) -> list[KpSnapshot]:
        """知识点掌握度随时间变化的趋势数据（折线图用）"""
        ...

    def get_weakness_heatmap(self, user_id: str) -> dict[str, WeaknessLevel]:
        """跨所有已学教材的薄弱点热力图（按规范知识点聚类）"""
        ...

    def get_learning_timeline(
        self, user_id: str, grade: int | None = None
    ) -> list[TimelineEvent]:
        """按时间线浏览学生的学习历程"""
        ...

class KpHistory:
    canonical_id: str                       # "math.grade3.measurement.time_conversion"
    canonical_name: str                     # "时间单位换算"
    occurrences: list[KpOccurrence]         # 在每本教材中的出现记录
    overall_mastery: float                  # 聚合掌握度
    trend: Literal["improving", "stable", "declining", "fluctuating"]
    last_practiced_at: float

class KpOccurrence:
    textbook_id: str                        # 教材 ID
    textbook_name: str                      # "人教版数学三年级上册"
    grade: int
    kp_id: str                              # 该教材中的知识点 ID
    mastery: float
    attempts: int
    last_error_types: list[str]
    mastered_at: float | None
```

#### 跨教材知识点映射（KpCanonicalMapping）

这是让长期追踪成为可能的**核心数据结构**：

```yaml
# deeptutor/k12/curriculum/kp_canonical_map.yaml

canonical_kps:
  - id: "math.grade3.measurement.time_conversion"
    name: "时间单位换算"
    subject: "math"
    grade_range: [2, 3]
    category: "measurement"
    prerequisite_of: ["math.grade4.measurement.speed"]
    textbook_kps:
      - textbook: "pep-math-g3-a"      # 人教版三上
        kp_id: "pep-m3-u1-k2"
      - textbook: "bnu-math-g3-a"      # 北师大版三上
        kp_id: "bnu-m3-u4-k1"
```

映射表在教材内容制作时同步编写。当学生更换教材或升年级时，系统通过规范 ID 将已掌握的知识点状态携带到新教材中。

#### 年级迁移流程

```
小学生"小明"从三年级升到四年级：

1. 小明/家长在 App 中选择升入四年级
2. 系统运行 GradeMigrationJob：
   a. 将 pep-math-g3-a, pep-math-g3-b 标记为 status="archived"
   b. 提取所有已掌握知识点的 canonical_id 集合
   c. 对照四年级教材的知识树：
      - 已掌握的规范 ID 匹配 → 标记为"已学过可跳过"
      - 未掌握但属于前置的规范 ID → 标记为"需要巩固"
   d. 为新教材创建 LearningProgress（path_id=pep-math-g4-a）
   e. 将跳过的知识点的 mastery_level 继承到新 path
3. 学习档案页面显示：三年级总结卡片 + 四年级开始
```

#### 数据留存全景

```
data/users/xiaoming/
├── mastery_paths.db       ← 所有 LearningProgress（含归档的三年级教材）
│   ├── pep-math-g3-a       ← 三年级上册（archived）
│   ├── pep-math-g3-b       ← 三年级下册（archived）
│   ├── pep-math-g4-a       ← 四年级上册（active, 当前）
│   └── exam-20261215       ← 试卷诊断生成的临时 path
├── assessment.db           ← 所有答题记录（跨年级、跨教材）
├── sessions/               ← 所有对话记录
├── memory/                 ← L3 长期记忆
│   └── profile.json        ← 学习画像摘要
└── notebooks/              ← 笔记和错题本（跨年级）
```

**关键设计原则：**

1. **不删除历史数据** — 已完成的教材设为 `archived` 而非删除，`list_topic_snapshots(status="active")` 过滤掉归档数据
2. **规范 ID 是跨教材的桥梁** — 所有跨教材查询都通过 `kp_canonical_id` 而非教材特定 ID
3. **评估记录统一存储** — `AssessmentRecord` 已经按 `knowledge_point_id` 索引，添加 `kp_canonical_id` 字段实现跨教材关联
4. **年级迁移不丢失数据** — 升级是新教材 + 旧教材归档，不是覆盖

#### Flutter 端呈现

**学习档案页面（新增）：**

```
学习档案
├── 学习历程时间线（可滚动到任意历史节点）
│   ├── 2026-09 -- 升入四年级
│   ├── 2026-06 -- 完成三年级数学下册
│   ├── 2026-04 -- "分数初步"掌握
│   ├── 2026-03 -- 期中试卷诊断（正确率 85%）
│   └── ...
├── 知识点掌握总览
│   ├── 已掌握知识热力图（按学科/分类着色）
│   ├── 薄弱知识点列表
│   └── 学习时长统计
├── 错题本（跨年级，可按教材/知识点筛选）
└── 成就与徽章墙
```

**新增工具：**

| 工具 | 用途 |
|------|------|
| `k12_archive_status` | 查询学生的学习档案概览（已完成教材数、已掌握知识点数、总学习时长） |
| `k12_kp_timeline` | 按时间线查询某知识点的掌握度变化历史（在教学循环中老师可引用） |
| `k12_weakness_report` | 获取跨教材的薄弱点报告 |

### 9. 错题精讲与学科差异化教学

这是对试卷诊断和教学质量的深化——不同学科的错题，讲解的方式完全不同。

#### 现状分析

DeepTutor 已有两层教学策略抽象：

**第一层：知识类型（KnowledgeType）→ 掌握度策略**

```python
# 已有——DeepTutor 的 mastery 引擎按知识类型区分评估方式
KnowledgeType.MEMORY     # 记忆型 → 定量门控 0.9 + 短间隔重复 [0,1,3,7,14,30,60] 天
KnowledgeType.CONCEPT    # 概念型 → 定性门控（费曼讲解）+ 中间隔重复 [3,7,14,30] 天
KnowledgeType.PROCEDURE  # 程序型 → 定量门控 0.9 + 中间隔重复 [3,7,14] 天
KnowledgeType.DESIGN     # 设计型 → 定性门控 + 长间隔重复 [14,28] 天
```

**第二层：学习者画像（LearnerProfile）→ 教学策略**

```python
# 已有——DeepTutor 支持每个 learning path 配置教学偏好
LearnerProfile.teaching_strategy: Literal["probe_first", "teach_first"]
    # probe_first = 先测后教（让学生自己尝试，错了再教）
    # teach_first  = 先教后测（先讲解概念，再出题检验）

LearnerProfile.preferences: str           # 自由文本的教学偏好
    # 例如："多用图形和比喻，少用公式"

TeachingPreference: {                      # 具体的教学请求
    text: "放慢节奏多举例",
    evidence: "上一题学生理解困难",
    strategy: "step_by_step_visual"
}

TeachingObservation: {                     # 教学尝试的观察记录
    knowledge_point_id: "kp_123",
    text: "用图形辅助讲解后学生立刻理解了",
    outcome: "helped",
    strategy: "visual_first"
}
```

**缺失的维度：学科级教学风格**

现有的 `KnowledgeType` 只区分**知识形式**（记忆/概念/程序/设计），`LearnerProfile` 只记录**学生偏好**。两者都没有按**学科**（数学/语文/英语/科学）定义教学策略的差异。而 K12 产品中，同一道错题的讲法在数学课上是"推导+变式练习"，在语文课上是"语境理解+同类型文本分析"，在英语课上是"语法规则+语境例句"，在科学课上是"实验推理+现象解释"。

#### 设计：学科教学风格系统（SubjectTeachingStyle）

```python
class SubjectTeachingStyle(BaseModel):
    """一个学科的错题精讲风格配置"""
    
    subject: Literal["math", "chinese", "english", "science"]
    
    # ---- 错误归因维度 ----
    error_analysis_focus: list[str]
    # 数学: ["calculation_step", "concept_misunderstanding", "wrong_formula", "careless"]
    # 语文: ["comprehension_gap", "expression_error", "context_misread", "key_detail_missed"]
    # 英语: ["grammar_rule", "vocabulary_gap", "tense_error", "word_order", "pronunciation_guess"]
    # 科学: ["causal_reasoning", "observation_miss", "variable_confusion", "conclusion_jump"]
    
    # ---- 讲解策略 ----
    explanation_strategy: Literal[
        "step_decompose",       # 逐步分解（数学：分步演算）
        "context_expand",        # 语境扩展（语文：回到原文上下文）
        "rule_exemplify",        # 规则+例句（英语：语法规则 → 正反例句）
        "inquiry_guided",        # 探究引导（科学：追问"你觉得为什么会这样"）
    ]
    
    # ---- 讲解结构模板 ----
    explanation_structure: list[ExplanationStep]
    # 每个学科有自己固定的讲解步骤

class ExplanationStep(BaseModel):
    """讲解流程中的一个步骤"""
    order: int
    step_type: Literal[
        "error_location",     # 定位错误点
        "knowledge_recall",   # 回顾相关知识点
        "principle_explain",  # 讲解原理/规则
        "worked_example",     # 给出正解示范
        "variant_practice",   # 变式练习（同类题巩固）
        "common_pitfall",     # 指出常见误区
        "self_check_hint",    # 教自查方法
    ]
    instruction: str           # 该步骤的提示词指令


# ---- 预设的学科教学风格 ----

MATH_STYLE = SubjectTeachingStyle(
    subject="math",
    error_analysis_focus=[
        "calculation_step",       # 计算步骤错误
        "concept_misunderstanding", # 概念理解错误
        "wrong_formula",          # 公式/定理选错
        "careless",               # 粗心（抄错数、漏条件）
        "strategy_error",         # 解题策略错误（用错方法）
    ],
    explanation_strategy="step_decompose",
    explanation_structure=[
        ExplanationStep(1, "error_location",     "指出具体哪一步错了，为什么这步是关键"),
        ExplanationStep(2, "knowledge_recall",   "回顾这道题涉及的公式/定理/概念"),
        ExplanationStep(3, "principle_explain",  "从原理层面讲清楚正确做法"),
        ExplanationStep(4, "worked_example",     "完整演示一遍正确解法，标注每一步的依据"),
        ExplanationStep(5, "variant_practice",   "给一道条件稍有不同的同类题让学生立即练习"),
        ExplanationStep(6, "self_check_hint",    "教学生做完后怎么自己检查（代入验证、估算检验）"),
    ],
)

CHINESE_STYLE = SubjectTeachingStyle(
    subject="chinese",
    error_analysis_focus=[
        "comprehension_gap",      # 没读懂文章
        "expression_error",        # 表达不准确
        "context_misread",         # 脱离上下文理解
        "key_detail_missed",       # 漏掉关键细节
        "structure_weak",          # 答题结构不完整
    ],
    explanation_strategy="context_expand",
    explanation_structure=[
        ExplanationStep(1, "error_location",     "指出理解偏差出现在文章的哪个位置"),
        ExplanationStep(2, "context_expand",     "回到原文，扩大上下文范围重新解读"),
        ExplanationStep(3, "principle_explain",  "讲解这类题型的答题思路（如概括题—找中心句）"),
        ExplanationStep(4, "worked_example",     "给出一个完整的正确答案并标注得分点"),
        ExplanationStep(5, "common_pitfall",     "指出同类题型常见的理解误区"),
        ExplanationStep(6, "variant_practice",   "给一段同类文本，练习同样的题型"),
    ],
)

ENGLISH_STYLE = SubjectTeachingStyle(
    subject="english",
    error_analysis_focus=[
        "grammar_rule",            # 语法规则错误
        "vocabulary_gap",          # 词汇不认识
        "tense_error",             # 时态错误
        "word_order",              # 语序错误
        "reading_comprehension",   # 阅读理解偏差
        "spelling",                # 拼写错误
    ],
    explanation_strategy="rule_exemplify",
    explanation_structure=[
        ExplanationStep(1, "error_location",     "指出哪个词/哪个结构错了"),
        ExplanationStep(2, "principle_explain",  "简洁讲清语法规则（1-2句话，不过度展开）"),
        ExplanationStep(3, "worked_example",     "给正确的句子 + 一个结构相同的正例（input flooding）"),
        ExplanationStep(4, "common_pitfall",     "给出一个典型的错误例句让学生辨别对错"),
        ExplanationStep(5, "variant_practice",   "一个类似语境的填空题/改错题"),
    ],
)

SCIENCE_STYLE = SubjectTeachingStyle(
    subject="science",
    error_analysis_focus=[
        "causal_reasoning",        # 因果关系搞反或遗漏
        "observation_miss",        # 忽略了实验现象的关键细节
        "variable_confusion",      # 混淆自变量/因变量/控制变量
        "conclusion_jump",         # 证据不足就下结论
        "terminology_error",       # 科学术语使用错误
    ],
    explanation_strategy="inquiry_guided",
    explanation_structure=[
        ExplanationStep(1, "error_location",     "指出推理的哪个环节出了问题"),
        ExplanationStep(2, "knowledge_recall",   "回顾相关的科学概念/定律"),
        ExplanationStep(3, "principle_explain",  "从"观察→假设→验证→结论"的科学方法角度讲解"),
        ExplanationStep(4, "worked_example",     "用另一个类似的实验/现象演示正确推理过程"),
        ExplanationStep(5, "self_check_hint",    "教学生问自己：'这个结论能解释所有观察到的现象吗？'"),
        ExplanationStep(6, "variant_practice",   "给一个新现象，让学生独立完成观察→推理→结论"),
    ],
)
```

#### 错题精讲流水线

将试卷诊断中的单道错题，按学科风格展开为完整的精讲内容：

```
错题数据（question + student_answer + correct_answer + error_type + kp_id + subject）
     ↓
加载学科教学风格 → 选择对应的 explanation_structure
     ↓
LLM 按 steps 顺序逐段生成精讲内容（每步有自己的 prompt 指令）
     ↓
精讲内容以卡片形式展示（可分段折叠/展开）
     ↓
最后一个 step 是变式练习 → 调用 mastery_quiz 生成同类题卡片
     ↓
学生完成变式练习 → 通过 mastery_grade 批改 → 正确则标记该错题"已巩固"
```

#### 与现有系统的集成

| 现有能力 | 如何使用 |
|----------|----------|
| `KnowledgeType` (memory/concept/procedure/design) | 学科风格 + 知识类型双重决定讲解策略。例如数学 procedure 型用 step_decompose，数学 concept 型在 step_decompose 基础上增加 visual 步骤 |
| `LearnerProfile.teaching_strategy` | probe_first 的学生先给变式练习试做（错了再逐段讲解），teach_first 的学生直接展示完整讲解 |
| `LearnerProfile.preferences` | 学生的偏好文本（如"多用图形"）注入到每个 explanation_step 的 prompt 中 |
| `TeachingObservation` | 某个知识点上曾经有效的策略会被优先选择。例如上次用"visual_first"帮助了学生理解分数，这次同类错题优先使用可视化讲解 |
| `mastery_quiz` + `mastery_grade` | 变式练习环节直接复用现有 quiz 工具 |
| `ErrorType` | 错误类型影响讲解的起点。structural 型从 knowledge_recall 开始，careless 型直接跳到 self_check_hint |

#### Flutter 端呈现

**错题精讲卡片：**

```
┌─────────────────────────────────────────┐
│  错题回顾                      [收起]   │
│  ┌─────────────────────────────────┐    │
│  │ ❌ 你的答案：43                  │    │
│  │ ✅ 正确答案：52                  │    │
│  │ 错误类型：计算步骤错误            │    │
│  └─────────────────────────────────┘    │
├─────────────────────────────────────────┤
│  第1步：定位错误                        │
│  "你算到 28+15 这一步时..."      [▼]   │
├─────────────────────────────────────────┤
│  第2步：回顾知识点                      │
│  "这道题考的是进位加法..."        [▼]   │
├─────────────────────────────────────────┤
│  第3步：原理解析                        │
│  "进位加法的关键是..."            [▼]   │
├─────────────────────────────────────────┤
│  第4步：正确示范                        │
│  "我们一步步来..."                [▼]   │
├─────────────────────────────────────────┤
│  第5步：变式练习                   [新]  │
│  ┌─────────────────────────────────┐    │
│  │ 练一道类似的题：                 │    │
│  │ 37 + 48 = ？                    │    │
│  │ [   ]  ← 输入框                 │    │
│  │         [提交]                   │    │
│  └─────────────────────────────────┘    │
├─────────────────────────────────────────┤
│  💡 自查提示：做完用减法反向验证         │
│  85 - 48 应该等于 37                    │
└─────────────────────────────────────────┘
```

#### 新增工具

| 工具 | 用途 |
|------|------|
| `k12_error_lecture` | 对一道错题按学科风格生成分段精讲内容 |
| `k12_subject_style_config` | 查询/更新某学科的讲解风格配置（管理员使用） |

### 10. 错题管理系统

现有的 `question_bank` 工具提供了基础能力——overview/list/organize/bookmark/record 六个操作，通过 `notebook_entries` SQLite 表（已有 30+ 字段）和 `notebook_categories` / `notebook_entry_categories` 多对多分类体系进行存储。但它定位是 LLM agent 的操作接口，缺少一个面向学生和家长的**可视化管理界面**所需的能力。

#### 现有能力 vs K12 需求

| 能力 | 现有 question_bank | K12 错题管理需求 |
|------|-------------------|-----------------|
| 错题收集 | ✅ 答题即自动录入 | ✅ 需额外支持拍照/文件批量导入 |
| 分类 | ✅ 按 category 名称归类 | ⚠️ 需要多维度标签（非单一分类） |
| 筛选 | ✅ wrong/bookmarked/uncategorized | ⚠️ 需要按学科、知识点、时间段、错误类型、掌握状态复合筛选 |
| 练习计划 | ❌ 无 | ✅ 从错题中一键生成练习计划 |
| 错题掌握状态 | ❌ 仅 resolved 0/1 | ✅ 需要"未复习→复习中→已掌握"生命周期 |
| 课外题库 | ❌ 无 | ✅ 家长/老师可导入外部题库 |
| 打印导出 | ❌ 无 | ✅ 生成错题本 PDF 以便线下练习 |
| 统计数据 | ✅ 基础计数 | ⚠️ 需要正确率趋势、错误类型分布、薄弱知识点排行 |

#### 标签系统设计

现有的 `notebook_categories` 是扁平的单分类——一道题只能归到一个类别下（虽然多对多表允许跨类）。K12 场景需要**多维度标签**，让同一道题可以同时被标记为"三年级数学·计算错误·期中考试·已复习"：

```python
class ErrorTag(BaseModel):
    """错题标签"""
    id: str
    name: str                              # "计算错误"、"审题不清"、"概念混淆"
    color: str                             # "#FF6B6B"
    dimension: str                         # "error_type" / "difficulty" / "source" / "status" / "custom"

# 系统预置标签维度
PRESET_TAG_DIMENSIONS = {
    "error_type": ["计算错误", "审题不清", "概念混淆", "公式用错", "步骤遗漏", "不会做"],
    "difficulty": ["简单", "中等", "较难"],
    "source": ["课后作业", "单元测试", "期中考试", "期末考试", "课外练习", "家长导入"],
    "status": ["未复习", "复习中", "已巩固", "已掌握"],
    "subject_kp": [],  # 动态生成：按学科知识点自动标签
}
```

标签存储直接复用现有的 `notebook_entry_categories` 多对多表——标签名就是 category name，标签维度用 category 的 description 字段区分。不需要新建数据库表。

#### 错题生命周期

```
错题录入 → [待复习] → 学生打开精讲 → [复习中] → 变式练习通过 → [已巩固] → 间隔重复通过2次 → [已掌握]
```

每道错题的 `resolved` 字段（已有）分阶段升级：

| 状态 | resolved 值 | 含义 |
|------|-----------|------|
| 待复习 | 0 | 录入后默认状态 |
| 复习中 | 1 | 已打开过一次精讲 |
| 已巩固 | 2 | 变式练习正确 |
| 已掌握 | 3 | 间隔重复 2 次均正确 |

#### 练习计划生成

基于错题标签和状态，生成四种类型的练习计划：

**1. 按知识点集中攻克**

筛选条件：同一知识点的错题 ≥ 3 道 → 生成专题练习。

```
知识点"万以内进位加法"下有 5 道错题
→ 生成 3 道新题（LLM 根据错题难度和类型出题）
→ 学生完成后统一批改 → 正确率 ≥ 80% 则该知识点的错题全部升级为"已巩固"
```

**2. 按错误类型专项训练**

筛选条件：同一错误类型的错题 ≥ 5 道 → 生成防错训练。

```
"计算错误"标签下有 7 道错题
→ 生成速算练习（非原题，而是同类计算的强化训练）
→ 重点教自查方法（逆运算验证、估算检验）
```

**3. 考前综合复习**

筛选条件：选择某次考试的错题 → 生成模拟卷。

```
选择"期中考试" tag 下的所有错题 + 该教材其他薄弱知识点
→ 生成一份 10-15 题的模拟卷
→ 完成后给出预估分数和薄弱点分析
```

**4. 每日 3 题**

从所有"待复习"错题中随机抽 3 道（优先最早录入的），每天推送。连续答对 2 次升级为"已掌握"。

#### 外部题库导入

支持家长/老师导入课外题目，作为错题管理和练习的补充来源：

```
导入方式：
├── 拍照/PDF 上传 → 复用 k12_exam_analysis 的解析流水线
│   └── 解析后题目进入"题库"（非"错题"，因为还没有学生作答记录）
├── 手动录入 → 简单的题目录入表单
│   └── 题目 + 答案 + 标签
└── 从教育资源平台导入（v2）
    └── 对接第三方题库 API

题库 vs 错题本：
- 错题本 = 学生做错的题（有作答记录、错误类型、掌握状态）
- 题库 = 外部导入的练习题（未被学生做过，等待分配给练习计划）
- 两者共享同一套标签系统
```

#### Flutter 端呈现

```
错题管理（底部 Tab 独立入口）
├── 错题本
│   ├── 筛选栏：学科 | 知识点 | 错误类型 | 来源 | 状态 | 时间范围
│   ├── 错题列表（每行显示题目摘要+标签+状态+录入时间）
│   │   └── 点击进入错题精讲卡片（见第 9 节）
│   ├── 批量操作：加入练习计划 | 修改标签 | 导出 PDF
│   └── 统计总览（正确率曲线、错误类型饼图、薄弱知识点排行）
├── 题库
│   ├── 已导入题目列表（同筛选）
│   ├── 导入新题（拍照/文件上传/手动录入）
│   └── 分配到练习计划
├── 练习计划
│   ├── 活跃计划卡片（知识点攻克/错误类型训练/考前复习/每日3题）
│   ├── 进度：已完成 3/10 题，正确率 75%
│   ├── 创建新计划（选择目标类型、筛选条件、题目数量）
│   └── 计划历史
└── 标签管理
    ├── 预置标签列表
    ├── 自定义标签（创建/编辑/删除）
    └── 按标签统计题目分布
```

#### 新增工具

| 工具 | 用途 |
|------|------|
| `k12_error_tags` | 管理错题的标签（添加/移除/列出某题的所有标签） |
| `k12_error_status` | 更新错题的掌握状态（待复习→复习中→已巩固→已掌握） |
| `k12_exercise_plan_create` | 按条件（知识点/错误类型/考试来源）生成练习计划 |
| `k12_exercise_plan_status` | 查询练习计划的进度和结果 |
| `k12_question_import` | 从拍照/PDF/手动录入导入题目到题库 |
| `k12_question_bank_search` | 复合条件搜索题库和错题本（替代 question_bank 的简单筛选） |
| `k12_error_export_pdf` | 将筛选后的错题导出为可打印的 PDF 练习卷 |

### 11. 语言学习子系统：生词本、单词卡、听力训练

语文和英语的学习模式与数学/科学根本不同——前者重在"积累+记忆"，后者重在"理解+应用"。需要一套专门为语言学习设计的子系统。

#### 核心差异

| 维度 | 数学/科学 | 语文/英语 |
|------|----------|----------|
| 核心目标 | 理解概念、掌握方法 | 积累词汇、形成语感 |
| 练习模式 | 做题 → 查漏 → 讲解 | 识记 → 间隔重复 → 多模态强化 |
| 反馈周期 | 即时（对错判断） | 延迟（记忆保持需要时间来验证） |
| 输入通道 | 视觉为主（文字+图表） | 视听说写四通道 |
| 错误性质 | 理解偏差/方法错误 | 遗忘/混淆/发音不准 |

#### 已有能力评估

DeepTutor 已有三项能力可以直接支撑语言学习：

| 能力 | 对语言学习的价值 |
|------|-----------------|
| `KnowledgeType.MEMORY` + SRS [0,1,3,7,14,30,60] 天 | 这是为记忆型知识点设计的序列——正好是生词/单词记忆的间隔节奏 |
| `synthesize_speech(text, voice, response_format)` | 已有 TTS 管线，6+ 供应商适配器。可以直接用来朗读单词标准发音、播放听力材料 |
| `transcribe_audio(audio, language=...)` | 已有 STT 管线，可以用来做发音评测和听写训练 |

但缺少的是**面向语言学习的专门数据结构、交互界面和多模态练习模式**。

#### 生词本 / 单词本数据模型

```python
class WordEntry(BaseModel):
    """一个生词/单词条目"""
    id: str
    student_id: str
    subject: Literal["chinese", "english"]
    
    # ---- 词汇信息 ----
    word: str                              # 汉字词 or English word
    # 语文专属
    pinyin: str | None                     # "rèn zhēn"
    strokes: int | None                    # 笔画数
    radical: str | None                    # 部首 "忄"
    # 英语专属  
    phonetic: str | None                   # "/ɪgˈzæm.pəl/"
    part_of_speech: str | None             # "verb" / "noun"
    
    definition: str                        # 释义
    example_sentence: str                  # 课本例句
    image_url: str | None                  # 释义配图（帮助记忆）
    
    # ---- 来源与关联 ----
    source: Literal["textbook", "reading", "exam", "manual"]
    source_ref: str                        # "pep-chinese-g3-a" / 课文名 / 试卷名
    textbook_lesson: str | None            # 所在课文的课次
    
    # ---- SRS 记忆状态（复用已有 SpacedRepetitionScheduler）----
    repetition_state: dict                 # RepetitionState 序列化
    memory_stage: Literal[
        "new",          # 刚添加，还没开始背
        "learning",     # 背诵中
        "short_term",   # 短期记忆（当天能记住）
        "consolidating", # 巩固中（隔几天还能记住）
        "mastered",     # 已掌握（间隔 60 天仍能记住）
    ]
    next_review_at: float
    
    # ---- 多模态练习记录 ----
    practice_history: list[PracticeRecord]

class PracticeRecord(BaseModel):
    """一次练习记录"""
    timestamp: float
    mode: Literal["flashcard", "dictation", "pronunciation", "spelling", "usage"]
    result: Literal["correct", "partial", "incorrect"]
    detail: str                            # "把 rèn zhēn 拼成了 rèng zhēn"
```

#### 五维练习模式

每种模式训练语言能力的不同维度：

**1. 闪卡模式（Flashcard）— 视觉识记**

```
┌─────────────────────┐
│                     │
│    认真              │  ← 看到词，心中默念释义
│                     │
│    [ 翻转查看 ]      │  ← 点击翻面
└─────────────────────┘
         ↓ 翻转
┌─────────────────────┐
│   rèn zhēn          │
│    conscientious     │
│   "小明认真地写作业" │
│                     │
│  [😊 记得] [🤔 模糊] [😞 忘了]
└─────────────────────┘
```

**2. 听写模式（Dictation）— 听力+书写**

语文：TTS 朗读生词（如"rèn zhēn"）→ 学生在屏幕上手写汉字。已有 TTS 管线直接支持。

英语：TTS 朗读英语单词 → 学生拼写。可以设置"英音/美音"参数。

```
┌──────────────────────────┐
│  🔊 听写模式              │
│  听发音写出对应的词        │
│                          │
│  [播放发音按钮]  🔄 再听一次│
│                          │
│  ┌──────────────────┐    │
│  │  (手写输入区域)    │    │
│  │                  │    │
│  └──────────────────┘    │
│                          │
│  [提交]                  │
└──────────────────────────┘
```

**3. 发音评测模式（Pronunciation）— 英语专属**

TTS 播放标准发音 → 学生跟读 → STT 转写 → 对比原文。

```
┌──────────────────────────┐
│  🎤 发音练习              │
│                          │
│  标准发音：🔊 example     │
│                          │
│  你的录音：[按住录音]      │
│                          │
│  标准：/ɪgˈzæm.pəl/      │
│  你说：/ɪgˈzɑːm.pəl/     │  ← STT + IPA 比对
│  相似度：⭐⭐⭐⭐☆ 85%    │
│  提示：注意 æ vs ɑː      │
└──────────────────────────┘
```

**4. 拼写模式（Spelling）— 英语专属**

看中文释义 → 拼写英文，或聽发音 → 拼写。

```
┌──────────────────────────┐
│  ✏️ 拼写练习               │
│                          │
│  "认真做的，勤勉的"       │  ← 看到中文释义
│                          │
│  c _ _ _ _ _ _ _ _ _ _   │  ← 提示首字母
│                          │
│  [键盘输入]               │
└──────────────────────────┘
```

**5. 语境运用模式（Usage）— 语文专属**

给出生词 → 学生在句子中填空，或自己造句。

```
┌──────────────────────────┐
│  📝 词语运用               │
│                          │
│  "小明 _________ 地完成了作业。" │
│                          │
│  ① 认真  ② 认识  ③ 真实  │
│                          │
│  [选择答案]               │
│                          │
│  或：[自己造句]            │
└──────────────────────────┘
```

#### 每日语言练习流程

```
每天推送 10-15 分钟的语言练习（在数学/科学课程之外独立存在）：

Phase 1: 新词录入（来自教材课文）
   → 语文：本课生字表 → 自动加入生词本
   → 英语：本单元单词表 → 自动加入单词本

Phase 2: 闪卡快速过一遍（2-3 分钟）
   → SRS 决定今天该复习哪些词
   → 记得 → 间隔翻倍；忘了 → 回到 day 0

Phase 3: 随即分配练习模式（5-8 分钟）
   → SRS 返回今天到期复习的词
   → 随机分配模式：闪卡/听写/发音评测/拼写/运用
   → 每个词至少用一种模式练习

Phase 4: 每日听力（英语专属，5 分钟）
   → 播放一段与当前教材单元相关的短听力材料
   → TTS 生成，内容由 LLM 基于本单元词汇编写
   → 2-3 道理解题 + 1 道听写题
```

#### 与 SRS 的集成

`SpacedRepetitionScheduler` 已经为 `KnowledgeType.MEMORY` 设计了 [0,1,3,7,14,30,60] 天的间隔序列。语言学习直接使用这个序列：

```
第 1 次（day 0）：见到生词，记入生词本
第 2 次（day 1）：闪卡回顾
第 3 次（day 3）：听写练习
第 4 次（day 7）：发音评测 + 语境运用
第 5 次（day 14）：综合练习
第 6 次（day 30）：巩固检测
第 7 次（day 60）：最终掌握确认
```

每次练习的结果走 SRS 的标准路径：正确 → 进入下一间隔，错误 → 间隔重置到 day 0。

#### 听力训练流水线（英语专属）

```
教材单元单词表 + 语法点（来自 k12_curriculum 的 textbook YAML）
       ↓
  LLM 生成 3-5 句简短对话/短文（限定用本单元词汇和语法）
       ↓
  TTS 朗读（使用该教材英语老师 persona 的语音配置）
       ↓
  学生听录音（可选慢速 0.75x / 正常 1.0x）
       ↓
  回答理解题（选择题，如"Where is Tom going?"）
       ＋ 听写题（"Write down the word you hear: _______"）
       ↓
  STT 评测发音（学生跟读短文 → 流利度+准确度评分）
```

听力材料不是真人录音，而是 LLM 生成文本 + TTS 合成。好处是：
- 可以无限生成不同内容（不会"做完了就没新题了"）
- 难度可以精确定制（限定词汇范围、语速、句子长度）
- 内容可以匹配当前教材进度
- 错误的内容可以即时纠正

**五个听力训练子类型：**

| 类型 | 说明 | 适用年级 |
|------|------|---------|
| 单词听写 | 听单词 → 选择/拼写 | 3-6 年级 |
| 句子理解 | 听句子 → 选匹配的图片/中文 | 3-4 年级 |
| 短对话理解 | 听 2-3 轮对话 → 回答 2 题 | 4-6 年级 |
| 短文理解 | 听 50-80 词短文 → 回答 3-4 题 | 5-6 年级 |
| 跟读模仿 | 听句子 → 跟读 → 流利度评分 | 3-6 年级 |

每份听力材料标注：
- 涉及的本单元词汇/语法点 → 用于统计薄弱点
- 难度等级（1-5）→ 用于自适应调级
- WPM（词/分钟）→ 用于语速渐进

#### 语文专项补充

除了通用的生词本和五维练习，语文还有两个专项：

**1. 课文朗读评测（已有 TTS + STT 支撑）**

课本原文 → TTS 标准范读 → 学生跟读 → STT 转写 → 错字/漏字/添字标记。

```
原文：春天来了，小草从地里钻出来。
你的朗读：春天来了，小草从地里长出来。
         ❌ 钻 → 长（漏了关键词）
准确率：95%
流畅度：正常
```

**2. 古诗文背诵检查**

给出上句 → 学生背下句（语音输入）→ 与原文比对。背错的句子自动加入"背诵待复习"列表。

#### Flutter 端呈现

```
语言学习（独立入口，与学科课程并列）
├── 生词本/单词本
│   ├── 教材分组（三上第一课/Unit 1...）
│   ├── 每个词显示记忆阶段+下次复习时间
│   ├── 点击进入五维练习
│   └── 统计：已掌握 43/60 词，今日待复习 12 词
├── 每日练习
│   ├── 自动生成今日任务列表
│   │   ├── 🔤 闪卡复习 × 8 词
│   │   ├── 🔊 听写练习 × 4 词
│   │   ├── 🎤 发音评测 × 3 词（英语）
│   │   └── 📝 语境运用 × 2 词（语文）
│   ├── 开始练习（逐模式进行，约 10 分钟）
│   └── 完成后宠物获得语言练习奖励
├── 听力训练（英语）
│   ├── 今日听力（自动匹配教材进度）
│   ├── 听力历史（做题记录+正确率曲线）
│   ├── 难度调整（正确率 > 90% 自动升级）
│   └── 听力素材库（可重听往期内容）
├── 课文朗读（语文）
│   ├── 课本原文 + TTS 范读
│   ├── 跟读录音 + 对比纠错
│   └── 朗读成绩单（准确率+流畅度趋势）
└── 古诗文背诵
    ├── 应背列表（按教材课次排列）
    ├── 背诵检测（语音输入+自动比对）
    └── 已背熟/待复习
```

#### 新增工具

| 工具 | 用途 |
|------|------|
| `k12_word_list` | 查询教材某课/某单元的词汇列表 |
| `k12_word_status` | 查询生词/单词的 SRS 记忆状态 |
| `k12_word_practice` | 为一批词生成多模态练习（闪卡/听写/拼写/运用） |
| `k12_pronunciation_check` | 对比学生发音和标准发音，输出相似度和纠音建议 |
| `k12_listening_gen` | LLM 生成一段听力材料（对话/短文），限定词汇和语法范围 |
| `k12_listening_grade` | 批改听力理解题和听写题 |
| `k12_dictation_gen` | 为一个词/短语生成听写题（TTS 发音 → 学生拼写 → 比对） |
| `k12_reading_assess` | 课文朗读评测（STT 转写 → 与原文比对错字/漏字/添字） |

## 与 DeepTutor 现有系统的对接

| 现有系统 | 对接方式 |
|----------|----------|
| `TurnCapability` 协议 | `k12_course`、`k12_lesson`、`k12_voice` 作为新 capability 注册，与现有 13 个同模式 |
| `BaseTool` 协议 | 新工具与内置工具并列注册 |
| `AgentLoop` | `k12_lesson` 使用同一循环引擎，但采用 K12 pipeline（persona prompt、安全钩子） |
| `mastery_path` 工具 | 16 个 mastery 工具全部复用——每学生每教材一个 path_id，巩固计划通过 mastery_build/mastery_revise 写入 |
| 题目银行 (`question_bank`) | 试卷错题通过 record 动作写入错题本，标记 `origin_type: "external_import"` |
| `ErrorType` 枚举体系 | 已有 4 种错误分类直接用于试卷诊断归因 |
| `SpacedRepetitionScheduler` | 巩固计划中的复习日程由已有的 SRS 调度 |
| `AssessmentRecord` | 试卷诊断结果作为统一评估记录持久化 |
| `question_extractor.py` | 已有 MinerU 试卷解析 + LLM 题目提取管线，直接复用 |
| `LearningStore` (SQLite) | 已有列出所有 topic、按知识点统计 evidence 的能力；学习档案在其上增加聚合查询 |
| `AssessmentRecord` | 已按 `knowledge_point_id` 跨 path 索引；添加 `kp_canonical_id` 用于跨教材追踪 |
| `Memory Store (L3)` | 已有 `profiles/scope` 槽位，用于存储学习画像和跨年级偏好 |
| `list_topic_snapshots` | 已有按 status 过滤（active/archived）的能力，年级迁移不丢数据 |
| `LearningProgress` / `LearningStore` | 直接用，每学生每教材一个 path_id 存储 |
| 多用户体系 (`CurrentUser` + `UserScope`) | 每个学生 = 一个 `student` 角色用户。数据在 `data/users/<uid>/` 下物理隔离 |
| 知识库系统 (KB + workspace) | 每本教材 = 一个知识库。通过 `workspace_id_for_kb_base_dir` 绑定到 workspace |
| WebSocket 协议 v2.0 | 不作修改；Flutter 客户端说同一套协议 |
| `UnifiedContext.persona_context` | 从 `TeacherPersona` → `TeachingStyle` 填充 |
| `StreamEvent` / `StreamBus` | 为音频新增一种内容类型；其余不变 |
| 插件 manifest 系统 | K12 教师预设以插件形式发布 |
| i18n 提示词包 | 新增 `deeptutor/capabilities/prompts/{en,zh}/k12_lesson.yaml` |

## 项目目录结构

```
deeptutor/
├── capabilities/
│   └── k12/
│       ├── __init__.py
│       ├── course/
│       │   ├── capability.py       # K12CourseCapability
│       │   └── tools.py            # k12_textbook_list、k12_textbook_enroll 等
│       ├── lesson/
│       │   ├── capability.py       # K12LessonCapability
│       │   ├── pipeline.py         # K12LoopPipeline（继承 MasteryLoopPipeline）
│       │   └── prompt_blocks.py    # 含 persona 人设的提示词组装
│       ├── exam/
│       │   ├── capability.py       # K12ExamAnalysisCapability
│       │   ├── parser.py           # 试卷解析（OCR + 文档）
│       │   ├── extractor.py        # 题目提取（LLM）
│       │   ├── mapper.py           # 知识点映射
│       │   ├── diagnoser.py        # 薄弱点诊断与错误归因
│       │   └── planner.py          # 巩固/复习计划生成
│       ├── voice/
│       │   ├── capability.py       # K12VoiceCapability
│       │   ├── stt.py              # 语音识别适配器
│       │   └── tts.py              # 语音合成适配器（流式）
│       ├── safety/
│       │   └── checker.py          # 内容安全分类器
│       ├── gamification/
│       │   └── engine.py           # 积分、徽章、连续打卡
│       ├── teacher/
│       │   ├── models.py           # TeacherPersona、Avatar、Voice、Style
│       │   ├── router.py           # 教师 CRUD 的 REST API
│       │   └── presets.py          # 内置教师预设
│       └── prompts/
│           ├── en/
│           │   └── k12_lesson.yaml
│           └── zh/
│               └── k12_lesson.yaml
├── k12/
│   ├── curriculum/
│   │   └── cn_curriculum_2022/
│   │       ├── math/
│   │       │   ├── pep/            # 人教版
│   │       │   │   ├── grade_3_a.yaml
│   │       │   │   └── ...
│   │       │   ├── bnu/            # 北师大版
│   │       │   └── jiangsu/        # 苏教版
│   │       ├── chinese/
│   │       └── english/
│   └── textbooks.py                # Textbook、TextbookModule 模型定义
└── learning/
    └── k12_models.py               # StudentProfile、StudentTextbook 等

flutter_app/                        # 新建 Flutter 项目
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/                     # TeacherPersona、Textbook、Quiz 等
│   ├── services/
│   │   ├── api_client.dart         # REST API 客户端
│   │   ├── ws_client.dart          # WebSocket 客户端（协议 v2.0）
│   │   ├── auth_service.dart
│   │   └── audio_service.dart      # 录音 + 播放
│   ├── screens/
│   │   ├── auth/
│   │   ├── home/
│   │   ├── textbook_selector/      # 教材选择器（新增）
│   │   ├── course_browser/
│   │   ├── lesson_player/
│   │   ├── teacher_creator/
│   │   ├── profile/
│   │   └── settings/
│   ├── widgets/
│   │   ├── teacher_avatar.dart     # 2D 动画形象
│   │   ├── chat_bubble.dart        # 流式文本气泡
│   │   ├── quiz_card.dart          # 互动答题卡片
│   │   ├── voice_button.dart       # 按住说话按钮
│   │   ├── progress_bar.dart
│   │   └── badge_widget.dart
│   └── providers/                  # 状态管理（Riverpod）
└── pubspec.yaml
```

## 分阶段实施计划

### 第一阶段：基础搭建（4-6 周）
- Flutter App 脚手架：登录认证、学习首页、课程浏览器
- K12 课程数据模型 + 三年级数学内容（一个学科、一个年级先行验证）
- `k12_teacher_persona` REST API + 5 个预设教师
- `k12_course` capability（基于 course_study 的轻量包装）
- Flutter 端 WebSocket 客户端

### 第二阶段：核心教学循环（4-6 周）
- `k12_lesson` capability（含 persona 人设注入）
- 上课播放器页面（聊天 UI + 教师动画形象）
- 从 `mastery_quiz` 工具结果渲染答题卡片
- 内容安全层
- 三年级数学完整课程内容

### 第三阶段：语音与游戏化（3-4 周）
- `k12_voice` capability（TTS 流式输出、STT 语音输入）
- 教师语音集成（Azure Speech SDK）
- 游戏化引擎（积分、连续打卡、首批 10 枚徽章）
- 语音优先上课体验

### 第四阶段：内容扩展（持续进行）
- 数学 1-6 年级
- 语文、英语、科学课程
- 更多教师预设 + 教师创建器完整功能
- 家长后台（v2）

## 留给实现者的决策

以下决策有意留待实际开发时确定：

1. **TTS 供应商选择** — Azure Speech（中文语音最优）、OpenAI TTS（API 最简单）、ElevenLabs（表现力最强）。需要对儿童导向中文语音质量做评估。

2. **2D 形象技术方案** — Rive（矢量动画，包体积小）、Spine（骨骼动画）、或简单 PNG 精灵序列帧。取决于设计师资源。

3. **Flutter 状态管理** — Riverpod（推荐，与 DeepTutor 的依赖注入模式一致）、Bloc、Provider。

4. **课程内容生产方式** — 手动编写 YAML vs LLM 从国家课程标准文档辅助生成。数据模型两种方式都支持；内容生产管线独立于交付系统。

5. **K12 安全分类器实现** — 关键词匹配（快速，能力有限）vs 小型微调模型（检测更好，需要训练数据）。建议 v1 用关键词 + 正则，后续升级。

6. **未成年人认证方案** — 家长管理的账号体系，需符合 COPPA / 中国未成年人保护合规要求。这不是功能，是法律要求。

7. **`k12_lesson` 是直接使用 `MasteryLoopPipeline` 还是自建 pipeline 类** — 直接复用一个类最简单；子类化允许自定义 prompt 组装而不触碰核心代码。推荐子类化方案。