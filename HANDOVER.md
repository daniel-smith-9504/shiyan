# 开物实验室 · 交接文档

> 本文档写给**接手的下一个 agent**。请先完整读完再动手。
> 最后更新：2026-12-03 · 对应 git commit `1a19c7f`（已推送到 GitHub `main`）

---

## 0. 三十秒速览

| 项 | 值 |
| --- | --- |
| 项目 | 开物实验室 —— 完全免费的中学虚拟实验室（Flutter） |
| 仓库 | `https://github.com/daniel-smith-9504/shiyan`（公开仓库，branch `main`） |
| 本地路径 | `/workspace/kaiwu_lab` |
| 内容规模 | **183 个实验 / 631 个操作步骤 / 568 道题 / 21 个知识模块 / 5 个学科** |
| 学科分布 | 物理 73、化学 37、生物 35、数学 20、科技 18 |
| 测试状态 | `flutter test` → **661 项全部通过** ✅ |
| 推送状态 | 已与远端完全同步，`git status` 干净 ✅ |
| 核心约束 | **所有功能永久免费，无付费点、无账号、无服务器**，数据全部存本地 |

---

## 0.5 本轮更新（2026-12-04）

本轮已完成：

1. **学习记录导出 / 导入**：`lib/core/file_io.dart` 三件套（native / web / stub）+ `backup.dart` + 「我的」页入口，支持 JSON 备份往返。
2. **教材体系**：`lib/domain/textbook.dart` + `lib/content/textbooks.dart`，覆盖人教版、沪科版、苏教版、北师大版，共 4 版 + 通用；新增「教材同步」页（首页入口），「我的」页可切换教材版本，选择结果本地持久化。
3. **课本内容补齐**：新增 30 个实验（数学 16、化学 7、生物 7），实验总数 153 → **183**，题目 474 → **568**。
4. **自由操作台**：DIY 升级为可自由探索的沙盒——装置实时可视化画布（`lib/ui/widgets/diy_canvas.dart`）、每件器材参数可拖动调节、参数随装置一起保存。
5. **原版功能对照表**：`reference/feature-parity.md`，逐项列出原版实验室矩阵、付费点与云端依赖的处理方式；原版 APK 归档为 `reference/nb-lab-3.3.0-v1p.apk`。

> 注意：原版 Dart 逻辑受 VMProtect 保护、实验内容服务端下发，因此对照表对齐的是信息架构与功能形态，不是逐条内容复制。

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
- **26 个仿真模型文件**，覆盖 5 个学科：
  `mechanics` / `mechanics_extra` / `mechanics_more` / `newton_lab` / `physics_batch3` / `batch4_physics` / `optics` / `optics_extra` / `electricity` / `electricity_extra` / `electricity_more` / `thermal` / `chemistry_sim` / `chemistry_extra` / `chemistry_more` / `chemistry_batch3` / `batch4_chem_bio` / `bio_sim` / `bio_extra` / `bio_more` / `bio_tech_batch3` / `tech_extra` / `tech_more` / `misc` / `math_sim`
- **通用模型抽象**（这是把 19 个原始模型扩展成 153 个实验的杠杆）：
  - `ParamCalcModel`：参数 → 公式 → 结果，支持 sweep 出曲线
  - `ReadingModel`：多次测量 → 平均值 / 偏差
  - `QualitativeModel`：定性现象卡片序列

#### 2.3 四大功能模块

| 模块 | 页面 | 状态 |
| --- | --- | --- |
| 虚拟实验 | `experiment_page.dart` | ✅ 153 个实验全部有装置 + 分步引导 + 读数 |
| DIY 实验室 | `diy_page.dart` | ✅ 器材库拼装，推导读数与公式，可保存自定义实验 |
| 题库与考试 | `bank_page.dart` / `exam_page.dart` | ✅ 474 道题，支持组卷考试 |
| 学习计划 | `plan_page.dart` | ✅ 按模块排期 |
| 其他 | `home_page` / `explore_page` / `practice_page` / `profile_page` | ✅ |

#### 2.4 会员系统（按要求改造）

- `Entitlement` 保留原版**同名同构**的数据结构，但每项 `price = 0`、恒为已解锁
- `AppState.defaultEntitlements` 共 4 项：全部虚拟实验 / 全部练习题 / 学习记录导出 / 无广告
- `profile_page.dart:173` 显示「全部功能 · 永久免费」，`:427` 显示「v1.0.0 · 全部功能永久免费」
- **全工程无任何购买入口、无价格数字、无付费墙**

#### 2.5 质量保障

`flutter test` → **554 项全部通过**，覆盖：
- 实验目录完整性、题目合法性
- 每个仿真模型的物理/化学正确性（回归测试）
- 数值工具与序列化往返
- **每个实验步骤的可达性**（保证学生真能把每一步做完）
- **内置字体对界面全部字符的覆盖检查**（防止空白字形）
- DIY 拼装计算（电路/力学/浮力/胡克定律等）
- 学习计划

---

### ⚠️ 未完成 / 有已知缺口

按优先级从高到低：

#### P0 —— 必须在发布前解决

1. **`flutter analyze` 未经完整验证**
   上一次完整 analyze 是在旧版本（122 实验）上跑的。当前 153 实验版本（含 `math_sim.dart` / `newton_lab.dart` / `diy.dart` / `plan.dart` 这 4 个后加文件）**没有跑过 analyze**。
   → 下一步第一件事就是 `flutter analyze lib`，把 issue 清到 0。

2. **`flutter build web` / `flutter build apk` 未经验证**
   `android/` 目录在仓库里，但没跑过完整 release 构建。

3. **AI 导师目前只是本地规则引擎**
   `lib/state/tutor.dart` 现在是纯本地规则（`nextStepHint` / `hintFor` / `reviewAdvice` / `encourage`），**没有任何大模型调用**。
   → 需要决定是否接一个可选的 OpenAI 兼容接口（可配置 base_url + api_key，默认关闭、不影响离线使用）。**这是需要询问用户意见的点，见第 4 节。**

#### P1 —— 内容与体验补齐

4. **数学学科只有 4 个实验**
   物理 73、化学 30、生物 28，数学只有 4，明显偏少。→ 至少补到 15~20 个。

5. **学习记录导出/导入**
   `Entitlement` 里写了「学习记录导出」，但 `lib/core/storage.dart` **只有 `shared_preferences` 读写，没有文件导出/导入实现**。
   → 需要加 `file_io` 三件套（`file_io.dart` + `file_io_native.dart` + `file_io_stub.dart`），导出为 JSON 文件、支持导入恢复。**这也对应用户原始需求里明确提过的「支持导出/导入」。**

6. **科技学科定位模糊**
   18 个实验（超声波、桁架、齿轮、光控、PWM、逻辑门……）偏"信息科技/通用技术"，和原版 APK 的覆盖范围是否一致需要复核。

#### P2 —— 打磨

7. 视觉回归：工程里有 `tool/render_canvases.dart` 可以把每个画布导出 PNG，需要人工核对读数框是否还有重叠。
8. 首次启动引导页 / 空状态插图。
9. 应用图标与启动图（`android/` 里的默认图标还没换）。

---

## 3. 接下来要干什么（建议执行顺序）

### 立刻做（第 1 步）

```bash
cd /workspace/kaiwu_lab
export PATH="/opt/flutter/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

flutter pub get
flutter analyze lib          # ← 先看有多少 issue
flutter test                # ← 确认 554 项仍然全绿
```

> **⚠️ 沙箱会被重置。** 本会话已发生 2 次重置，`/opt/flutter` SDK 和 `~/.pub-cache` 都会消失，但 `/workspace/kaiwu_lab` 保留。SDK 恢复方法：
> ```bash
> curl -sSL -o /tmp/flutter.tar.xz https://storage.flutter-io.cn/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz
> tar xf /tmp/flutter.tar.xz -C /opt
> ```
> 注意：必须用 `pub.flutter-io.cn` / `storage.flutter-io.cn` 镜像，否则会超时。

### 然后按优先级推进

1. **修完 analyze 的所有 issue**（照代码改，不要用脚本批量改 Dart —— 早期用脚本改坏过 5 个引擎文件）
2. **实现学习记录导出/导入**（P1-5，用户明确要求过）
3. **扩充数学学科**（P1-4，目标 15~20 个实验）
4. **接大模型导师**（P0-3，**先问用户意见**）
5. **`flutter build web --release` + `flutter build apk --release`** 全量验证
6. **视觉回归核对**（`flutter test tool/render_canvases.dart` 后看 PNG）

### Git 节奏（用户明确要求「以后干多少，存多少」）

**每完成一块功能，立刻 commit + push。** 凭据已配好：

```bash
cd /workspace/kaiwu_lab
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

现状是纯本地规则引擎（能给出"下一步做什么""这个知识点没掌握牢"这类固定话术，但不是真正的对话式 AI）。

选项：
- **A. 保持纯本地规则** —— 完全离线，零配置，零成本，但只能是模板化建议
- **B. 接入 OpenAI 兼容接口** —— 用户自己填 base_url + api_key（可填任何兼容 OpenAI 协议的服务，含国内各家），默认关闭，不填也能正常用全部功能
- **C. 内置离线小模型** —— 打包进 APK，体积会大几百 MB，效果一般

**建议问用户：是否需要真正的对话式 AI 导师？如果要，是接 OpenAI 兼容接口让用户自己配，还是你有指定的模型服务？**

### Q2 —— 是否需要账号 / 云同步？

当前是**纯本地、无账号、无服务器**（这是用户上一轮明确选定的方案）。但如果用户后续想要"换设备不丢进度"，就需要引入账号体系。

**问用户：是否保持纯本地，还是要加账号 + 云同步？如果加，用什么登录方式？**

### Q3 —— 内容广度还要不要继续扩？

现在 153 个实验，物理已经 73 个（占一半）。数学只有 4 个。

**问用户：接下来优先扩哪个方向？**
- 补数学到 20 个（补短板）
- 继续加物理的深度实验（拓展已有强项）
- 加更多"科技/通用技术"实验
- 或者当前 153 个已经够了，转去做导出/导入、AI 导师等体验功能

### Q4 —— 是否需要打包发布？

是否要出 APK 安装包 / 上架应用商店？是否需要做 Web 版部署？
（工程里有 `一键部署` 插件可直接部署 Web 版）

### Q5 —— 原版 APK 的哪些功能还没被覆盖？

逆向分析结论里提到原版有"NB 原厂 VIP/SVIP"分级体系。当前是"全免费单一档位"。

**问用户：原版除了实验/题目，是否还有别的付费点（比如特殊装置、导出报告、组卷）需要一比一保留功能形态（只是免费）？**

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
cd /workspace/kaiwu_lab
export PATH="/opt/flutter/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

flutter analyze lib                              # 静态检查
flutter test                                     # 554 项测试
flutter test test/diy_test.dart                  # 单文件测试
flutter run -d chrome                            # Web 运行
flutter build web --release                      # Web 构建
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

> 工程主体已经完成：**153 个实验全部可交互、有分步引导、有配套题；会员系统恒为免费；554 项测试全绿；代码已推送到 GitHub**。
> 剩下的主要是：**跑 analyze 清零 → 补学习记录导出/导入 → 扩数学 → 决定要不要接大模型导师 → 出安装包**。
> 其中"要不要接大模型"和"要不要加账号云同步"需要先问用户。
