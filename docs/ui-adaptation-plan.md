# PurpleStar UI 深度适配：审计 + 规划

日期：2026-10-29。目标：**西方审美外壳 + 中国玄学内核**（罗盘等东方元素做视觉主角）。

> 实施状态（2026-10-29 已全部落地）：设计系统（Theme/Components/LuopanView）+ 四屏
> 重写全部完成，xcodebuild BUILD SUCCEEDED，新 UI 字符串已验证进二进制。
> 视觉效果待真机/模拟器肉眼确认（本机无截图工具链）。

---

## 一、现状审计（v0.1 脚手架）

### 总体诊断
v0.1 是功能优先的脚手架：管线/引擎/布局骨架正确，但视觉是「通用深色 App」水准，
离「让西方用户一眼感到神秘高级」还有明显差距。

### 分屏问题清单

| 屏幕 | 现状 | 问题 |
|---|---|---|
| HomeView | 渐变紫底 + ✦ emoji + 两个文本按钮 | emoji 廉价；无视觉主角（缺罗盘/星图）；serif 标题可以但排版松散；CTA 渐变俗气 |
| BirthInputView | 卡片表单 | 偏「设置页」，无仪式感；中英混排无主次（应英文为主中文点缀）；城市下拉冗长；缺少「真太阳时」解释的可视化 |
| ChartBoardView | 4×4 网格 + 中宫 4 格拼接 | 中宫信息碎成 4 格不连贯；格子信息密但无层级；金线框生硬；大限条像进度条组件；无星图氛围 |
| PalaceDetailView | 分节卡片 | 最接近可用；但星曜行缺「含义关键词」（西方用户无从解读）；自化说明太术语化 |
| 全局 | Theme 7 个颜色 | 无字体规范/间距规范/组件库；无动画；CJK 与拉丁字体无搭配策略 |

### 缺失的「中国元素」
- 罗盘（luopan）——完全没有，这是最强的东方符号
- 印章/篆刻元素、祥云/云纹、干支环、二十八宿刻度、太极
- 星曜的英文意象（紫微=Emperor 等）虽有 Glossary 但 UI 未用起来

## 二、适配原则（设计语言：Imperial Night 帝王夜空）

1. **西方审美 = 现代 iOS 质感**：SF 字体体系 + serif 标题（New York）、大留白、
   玻璃拟态卡片（ultraThinMaterial 感）、发丝金线（0.5–1pt）、柔和渐变、克制动效
   （参考 Nebula 的神秘渐变、Co-Star 的冷静排版、CHANI 的编辑感）。
2. **中国内核 = 三大符号系统**：
   - **罗盘 Luopan**：签名组件——三层同心环（外环十二地支 + 中环八卦 + 内环二十八宿刻度），
     中心太极，金色发丝线，指针指向命宫；首页 hero、命盘中宫、加载态复用。
   - **印章 Seal**：朱砂红方形印记（命宫/身宫标记、章节落款）。
   - **干支/星曜纹样**：天干地支环、星点、祥云角饰。
3. **语言策略**：英文为主（UI 文案全英文），中文为文化点缀
   （宫位/星曜名以「English · 中文」双行呈现，中文用 serif 提升质感）。
4. **色彩**：宇宙靛蓝紫底（#0D0F24 → #1A1440）；金 #D9B36A（主线）；
   朱砂 #DB5440（强调/忌）；玉 #5CB89E（禄）；星紫 #9D85FA。
   四化配色：禄=玉绿、权=金橙、科=星紫、忌=朱砂。

## 三、设计系统 API（底座，已实现于 PurpleStar/DesignSystem/）

- `Theme`：色板（bgTop/bgBottom/card/gold/goldBright/vermilion/jade/starPurple/
  textPrimary/Secondary/Tertiary + heroGradient/goldGradient）+ 旧名兼容别名
- `AppFont`：title(serif) / cjkAccent(serif) / body / caption 等
- 组件：`CosmicBackground`（渐变+星点+云纹角饰）、`GlassCard`、`SectionHeader`
  （英文大标题+中文小注）、`SealStamp`（朱砂印章）、`ChipBadge`、`SiHuaBadge`、
  `BrightnessBadge`、`GoldHairline`
- `LuopanView`：罗盘组件（size / highlightBranch 指针 / 慢速自转）

## 四、任务分区（并行，3 子任务各守互斥文件）

| 任务 | 负责文件 | 要点 |
|---|---|---|
| A 首页+输入 | HomeView.swift、BirthInputView.swift（可新建 HomeComponents.swift） | 电影感首页：罗盘 hero + serif 标题 + 单一 CTA；输入页仪式感表单（玻璃卡、英文主文案、真太阳时可视化解释） |
| B 命盘 | ChartBoardView.swift（可新建 ChartBoardComponents.swift） | 帝王星图：金色发丝网格 + 中宫嵌迷你罗盘（指针指命宫）+ 宫格层级化 + 大限时间线；保留 PreviewData |
| C 详情+内容 | PalaceDetailView.swift（可新建 StarKeywords.swift） | 编辑部风格详情 + 星曜英文关键词（14 主星全量 + 辅星/煞星简注）+ 自化/借宫通俗解释 |

集成与最终编译验证由主会话统一执行（子任务不跑 xcodebuild，避免构建锁冲突）。

## 五、验证口径（诚实分层）

- 编译层：xcodebuild 全 target BUILD SUCCEEDED
- 代码层：组件 API 引用一致、无悬空引用
- 视觉层：**无法截图验证**（iOS 26.3 模拟器 runtime 缺失、真机无截图工具）——
  视觉效果需用户跑起来肉眼确认
