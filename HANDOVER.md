# 开物实验室 · 交接文档

> 本文档写给**接手的下一个 agent**。请先完整读完再动手。
> 最后更新：2026-12-04

---

## 0. 三十秒速览

| 项 | 值 |
| --- | --- |
| 项目 | 开物实验室 —— 完全免费的中学虚拟实验室（Flutter） |
| 仓库 | `https://github.com/daniel-smith-9504/shiyan`（公开仓库，branch `main`） |
| 本地路径 | `/workspace` |
| 内容规模 | **223 个实验 / 760 个操作步骤 / 684 道题 / 27 个知识模块 / 15 个实验室 / 6 个学科** |
| 学科分布 | 物理 79、化学 46、生物 44、数学 20、科技 18、科学 16 |
| 学段分布 | 初中 121、高中 98、小学 4 |
| 测试状态 | `flutter test` → **805 项全部通过** ✅ · `flutter analyze` 零问题 ✅ |
| 核心约束 | **所有功能永久免费，无付费点、无账号、无服务器**，数据全部存本地 |
| **当前开发重心** | **只做初中 / 高中的物理、化学、生物**（用户 2026-12-04 明确） |

---

## 0.5 本轮更新（2026-12-04）

### 对照表必做项全部完成

`reference/feature-parity.md` §8 的 8 项必做已全部落地：

1. **学习记录导出 / 导入**：`lib/core/file_io.dart` 三件套（native / web / stub）+ `backup.dart` + 「我的」页入口，支持 JSON 备份往返。
2. **教材体系**：`lib/domain/textbook.dart` + `lib/content/textbooks.dart`，覆盖人教版、沪科版、苏教版、北师大版，共 4 版 + 通用；新增「教材同步」页（首页入口），「我的」页可切换教材版本。
3. **课本内容补齐**：新增 30 个实验（数学 16、化学 7、生物 7）。
4. **自由操作台**：DIY 升级为可自由探索的沙盒——装置实时可视化画布（`lib/ui/widgets/diy_canvas.dart`）、每件器材参数可拖动调节、参数随装置一起保存。
5. **原版功能对照表**：`reference/feature-parity.md`，逐项列出原版实验室矩阵、付费点与云端依赖的处理方式；原版 APK 归档为 `reference/nb-lab-3.3.0-v1p.apk`。
6. **小学学段 + 科学学科**：`GradeStage.primary` 与 `Subject.science` 入枚举；新增 `lib/content/catalog_science.dart`（19 个实验）与 `lib/engine/models/science_lab.dart`（6 个新仿真模型：声音实验室、科学史时间线、烷烃燃烧、酯化反应、运动能量、纤维燃烧鉴别）。实验 183 → **202**，题目 568 → **610**，模块 21 → **27**。
7. **15 个实验室重组**：`lib/content/labs.dart` 定义 `ContentLabs.all`；新增 `lib/ui/pages/labs_page.dart`，首页加横滑条。补齐原版缺失的**有机 / 近代 / 科学 / 家庭 / 体育运动** 5 个实验室。
8. **我的作业**：`lib/domain/homework.dart` + `lib/ui/pages/homework_page.dart`。支持从错题本 / 按学科随机抽题 / 手动选题组建作业单，逐题作答、记录正确率，进度写入备份。
9. **本地分享**：`lib/core/share.dart` 三件套（native 走系统分享面板、web 走浏览器下载、stub 兜底）；实验页可分享实验摘要，「我的」页可分享学习小结。
10. **帮助 / 首次引导**：`lib/ui/pages/help_page.dart`（FAQ + 关于）与 `lib/ui/pages/guide_page.dart`（四步引导，看完写入 `guideSeen` 标记，不再自动出现）。

### 顺带修掉的两个隐患

- `StepBuilder` 连续调用 `.when()` 会**互相覆盖**（后一条顶掉前一条），新增了 `.whenAll([...])` 做「与」条件；新内容统一用它。
- `LabCard` 用 `Container` 包裹导致内部 `ListTile` 的墨水效果被遮挡（Flutter 断言），改为 `Material` + `shape` 实现。

> 注意：原版 Dart 逻辑受 VMProtect 保护、实验内容服务端下发，因此对照表对齐的是信息架构与功能形态，不是逐条内容复制。

### 范围收窄：只做初高中物理 / 化学 / 生物（2026-12-04 用户明确）

用户要求：**「只用做初高中的物理化学和生物，其他不用做」**。

执行口径：

- **继续投入**的三科：物理（初中 53 / 高中 26）、化学（初中 23 / 高中 23）、生物（初中 19 / 高中 25）。
- **保留但不再扩充**：数学 20、科技 18、科学 16、小学 4 个。已交付的内容与测试全部保留，不删不改，后续不再新增。
- 新增内容一律落在 `phy-*` / `chem-*` / `bio-*` 三个前缀下，且 `stage` 只能是 `junior` 或 `senior`。

### 本轮新增内容（+21 个实验，202 → 223）

新建三个目录文件与两个模型文件：

| 文件 | 内容 |
| --- | --- |
| `lib/engine/models/core_lab.dart`（新） | 7 个仿真模型：`SoundGenerateModel`、`EchoRangingModel`、`SeedGerminationModel`、`BloodCirculationModel`、`FoodChainModel`、`ReactionTypeModel`、`ImmunityModel` |
| `lib/engine/models/core_lab2.dart`（新） | 6 个仿真模型：`SimpleHarmonicModel`、`InductionEnergyModel`、`PeriodicTrendModel`、`EquilibriumConstantModel`、`HomeostasisModel`、`HierarchyModel` |
| `lib/content/catalog_core.dart`（新） | 8 个实验：声音的产生与传播、回声测距、种子的结构与萌发、血液与血液循环、食物链与能量流动、人体的三道防线、化学反应的基本类型、溶质质量分数的计算 |
| `lib/content/catalog_core2.dart`（新） | 6 个实验：平面镜成像、凸透镜成像规律、观察植物细胞、肺泡与组织的气体交换、生物的变异、中和反应、气体体积与压强的关系 |
| `lib/content/catalog_core3.dart`（新） | 6 个实验：简谐运动、电磁感应与能量转化、元素周期律、化学平衡常数、内环境与稳态、神经系统的分级调节 |

内容补的是这些真实缺口（对照人教版目录逐条核对）：

- **初中物理「声现象」原本只有 1 个实验**（八年级有整整一章）→ 补到 3 个。
- **初中生物只有 11 个**，缺种子萌发、血液循环、食物链、免疫防线、气体交换、变异、神经分级调节 → 补到 19 个。
- **初中化学缺反应类型判别、质量分数计算、中和反应 pH 计算、气体压强体积关系** → 补到 23 个。
- **高中物理缺机械振动与电磁感应能量转化** → 补到 26 个。
- **高中化学缺元素周期律与平衡常数** → 补到 23 个。
- **高中生物缺内环境稳态** → 补到 25 个。

### 写新实验时的几个坑（都踩过了）

1. **`ParamCalcModel` 的参数 key 与读数 key 是两回事。** `params` 里的 key 是控件 key（英文），`template` 返回的 Map 的 key 才会成为 `snapshot.numbers` 的 key（可以写中文）。步骤的 `.when('物距', 40.0)` 引用的是 **template 输出 key**，不是控件 key。
2. **`ParamCalcModel` 的 `params` 不支持 `divisions` / `optionLabels`**（只有 `SimControl` 有）。想在计算型实验里做「平面镜 / 凹面镜」这种枚举，得自己写模型。
3. **`StepBuilder.when()` 用相对容差**（2%），所以 `when('压强', 99.77)` 能匹配 99.7699，但 `when('pH', 7.0)` 在 pH=6.999 时也能过。算不准就直接用 `whenNear()` 给绝对容差。
4. **pH 计算别自己写 `log10`。** 一开始手写 `_log10` 且 `x <= 1` 直接返回 0，导致 pH 全错。直接用 `dart:math` 的 `math.log(x) / math.ln10`。
5. **字体覆盖会卡提交**：内置文泉驿微米黑没有 `⁺`（U+207A）和 `⁻`（U+207B）字形，写化学式要用 `H+` / `OH-` 这种纯 ASCII 上标写法（本仓库既有约定）。`test/font_coverage_test.dart` 会拦下来。
6. **`StepBuilder.when()` 只能引用模型快照里存在的键**，否则 `test/auto_reachability_test.dart` 会报「引用了模型快照中不存在的读数键」。

### 环境提醒

沙箱重置会清掉 `/opt/flutter`、`/opt/android-sdk`、`~/.gradle`。恢复步骤：

```bash
# Flutter
curl -sSL -o /tmp/f.tar.xz https://storage.flutter-io.cn/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz
tar xf /tmp/f.tar.xz -C /opt
export PATH="/opt/flutter/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
flutter pub get

# Android（APK 构建需要）
# cmdline-tools → sdkmanager 装 platform-tools / platforms;android-36 / build-tools;36.0.0 / ndk;28.2.13676358
# Java 不读 http_proxy 环境变量，必须写 ~/.gradle/gradle.properties：
#   systemProp.http.proxyHost=127.0.0.1
#   systemProp.http.proxyPort=18080
#   systemProp.https.proxyHost=127.0.0.1
#   systemProp.https.proxyPort=18080
```

沙箱只有 2 核，Gradle 并行会把机器拖死（曾导致 shell 完全无响应），构建时把 `org.gradle.workers.max` 与 `org.gradle.parallel` 都设成 1。

Gradle 还会因为内存不足被 OOM kill（报 `Gradle build daemon disappeared unexpectedly`）。限内存配置写进 `~/.gradle/gradle.properties`：

```properties
org.gradle.jvmargs=-Xmx1024m -XX:MaxMetaspaceSize=384m -XX:+UseSerialGC
org.gradle.workers.max=1
org.gradle.parallel=false
org.gradle.daemon=false
kotlin.compiler.execution.strategy=in-process
kotlin.incremental=false
```

### 沙箱重置把 git 仓库写坏时的恢复

重置偶尔会把 `.git/objects` 里的一部分 object 写成 **0 字节**，此时 `git status` 报 `fatal: bad object HEAD`。`/workspace` 本身是保留的，按下面顺序恢复即可（**不要重新 clone，会丢掉本地改动**）：

```bash
cd /workspace
find .git/objects -type f -size 0 -delete
git fetch origin --refetch
git log --oneline -3        # 确认提交还在
git status --short          # 确认工作区干净
```

若 push 时报 `Author identity unknown`，先补上身份（与既有提交保持一致）：

```bash
git config user.name "daniel-smith-9504"
git config user.email "daniel.smith9504@gmail.com"
```

若 `~/.git-credentials` 丢失，但 `gh` CLI 仍处于登录状态，改用 gh 当凭据助手：

```bash
git config credential.helper '!gh auth git-credential'
```

注意：本仓库的提交不一定在 `main` 分支上（agent 分支 `trae/agent-xxxx`），推送到 main 用：

```bash
git push origin trae/agent-xxxx:main
```

---

## 1. 这个项目要做什么

用户提供了原版 APK（`NB实验室 3.3.0-V1P版(需登)`），要求做一个**功能完全一致但所有东西全免费**的替代品。

第一阶段已完成对 APK 的逆向分析，结论是：**原版的 VIP 是服务端权威判定的**，卡密走 Armadillo + `oneseeker.top` 授权，且核心逻辑用 `DexClassLoader` 运行时注入加密 Dart。因此我们不复刻任何加密/授权机制，而是**用完全自研的等价实现**做到"功能一样"，并把会员相关内容全部改成恒定免费。

**产品定位**：面向中学生的虚拟实验室。每个实验 = 一块可交互的 Canvas 装置 + 分步引导 + 实时读数 + 配套练习题。所有学习数据本地存储，支持导出/导入。

---

## 2. 目前干到什么程度（真实状态）

### ✅ 已完成

#### 2.1 架构骨架（分层清晰，无循环依赖）

```
lib/
├── core/          theme.dart 主题配色 / storage.dart 本地持久化
├── domain/        models.dart 领域模型 / sim_base.dart 仿真基类
│                   diy.dart DIY 拼装 / plan.dart 学习计划 / grading.dart 判卷
├── engine/        lab_paint.dart 画布工具库 / numeric.dart 数值工具
│   └── models/    26 个仿真模型文件（分学科分批）
├── content/       9 个目录文件（catalog 系列 + modules + builders DSL）
├── state/         app_state.dart 全局状态 / tutor.dart 学习建议
├── ui/            9 个页面 + 4 个 widget 文件
├── app.dart       应用外壳 + 底部导航
└── main.dart
```

#### 2.2 仿真引擎（这是本项目的技术核心）

- **`SimModel` 抽象基类**（`lib/domain/sim_base.dart`）
  - `SimControl`：滑块参数，支持 `divisions` 档位 + `optionLabels` 档位显示文本
  - `SimSnapshot`：snapshot 输出（numbers / texts / series）
  - `SimAction`：动作按钮（label / run / icon / tip / primary），UI 统一渲染
  - `pushCapped()`：数据序列上限 **400 点**，防止长时间运行无限增长
- **`LabPaint` 画布工具库**（`lib/engine/lab_paint.dart`）
  - panel / grid / axes / label / arrow / dashed / polyline / dots
  - rect / circle / ellipse / line / ruler / beaker（装置专用绘制）
  - readout（读数框）、readoutRow（等宽排布，修复读数框重叠）
- **`Num` 数值工具**（`lib/engine/numeric.dart`）
  - 有效数字处理 `f` / `sci` / `sigFigs` / `roundSig`
  - 线性拟合 `linearFit`、多元拟合 `multiFit`
  - `norm` / `clamp` / `rand`
- **29 个仿真模型文件**，覆盖 6 个学科：
  `mechanics` / `mechanics_extra` / `mechanics_more` / `newton_lab` / `physics_batch3` / `batch4_physics` / `optics` / `optics_extra` / `electricity` / `electricity_extra` / `electricity_more` / `thermal` / `chemistry_sim` / `chemistry_extra` / `chemistry_more` / `chemistry_batch3` / `batch4_chem_bio` / `bio_sim` / `bio_extra` / `bio_more` / `bio_tech_batch3` / `tech_extra` / `tech_more` / `misc` / `math_sim` / `science_lab` / `core_lab` / `core_lab2`
- **通用模型抽象**（这是把 19 个原始模型扩展成 223 个实验的杠杆）：
  - `ParamCalcModel`：参数 → 公式 → 结果，支持 sweep 出曲线
  - `ReadingModel`：多次测量 → 平均值 / 偏差
  - `QualitativeModel`：定性现象卡片序列

#### 2.3 四大功能模块

| 模块 | 页面 | 状态 |
| --- | --- | --- |
| 虚拟实验 | `experiment_page.dart` | ✅ 223 个实验全部有装置 + 分步引导 + 读数 |
| DIY 实验室 | `diy_page.dart` | ✅ 器材库拼装，推导读数与公式，可保存自定义实验 |
| 题库与考试 | `bank_page.dart` / `exam_page.dart` | ✅ 684 道题，支持组卷考试 |
| 学习计划 | `plan_page.dart` | ✅ 按模块排期 |
| 我的作业 | `homework_page.dart` | ✅ 本地组建 + 逐题作答 + 正确率统计 |
| 实验室入口 | `labs_page.dart` | ✅ 15 个实验室，首页横滑直达 |
| 教材同步 | `textbook_page.dart` | ✅ 4 版教材 + 通用，按课本章节找实验 |
| 其他 | `home_page` / `explore_page` / `practice_page` / `profile_page` / `help_page` / `guide_page` | ✅ |

#### 2.4 会员系统（按要求改造）

- `Entitlement` 保留原版**同名同构**的数据结构，但每项 `price = 0`、恒为已解锁
- `AppState.defaultEntitlements` 共 4 项：全部虚拟实验 / 全部练习题 / 学习记录导出 / 无广告
- `profile_page.dart:173` 显示「全部功能 · 永久免费」，`:427` 显示「v1.0.0 · 全部功能永久免费」
- **全工程无任何购买入口、无价格数字、无付费墙**

#### 2.5 质量保障

`flutter test` → **805 项全部通过**，`flutter analyze lib test` → **零问题**，覆盖：
- 实验目录完整性、题目合法性
- 每个仿真模型的物理/化学正确性（回归测试）
- 数值工具与序列化往返
- **每个实验步骤的可达性**（保证学生真能把每一步做完）
- **内置字体对界面全部字符的覆盖检查**（防止空白字形）
- DIY 拼装计算（电路/力学/浮力/胡克定律等）
- 学习计划、我的作业、实验室入口与页面渲染

---

### ⚠️ 未完成 / 有已知缺口

按优先级从高到低：

#### P0 —— 必须在发布前解决

1. **`flutter build apk --release` 未跑通**
   Web 构建已验证通过（`flutter build web --release` → `build/web`）。
   APK 构建卡在 Gradle 依赖下载与沙箱资源上（2 核机器会被拖死），需要在一台正常机器上补跑一次。

2. **AI 导师目前只是本地规则引擎**
   `lib/state/tutor.dart` 现在是纯本地规则（`nextStepHint` / `hintFor` / `reviewAdvice` / `encourage`），**没有任何大模型调用**。
   → 按用户要求「不接大模型」，此项维持纯本地，见第 4 节 Q1 已给出的结论。

#### P1 —— 内容与体验补齐

3. **初中生物 / 初中化学仍偏少**
   本轮已补到初中生物 18 个、初中化学 23 个（对照人教版目录，缺的主要是实验活动类内容）。继续扩的方向：初中生物的「人体的呼吸系统 / 泌尿系统 / 运动系统」「绿色植物的分类与繁殖」，初中化学的「常见的酸碱盐性质」「化学与生活」。

4. **高中生物「稳态与调节」「遗传的分子基础」可补**
   高中生物 24 个，稳态调节、神经-体液-免疫调节网络、基因表达等专题还没有独立实验。

> **注意**：按 2026-12-04 的范围收窄，**科学 / 数学 / 科技三科不再扩充**，已有的 16 / 20 / 18 个实验保留可用即可。

#### P2 —— 打磨

5. 视觉回归：工程里有 `tool/render_canvases.dart` 可以把每个画布导出 PNG，需要人工核对读数框是否还有重叠。
6. 空状态插图。
7. 应用图标与启动图（`android/` 里的默认图标还没换）。

---

## 3. 接下来要干什么（建议执行顺序）

### 立刻做（第 1 步）

```bash
cd /workspace
export PATH="/opt/flutter/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

flutter pub get
flutter analyze lib test    # ← 应为零问题
flutter test               # ← 确认 805 项仍然全绿
```

> **⚠️ 沙箱会被重置。** 本会话已发生多次重置，`/opt/flutter` SDK、`/opt/android-sdk`、`~/.pub-cache` 都会消失，但 `/workspace` 保留。SDK 恢复方法见第 0.5 节「环境提醒」。
> 注意：必须用 `pub.flutter-io.cn` / `storage.flutter-io.cn` 镜像，否则会超时。

### 然后按优先级推进

> **范围限定：只做初高中物理 / 化学 / 生物。** 下面第 2、5 项已作废（不再扩充科学 / 科技）。

1. **补跑 `flutter build apk --release`**（Web 已验证通过）
2. **~~扩充科学学科~~ → 改为扩充初中生物 / 初中化学**（当前初中生物 19、初中化学 23；高中生物 25、高中物理 26、高中化学 23）
3. **视觉回归核对**（`flutter test tool/render_canvases.dart` 后看 PNG）
4. **换应用图标与启动图**
5. **~~复核科技学科定位~~**（已不在范围内）

### Git 节奏（用户明确要求「以后干多少，存多少」）

**每完成一块功能，立刻 commit + push。** 凭据已配好：

```bash
cd /workspace
git add -A && git commit -m "feat(xxx): 中文描述"
git push origin main
```

- remote：`https://github.com/daniel-smith-9504/shiyan.git`（公开仓库）
- 凭据在 `~/.git-credentials`（`credential.helper=store` 已配），**沙箱重置会丢失，需要重新写**
- PAT：用户在本会话中直接提供过（值见对话记录，**不要写进仓库文件** —— GitHub 的 secret scanning 会拦截推送）
  沙箱重置后，用下面命令重写凭据（把 `<PAT>` 换成用户给的值）：
  ```bash
  printf 'https://daniel-smith-9504:<PAT>@github.com\n' > ~/.git-credentials
  chmod 600 ~/.git-credentials
  ```
- 提交信息规范：中文 + Conventional Commits 前缀（`feat` / `fix` / `docs` / `test` / `refactor` / `chore`）

---

## 4. 需要询问用户的意见 ⬅️

**接手后请先就下面几件事问用户，不要自己拍板：**

### Q1 —— AI 导师要不要接大模型？接哪家？

**已定：按用户要求不接大模型，保持纯本地规则引擎。** 若后续用户改主意，选项仍是：
- **A. 保持纯本地规则** —— 完全离线，零配置，零成本，但只能是模板化建议
- **B. 接入 OpenAI 兼容接口** —— 用户自己填 base_url + api_key（可填任何兼容 OpenAI 协议的服务，含国内各家），默认关闭，不填也能正常用全部功能
- **C. 内置离线小模型** —— 打包进 APK，体积会大几百 MB，效果一般

### Q2 —— 是否需要账号 / 云同步？

当前是**纯本地、无账号、无服务器**（这是用户上一轮明确选定的方案）。但如果用户后续想要"换设备不丢进度"，就需要引入账号体系。

**问用户：是否保持纯本地，还是要加账号 + 云同步？如果加，用什么登录方式？**

### Q3 —— 内容广度还要不要继续扩？

**已定（2026-12-04）：只做初高中的物理、化学、生物。** 科学 / 数学 / 科技 / 小学不再扩充。

现状：223 个实验，物理 79、化学 46、生物 44，三科合计 169。

**若用户后续要调整方向，可选：**
- 继续加深初中生物（人体的呼吸系统 / 泌尿系统 / 运动系统、绿色植物分类与繁殖）
- 继续加深初中化学（常见酸碱盐的性质、化学与生活）
- 继续加深高中生物（稳态与调节、神经-体液-免疫调节网络、基因表达）
- 继续加深高中物理（电磁场与电磁波、近代物理）

### Q4 —— 是否需要打包发布？

是否要出 APK 安装包 / 上架应用商店？是否需要做 Web 版部署？
（工程里有 `一键部署` 插件可直接部署 Web 版）

### Q5 —— 原版 APK 的哪些功能还没被覆盖？

逆向分析结论里提到原版有"NB 原厂 VIP/SVIP"分级体系。当前是"全免费单一档位"。

对照表 `reference/feature-parity.md` §8 的 8 项必做已全部完成，剩余差异主要在内容颗粒度（原版实验内容是服务端下发的，无法逐条复制）。

---

## 5. 关键技术备忘（踩过坑的，别再踩）

### 5.1 Flutter 3.50 的 API 变化

- **`package:flutter/material.dart` 已被弃用**，统一用 `package:material_ui/material_ui.dart`
- 完整 Material 组件库可用：NavigationBar / SegmentedButton / SearchBar / ExpansionTile / Card / Chips / Stepper / DataTable
- `withValues(alpha: ...)` 替代已弃用的 `withOpacity(...)`

### 5.2 仿真模型的写法约定

```dart
class XxxModel extends SimModel {
  @override List<SimControl> get controls => [...];      // 参数
  @override void setParam(String key, double value) {...} // 改参数
  @override void step(double dt) {...}                    // 推进一帧
  @override SimSnapshot get snapshot => SimSnapshot(...);  // 输出读数
  @override void paint(Canvas canvas, Size size) {...}    // 绘制
  @override List<SimAction> get actions => [...];         // 按钮
}
```

- **数据序列必须用 `pushCapped(list, point)`**，不要直接 `list.add()`（会无限增长）
- 读数框用 `LabPaint.readoutRow` 而非多个 `readout`（多个 `readout` 在同一行会重叠）
- `SimControl` 的档位控件要**存下标**、`optionLabels` 存显示文本，不要把实际值（如 `10`）塞进超出 min/max 的 `value`

### 5.3 字体

- `assets/fonts/KaiwuSans.ttf`（文泉驿微米黑），`LabPaint.label` 内部显式设 `fontFamily: 'KaiwuSans'`
- `flutter_test` 里若要渲染画布，需用 `FontLoader('KaiwuSans')` 载入字体，否则汉字全是豆腐块
- `tool/render_canvases.dart` 里已有现成的载入写法

### 5.4 已知的"历史包袱"

**本会话中曾因沙箱重置导致记忆与仓库真实状态脱节**，我重建了一份旧版 `mechanics.dart`（11 个模型）覆盖了仓库里更完整的版本，产生了 5 个类名冲突（`FreeFallModel` / `BuoyancyModel` / `CollisionModel` / `FrictionModel` / `InclineModel`）和 `LabPaint` / `Num` API 不兼容。

已通过 `git checkout HEAD -- <file>` 回滚。**接手时请先跑 `git log --oneline` + `git status` 核对真实状态，永远不要凭记忆重建已被覆盖的文件。**

### 5.5 分层依赖（避免循环依赖）

```
domain/ (纯领域，无 UI 依赖)
   ↓
engine/ (仿真，依赖 domain + core)
   ↓
content/ (内容，依赖 domain + engine)
   ↓
state/ + ui/ (依赖以上全部)
```

---

## 6. 常用命令速查

```bash
cd /workspace
export PATH="/opt/flutter/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

flutter analyze lib test                         # 静态检查（应为 0 issue）
flutter test                                     # 805 项测试
flutter test test/diy_test.dart                  # 单文件测试
flutter run -d chrome                            # Web 运行
flutter build web --release                      # Web 构建（已验证通过）
flutter build apk --release                      # APK 构建
flutter test tool/render_canvases.dart           # 导出画布 PNG 到 build/canvases/

git log --oneline -20                            # 看历史
git status                                       # 看工作区
git add -A && git commit -m "feat: 中文" && git push origin main
```

---

## 7. 遗留的 GitHub 授权方式说明

GitHub **公开仓库也不支持匿名写入**，必须有 token。本会话尝试过 `gh auth login` 设备码流程，但被 GitHub 限流反复卡住，最终用户直接提供了 PAT。

当前用 PAT + `credential.helper=store` 写入 `~/.git-credentials` 方式。**沙箱重置后这个文件会丢，需要重写**（见第 3 节）。

---

## 8. 一句话总结

> 工程主体已经完成：**223 个实验全部可交互、有分步引导、有配套题；15 个实验室入口对齐原版；我的作业 / 本地分享 / 帮助 / 首次引导全部落地；会员系统恒为免费；805 项测试全绿；analyze 零问题；代码已推送到 GitHub**。
> 内容方向已收窄为**只做初高中物理 / 化学 / 生物**（科学 / 数学 / 科技 / 小学保留现状不再扩充）。
> 剩下的主要是：**跑一次 APK 构建 → 继续补初中生物与初中化学 → 换应用图标 → 视觉回归核对**。
> "要不要加账号云同步"仍需要先问用户；"要不要接大模型"已按用户要求定为不接。
