# PurpleStar（紫微斗数 · Purple Star Astrology）

面向海外市场的 iOS 紫微斗数排盘 App ——「来自东方的玄学力量」。
以开源项目 [Renhuai123/ziwei-doushu](https://github.com/Renhuai123/ziwei-doushu) 的排盘引擎为内核。

## 当前状态（v0.2 视觉适配完成）

- ✅ SwiftUI App（iPhone/iPad，iOS 17+）+ **Imperial Night 视觉体系**：
  DesignSystem/（色板+字体规范+玻璃卡+朱砂印章+四化徽章）+ LuopanView 罗盘签名组件
  （十二地支环+八卦+二十八宿刻度+太极+命宫指针），四屏全部按西方审美×中国内核重写，
  英文主文案 + 中文 serif 点缀；星曜英文关键词库（StarKeywords.swift）
- ✅ 排盘引擎：ziwei-doushu 的 TypeScript 引擎经 esbuild 打包为单个 JS，
  通过 JavaScriptCore 在**纯本地**运行（隐私卖点：出生数据不出设备）
- ✅ 完整管线：钟表时间 → 真太阳时（经度差 + 均时差）→ 晚子时换日（23:00–23:59 按次日）
  → generateChart() 十二宫排盘
- ✅ **P0 爆点三件套**：Star Twin 名人同盘（引擎名人盘库多维匹配 + Top5）、
  分享海报（ImageRenderer 渲染 + ShareLink 病毒外传）、格局检测卡（1119 行格局库 + 命宫摘要）
- ✅ **社交裂变层**：好友星盘（本地好友库 + 替朋友排盘）、星盘对比/合盘（四维评分 + 判词 +
  可分享判词卡）、好友邀约悬念卡（「我替你排了盘」→ TA 必须装 App 看全盘）
- ✅ **分页架构 + 存档 + 发现页**（v0.3）：TabView 四分页（排盘/存档/发现/我的）、
  排盘自动存档（ChartStore）、MapKit 地图选出生地（自动经纬度+时区，废弃手动输入）、
  发现页内容流（今日星曜/古籍智慧/个人星象）、原生化 UI（去网页感）
- ✅ 名人同盘引擎 API：`matchFamousTwinFromBirth` / `patternsFromBirth` / `compareCharts` /
  `friendTease`（均含冒烟测试）
- ✅ 传统 4×4 命盘布局（巳午未申/辰酉/卯戌/寅丑子亥 + 中宫），宫位详情
  （主星/辅星/煞星、亮度、四化、自化、大限、空宫借星）
- ✅ 大限条、农历/四柱/五行局/命主身主 中宫信息
- ✅ 引擎冒烟测试（Engine/smoke-test.js）+ 编译验证通过

## 目录结构

```
PurpleStar/
├── PurpleStar.xcodeproj/       # Xcode 工程（objectVersion 77，文件同步组）
├── PurpleStar/                 # App 源码（自动同步进 target）
│   ├── PurpleStarApp.swift     # 入口 + 主题色
│   ├── DesignSystem/
│   │   ├── Theme.swift          # 「Imperial Night」色板 + 字体规范
│   │   ├── Components.swift     # GlassCard/SealStamp/SiHuaBadge/CosmicBackground…
│   │   └── LuopanView.swift     # 罗盘签名组件（十二地支环+八卦+二十八宿+太极+指针）
│   ├── Models/
│   │   ├── ChartModels.swift   # 引擎 JSON 的 Codable 镜像
│   │   └── Glossary.swift      # 中英术语表（宫位/星曜/亮度/四化）
│   ├── Engine/
│   │   └── ZiweiEngine.swift   # JavaScriptCore 桥（JSON 进出，线程安全）
│   ├── Views/
│   │   ├── HomeView.swift      # 首页（罗盘 hero + "Cast My Chart"）
│   │   ├── BirthInputView.swift# 出生信息表单（城市预设含经度/时区）
│   │   ├── ChartBoardView.swift# 4×4 命盘 + 罗盘中宫 + 大限条
│   │   └── PalaceDetailView.swift # 宫位详情（星曜英文关键词）
│   ├── Resources/
│   │   └── ziwei-engine.js     # ← Engine/ 构建产物（勿手改）
│   └── Assets.xcassets/
├── Engine/                     # TS 引擎（构建期）
│   ├── src/entry.ts            # 原生 API 入口（ZiweiNative 全局对象）
│   ├── lib/ziwei/              # 引擎核心（拷自 ziwei-doushu）
│   ├── build.sh                # esbuild 打包 → Resources/ziwei-engine.js
│   └── smoke-test.js           # node 冒烟测试
└── docs/
    ├── competitor-research.md  # 海外竞品调研报告
    ├── ui-adaptation-plan.md   # UI 深度适配：审计 + 规划（Imperial Night 设计语言）
    ├── competitive-strategy.md # 竞品深研 + 差异化打法 + 爆点功能矩阵（ICE）
    └── design-prompts.md       # 文生图提示词（图标/海报/星曜插画/商店素材）
```

## 构建

```bash
# 1. 构建引擎 JS bundle（改了 Engine/ 后需要重跑）
cd Engine && npm install && bash build.sh && node smoke-test.js

# 2. 编译 App
xcodebuild -project PurpleStar.xcodeproj -scheme PurpleStar \
  -destination 'generic/platform=iOS' build
# 或直接用 Xcode 打开 PurpleStar.xcodeproj 运行
```

## 引擎 API（Engine/src/entry.ts → JS 全局 ZiweiNative）

- `generateChartFromInput(inputJSON) → { ok, chart, meta }`
  input：公历年月日 + 钟表时分 + gender + 可选 longitude/utcOffsetMinutes/
  unknownTime/leapMonth。meta 含真太阳时校正量、实际排盘日、时辰支。
- 辅助：`lunarToSolar` / `lunarMonthDayCount` / `leapMonthOfLunarYear`（农历生日输入备用）

## 改名/上架前必改清单

1. **产品名**：Purple Star（工作名）。改名同步改：
   - pbxproj 里 `INFOPLIST_KEY_CFBundleDisplayName`
   - `PRODUCT_BUNDLE_IDENTIFIER`（当前 `cn.shineyin.PurpleStar`）
2. **App 图标**：Assets.xcassets/AppIcon 占位空
3. **签名**：当前 DEVELOPMENT_TEAM=953KSF9J32，自动签名
4. **IPAD 朝向警告**：构建有一条 orientation 警告，上架前补全或改 iPhone-only

## 后续路线（建议）

1. **AI 解读**：排盘 JSON → LLM 英文解读（竞品标配；免费摘要 + 付费深读）
2. **预言对账机制**：借鉴 Purple Tome（预言封存 → 到期对账 → 准确率）
3. **流年/大限**：引擎已出 daXians，补流年流月视图（付费点）
4. **八字模块**：lunar-javascript 已在 bundle 内，四柱已算出，可扩展
5. **多语言**：Glossary.swift 是术语基座，接 String Catalog 做正式本地化
6. **变现**：免费排盘 → 单宫解读 $1.99 / 全盘 $9.99 → 流年订阅（参考竞品定价）

## 引擎口径说明（重要）

- 真太阳时 = 钟表时间 + (经度 − 中央经线) × 4 分钟 + 均时差（NOAA 近似）
- 晚子时（23:00–23:59）按**次日**排盘（倪海厦体系/三合派标准）
- 闰月默认「月中分界」(split)，支持流派切换（next-month/prev-month/origin-month）
- 星辰亮度默认「全书派」表，可切流派（引擎支持）
