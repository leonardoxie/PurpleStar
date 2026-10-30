# 竞品 UI 布局与功能分布调研（对标落地版）

2026-10-29。配套：competitive-strategy.md（打法）、ui-adaptation-plan.md（视觉）。

## 一、竞品导航结构与功能分布

| 产品 | 底部导航 | 核心功能分布 | 增长/留存钩子 |
|---|---|---|---|
| **Co-Star** (4.3M MAU) | Today / Friends / Chart | 每日运势页（当日天象+毒舌文案）、好友对比、本命盘 | 毒舌推送被截图外传；好友合盘社交 |
| **The Pattern** | 三支柱：Your Pattern / Your Timing / Bonds + 对话 | 人格深析（无术语纯心理语言）、人生周期日历（Timing）、关系合盘（Bonds）、In-Depth 私密对话 | 「说中了」的精准感；Bonds 拉好友 |
| **Nebula** | Home / Daily / Compatibility / Profile | 每日运势、AI 掌纹扫描（病毒钩子）、付费灵媒解读、合盘、生肖百科、数字命理、**Ask Oracle 问事** | 掌纹扫描 TikTok 病毒；问事高频回访 |
| **CHANI** | Today / Learn / Journal | 每日运势 + 语音冥想、月亮日历、仪式/反思日志、占星学习内容 | 内容质量驱动订阅 |
| **Purple Tome** | Daily / Chart / Journal | 每日一页、命盘、**预言封存→到期对账**日志 | 准确率验证机制（信任资产） |

## 二、共同规律（table stakes）

1. **每日内容是留存底盘**（Today 页永远在第一位）——人人有、必须有
2. **一个病毒钩子**：掌纹扫描（Nebula）/ 毒舌推送（Co-Star）/ 预言对账（Purple Tome）
3. **合盘/关系 = 社交拉新轴**（Bonds / Friends）
4. **纯白话内容**：The Pattern 证明「零术语」才能破圈
5. **问事/占卜工具**是高频轻交互（Nebula Ask Oracle）

## 三、PurpleStar 对标落实情况

| 竞品标配 | 我们的实现 | 状态 |
|---|---|---|
| 每日内容 | DailyFortune 每日运势（个人盘确定性日运）| ✅ |
| 人格深析 | My Full Reading（命宫主星/优势阴影/领域/大限）| ✅ |
| Timing 周期 | 大限 + 流年太岁宫行 | ✅ |
| Bonds 合盘 | Synastry 四维评分 + 判词卡 | ✅ |
| Ask Oracle | 问事求签（确定性签文池）| ✅ 本轮新增 |
| 每日历法 | **今日黄历**（农历/干支/宜忌，lunar-javascript）| ✅ 本轮新增 · 独家差异化（竞品均无）|
| 语言 | 9 语 UI + App 内切换（默认跟随系统）| ✅ 本轮新增 |
| 掌纹扫描类病毒钩子 | Star Twin 名人同盘 + 悬念邀约卡 | ✅（不同物种同机制）|
| 预言对账 | — | ⏭ P1 |
| 推送/每日提醒 | — | ⏭ P1（留存刚需）|
| 月亮日历/仪式 | — | ⏭ P2 |

## 四、UI 布局采纳结论

- 底部 Tab 四页（排盘/存档/发现/我的）——与竞品 Today-first 逻辑对齐，发现页放每日内容
- 纯白话英文内容 + 中文术语点缀——The Pattern 验证的破圈路径
- 工具型轻交互（问事/黄历）放「发现」页提高打开频次
- 差异化主轴不变：**东方玄学正统性 + 可验证深度 + 名人同盘传播**
