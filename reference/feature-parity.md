# 原版功能对照表（NB实验室 3.3.0 → 开物实验室）

> 分析对象：`nb-lab-3.3.0-v1p.apk`（SHA256 `7c1245…bc4bc`）
> 分析日期：2026-12-03
> 原则：**功能形态与原版一一对应；所有付费点与云端依赖全部剔除**；数据 100% 本地存储。

---

## 1. 原版技术画像

| 项 | 原版 | 开物实验室 |
| --- | --- | --- |
| 包名 | `com.nobook.experimentalStu` | `kaiwu_lab` |
| 版本 | 3.3.0（versionCode 1787068800） | 1.0.0+1 |
| 应用名 | NB实验室 | 开物实验室 |
| 技术栈 | Flutter + Dart，逻辑用 **VMProtect** 加密（`.vmprotect.text0..3` 段），运行时解密加载 | Flutter + Dart，源码自研 |
| SDK | minSdk 24 / targetSdk 36 | 同量级 |
| 混淆 | `res/` 资源名混淆为短哈希；服务端权威校验会员 | 不混淆 |
| 内容分发 | 实验/题目**在服务端**，不在 APK 内 | 全部内置在包内 |

> **关键结论**：原版的实验清单与题目是服务端下发的，APK 内不存在。
> 因此"功能一一对应"可对齐的是**信息架构与功能形态**，而非逐条内容。本表以此为准。

---

## 2. 四大入口

原版首页引导页 `assets/flutter_assets/assets/images/guide/` 直接给出了 4 个板块：

| 原版 | 资源 | 开物实验室 | 状态 |
| --- | --- | --- | --- |
| 学习 | `guide_learn.jpg` | 首页 / 探索页 → 实验页 | ✅ 已覆盖 |
| DIY | `guide_diy.jpg` | DIY 实验室页 | ⚠️ 需升级（见 §5） |
| 考试 | `guide_exam.jpg` | 题库页 / 组卷考试页 | ✅ 已覆盖 |
| AI | `guide_ai.jpg` | 学习建议（本地规则引擎） | ✅ 形态一致（按用户要求**不接大模型**，纯本地实现） |

---

## 3. 学科 × 学段

原版 `subjectPage/` 与 `subject_select_*.png` 给出完整矩阵：

| | 物理 | 化学 | 生物 | 科学 |
| --- | --- | --- | --- | --- |
| 小学 | — | — | — | ✅ `xiaoke.png` |
| 初中 | ✅ `junior-physics` | ✅ `junior-chemistry` | ✅ `junior-biology` | — |
| 高中 | ✅ `senior-physics` | ✅ `senior-chemistry` | ✅ `senior-biology` | — |

**开物实验室现状**：学段只有 初中/高中（缺 **小学**）；学科为 物理/化学/生物/**科技**/数学（缺 **科学**，多出科技与数学）。

对齐动作：
- 新增 **小学** 学段
- 学科口径调整为 物理/化学/生物/**科学**，其中「科学」承载原版家庭、体育运动、近代科学史等综合内容
- 现版的「科技」定位为信息科技/通用技术，**保留**（属超纲拓展，不与原版冲突）
- 「数学」**保留**（超纲拓展）

---

## 4. 实验室矩阵

原版 `new/subject_lab/` 共 15 个实验室 + 我的实验 + 学习计划：

| 原版实验室 | 资源 | 对应开物实验室知识模块 |
| --- | --- | --- |
| 受力实验室 | `shouli_lab.png` | `phy-mech` 运动和力 ✅ |
| 电与磁实验室 | `dianyuci_lab.png` | `phy-elec` + `phy-senior-elec` ✅ |
| 电化实验室 | `dianhua_lab.png` | `chem-reaction` 反应原理 ✅（需细化） |
| 光学实验室 | `guangxue_lab.png` | `phy-light` + `phy-senior-optics` ✅ |
| 热学实验室 | `rexue_lab.png` | `phy-heat` 热与能量 ✅ |
| 无机实验室 | `wuji_lab.png` | `chem-matter` ✅（需细化） |
| 有机实验室 | `youji_lab.png` | ❌ 缺失 |
| 近代实验室 | `jindai_lab.png` | ❌ 缺失（近代化学/科学史） |
| 理学实验室 | `lixue_lab.png` | `phy-senior-mech` ✅ |
| 科学实验室 | `kexue_lab.png` | ❌ 缺失（综合科学） |
| 生学实验室 | `shengxue_lab.png` | `bio-*` 四个模块 ✅ |
| 家庭实验室 | `jiating_lab.png` | ❌ 缺失（生活科学） |
| 体育运动实验室 | `liyuyundong_lab.png` | ❌ 缺失 |
| 我的实验室 | `my_exp_lab.png` | DIY 实验室 ✅ |
| 学习计划 | `study_plan_lab.png` | 学习计划页 ✅ |

对齐动作：按 15 个实验室口径重组知识模块树（现版 21 个模块是按知识点切的，与原版「实验室」入口不对齐），并补齐 有机 / 近代 / 科学 / 家庭 / 体育运动 5 个实验室。

---

## 5. 个人中心

原版 `new/user_center/` 7 个入口 + 散落功能：

| 原版功能 | 资源 | 开物实验室 | 状态 |
| --- | --- | --- | --- |
| 我的实验 | `my_experiment.png` | DIY 保存的自定义实验 ✅ | ✅ |
| 我的作业 | `my_homework.png` | ❌ 缺失 | **待补** |
| 我的账户 | `my_account.png` | 无账户（纯本地，符合设计） | 🚫 按要求剔除云端 |
| 我的收藏 | `my_sc.png` | 收藏夹 ✅ | ✅ |
| 礼品 | `gift_user.png` | ❌ | 🚫 属营销/付费，剔除 |
| 帮助 | `help.png` | ❌ 缺失 | **待补**（本地帮助） |
| 关于 | `about.png` | ✅（个人信息页内） | ✅ |
| 意见反馈 | `feedback_pencil_ico.png` | ❌ | 🚫 原版提交到云端，改本地说明 |
| 分享 | `header_share.png` | ❌ 缺失 | **待补**（分享实验/截图到本地） |
| 帮助中心 | `help_center/` | ❌ | 🚫 原版为云端文档，改为内置 |
| 客服 | `customer_qr.png` | ❌ | 🚫 商业客服，剔除 |
| 加入班级 | `join_class_r/w.png` | ❌ | 🚫 班级依赖云端账号，剔除 |
| 学科推荐流 | `subjectPage/streamer/` | 探索页 ✅ | ✅ |
| 学习主题中心 | `entryCard/learn_topic_center_img.png` | 知识模块 ✅ | ✅ |
| 题库/题目 | `question_ico.png` | 题库页 ✅ | ✅ |
| 首次引导 | `tryGuide/try_*.png` | ❌ | **待补**（本地引导页） |

---

## 6. 付费点 —— 全部剔除

| 原版付费形态 | 资源 / 证据 | 处理 |
| --- | --- | --- |
| VIP / SVIP 双档会员 | `header_vip.png`、`header_svip.png`、`vip_card_bg.png`、`svip_card_bg.png`、`svip_badge.png`、`vip_crown(_no).png`、`has_vip.png`、`no_vip.png` | **删除**，单一「全部功能 · 永久免费」 |
| 升级会员引导 | `header_buy_vip.png`、`userupgrade.png`、`upgrade-bg.png`、`vip_tip_bg/pointer.png` | **删除** |
| 购买成功页 | `new/buy_success/`（bg/qr/ribbon/title）、`dialog/buy_success.png` | **删除** |
| 支付方式 | `pay_icon_wx.png`、`pay_icon_zfb.png`、`applepay.png` | **删除** |
| 钻石 / 币 | `diamond_phy/chem/bio/sci.png`、`diamond_novip.png`、`prize-icon.png` | **删除** |
| 免费实验礼包 | `free_experiment_gift/` | **删除**（营销） |
| 广告 | `ad_continue_btn.png` | **删除** |
| 订阅弹窗 | `user_dialog_subscribe.png` | **删除** |

开物实验室现状：`Entitlement` 保留同名同构结构但 `price = 0` 且恒为已解锁，**全工程无任何购买入口、无价格数字、无付费墙** ✅

## 7. 云端与账号 —— 全部剔除

| 原版云端依赖 | 证据 | 处理 |
| --- | --- | --- |
| 微信登录/支付 | `com.jarvan.fluwx.*`、`FluwxWXEntryActivity` | 剔除 |
| QQ 登录 | `com.tencent.tauth.AuthActivity`、`tencent_kit` | 剔除 |
| 华为账号 | `HwIdSignInHubActivity`、`AccountSignInHubActivity` | 剔除 |
| 支付宝 | `com.alipay.sdk.app.*`（6 个 Activity） | 剔除 |
| 极光推送 JPush | `cn.jpush.android.*`、`JPUSH_MESSAGE` 权限 | 剔除 |
| 华为 HMS（推送/应用市场/OTA 更新） | `com.huawei.hms.*`、`com.huawei.updatesdk.*` | 剔除 |
| 应用自更新 | `com.azhon.appupdate.*` | 剔除 |
| 神策埋点 / 腾讯移动统计 | `com.sensorsdata.analytics.*`、`librum-native-core.so` | 剔除 |
| 渠道 / 一键登录 | `assets/openinstall`、`supplierconfig.json`（vivo） | 剔除 |
| Google Play Core / GMS | `com.google.android.play.core.*` | 剔除 |
| 教务系统对接 | `edu.cn/jwxt/geetest` + 极验验证码页 `gt4-index.html` | 剔除 |
| 设备指纹类权限 | 定位、相机、麦克风、电话状态、`QUERY_ALL_PACKAGES`、`REQUEST_INSTALL_PACKAGES` | 剔除 |

开物实验室现状：**无账号、无服务器、无网络请求**，数据全部 `shared_preferences` 本地持久化 ✅

---

## 8. 对齐任务清单

### 必做（全部已完成 ✅）
1. 新增 **小学** 学段 — `GradeStage.primary`，配套 4 个小学科学实验
2. 学科口径补 **科学**（家庭 / 体育运动 / 近代 / 综合）— `Subject.science`，共 16 个实验，分布在 5 个模块（2026-12-04 起不再扩充，见 §9）
3. 知识模块树按原版 **15 个实验室** 重组 — `lib/content/labs.dart` 定义 `ContentLabs.all`（15 项），首页横滑条 + 实验室页；模块从 21 扩到 27
4. 补 **学习记录导出/导入** — `lib/core/backup.dart` + `lib/core/file_io.dart`（native / web / stub 三套实现），备份含作业
5. **我的作业** 功能 — `lib/domain/homework.dart` + `lib/ui/pages/homework_page.dart`，支持从错题本 / 按学科抽题 / 手动选题组建，逐题作答并统计正确率
6. **分享** 功能（本地） — `lib/core/share.dart`（native 走系统分享面板、web 走浏览器下载），实验页分享实验摘要、我的页分享学习小结
7. **帮助 / 首次引导** 页 — `lib/ui/pages/help_page.dart`（FAQ + 关于）与 `lib/ui/pages/guide_page.dart`（首次启动四步引导，标记后不再自动出现）
8. 教材可选（用户可选不同教材版本） — `lib/domain/textbook.dart` + 教材页

### 不做（按要求剔除）
大模型接入、账号云同步、支付、会员、广告、推送、埋点、教务系统对接、客服。

### 保留（超纲拓展，不冲突）
数学学科、科技（信息科技/通用技术）学科、本地规则引擎形态的「AI 学习建议」。

---

## 9. 后续内容方向（2026-12-04 起）

用户明确：**「只用做初高中的物理化学和生物，其他不用做」**。

| 学科 | 当前实验数 | 是否继续投入 |
| --- | --- | --- |
| 物理 | 79（初中 53 / 高中 26） | ✅ 继续 |
| 化学 | 46（初中 23 / 高中 23） | ✅ 继续 |
| 生物 | 44（初中 19 / 高中 25） | ✅ 继续 |
| 科学 | 16 | ⛔ 保留现状，不再扩充 |
| 数学 | 20 | ⛔ 保留现状，不再扩充 |
| 科技 | 18 | ⛔ 保留现状，不再扩充 |
| 小学科学 | 4 | ⛔ 保留现状，不再扩充 |

新增内容一律落在 `phy-*` / `chem-*` / `bio-*` 前缀下，`stage` 限定 `junior` / `senior`。

### 本轮（范围收窄后）新增的 21 个实验

| 学科 · 学段 | 实验 | 仿真模型 |
| --- | --- | --- |
| 物理 · 初中 | 声音是怎样产生的 | `SoundGenerateModel`（新） |
| 物理 · 初中 | 回声测距 | `EchoRangingModel`（新） |
| 物理 · 初中 | 平面镜成像 | `ParamCalcModel` |
| 物理 · 初中 | 凸透镜成像规律 | `ParamCalcModel` |
| 物理 · 高中 | 简谐运动 | `SimpleHarmonicModel`（新） |
| 物理 · 高中 | 电磁感应与能量转化 | `InductionEnergyModel`（新） |
| 生物 · 初中 | 种子的结构与萌发 | `SeedGerminationModel`（新） |
| 生物 · 初中 | 血液与血液循环 | `BloodCirculationModel`（新） |
| 生物 · 初中 | 食物链与能量流动 | `FoodChainModel`（新） |
| 生物 · 初中 | 人体的三道防线 | `ImmunityModel`（新） |
| 生物 · 初中 | 观察植物细胞 | `CellStructureModel`（复用） |
| 生物 · 初中 | 肺泡与组织的气体交换 | `BloodGasModel`（复用） |
| 生物 · 初中 | 生物的变异 | `ParamCalcModel` |
| 生物 · 初中 | 神经系统的分级调节 | `HierarchyModel`（新） |
| 生物 · 高中 | 内环境与稳态 | `HomeostasisModel`（新） |
| 化学 · 初中 | 化学反应的基本类型 | `ReactionTypeModel`（新） |
| 化学 · 初中 | 溶质质量分数的计算 | `ParamCalcModel` |
| 化学 · 初中 | 中和反应 | `ParamCalcModel` |
| 化学 · 初中 | 气体体积与压强的关系 | `ParamCalcModel` |
| 化学 · 高中 | 元素周期律 | `PeriodicTrendModel`（新） |
| 化学 · 高中 | 化学平衡常数 | `EquilibriumConstantModel`（新） |

新增模型文件：`lib/engine/models/core_lab.dart`、`lib/engine/models/core_lab2.dart`。
新增内容目录：`lib/content/catalog_core.dart`、`catalog_core2.dart`、`catalog_core3.dart`。
