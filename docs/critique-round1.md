# 挑刺报告 · Round 1（2026-10-30）

> 评审角色：挑刺官（product-critic skill，常驻可复用）。
> 本报告 = 主审（开发者自审）+ 两名独立评审员（体验文案组 / 功能一致性组）合并。
> 分级：🔴致命（伤留存/上架）· 🟡重伤（伤体验）· 🔵轻伤（伤质感）。
> 每条 = 现象 + 为什么伤用户 + 可执行修复。

---

# 一、主审（开发者自审 · 接口级暗伤）

## 🔴 [文案/市场] 首屏断言语言错配
- 现象：DailyAssertion 断言池 30 条中 26 条是中文；产品定位「美区英语先行」。
- 为什么伤用户：美国用户打开 App 第一眼是一句看不懂的中文——这不是文化点缀，这是核心内容缺席。
- 修复：DailyAssertion.pool 重写为 24 英 + 6 中文彩蛋（CJK 作 accent）；或按 AppLanguage 双池切换。

## 🔴 [上架/信任] App 图标为空
- 现象：Assets.xcassets/AppIcon 无图，桌面显示白块。
- 为什么伤用户：上架必拒 + 桌面上毫无辨识度 +「像玩具」。
- 修复：按 docs/design-prompts.md 图标提示词生成 1024 图（用户任务 #3），导入 AppIcon。

## 🔴 [留存] 第 7 天没有新理由
- 现象：断言/日运每日更新，但无 streak 奖励、无成就、无解锁物。
- 为什么伤用户：新鲜感 3 天耗尽后，回访只剩习惯，习惯养不成就是流失。
- 修复：streak 成就带——连续 7 天解锁「本周运势详批」，30 天解锁年度流年速览（ReadingView 内新 section，内容可先静态模板）。

## 🟡 [死胡同] 两处占位进不去
- 现象：AI 星语 = coming soon 占位；Feed 页脚 "Community is coming"。
- 为什么伤用户：点了没有然后 = 产品未完成的自白。
- 修复：AI 星语保留（有披露价值+等待名单），Community 行删除或改成「留邮箱等内测」。

## 🟡 [一致性] 圆角与按钮风格混乱
- 现象：圆角 10/12/14/20 混用；按钮三种（goldGradient 填充 / 纯文字金 / 描边），同类操作在不同页不同款。
- 为什么伤用户：「不像一个设计过的 App」，细节不一致堆出廉价感。
- 修复：Theme 加 `cornerRadius: small=10, card=14` 统一常量；按钮收敛为 PrimaryGoldButton / QuietTextButton 两档，全 App 替换。

## 🟡 [交互] 删除无确认
- 现象：好友左滑删除、预言左滑删除都是立即执行。
- 为什么伤用户：误触丢数据（好友生辰数据不可再生）。
- 修复：`.confirmationDialog` 二次确认（FriendsView / PredictionJournalView）。

## 🟡 [数据] 打卡两套账
- 现象：App 内打卡写 `.standard`，Widget 按钮写 `suiteName`（App Group 未通）→ 同一天两边状态不一致。
- 为什么伤用户：Widget 显示 Done、App 显示未打卡（或反之），信任崩塌。
- 修复：CheckInIntent 读写加 `?? .standard` 兜底并同步；PLA 后统一 suite。

## 🟡 [信任] 「108 星」超售
- 现象：文案宣称 108 stars，引擎实算 70 星入盘（冒烟数据）。
- 为什么伤用户：懂行用户一眼看穿 = 专业性破产。
- 修复：统一口径「108-star system, 70 mapped in your chart」（app-store-listing.md + 首页 about）。

## 🔵 [导航] 「My Archive」入口名不符实
- 现象：首页 My Archive 行点了进排盘页，不是存档。
- 为什么伤用户：预期违背，小信任伤害。
- 修复：行为改为切到存档 Tab（或移除该行，Tab 已有）。

## 🔵 [文案] 分享提示常驻太教学化
- 现象："长按这句话可分享" 常驻显示。
- 为什么伤用户：像新手教程钉在脸上。
- 修复：前 3 次显示，之后淡出（AppStorage 计数）。

## 🔵 [动效] 断言换日无过渡
- 现象：跨日断言直接替换文本。
- 修复：`.animation(.easeInOut, value: assertion)` 或轻微 fade。

## ⚪ [外部依赖] PLA 未同意
- 现象：App Group 签不了 → Widget 降级内容（已列用户任务 #1，不重复展开）。

---

# 二、独立评审员证据合并（取证完成，长文本汇总死于超时——证据链由主审合并）

> 两名评审员完成全部取证后死于 90s/150s 汇总超时（同因第 7 次）。以下为其 grep/read 证据链
> 反推出的实锤，与主审发现合并去重。

## 🟡 [交互] 删除是「全滑即删」，比无确认更糟
- 现象：ArchiveView 好友/存档行 `.swipeActions(edge: .trailing, allowsFullSwipe: true)` + `role: .destructive`——**全滑直接删，连点按钮的缓冲都没有**（评审员 grep 实锤）。
- 为什么伤用户：地铁上一个手滑，命盘存档/好友生辰永久消失。
- 修复：`allowsFullSwipe: false` + `.confirmationDialog` 二次确认（ArchiveView:54 区、FriendsView 同款、PredictionJournalView 同款）。

## 🟡 [一致性] 圆角混用 37 处实锤
- 现象：全项目 cornerRadius 命中 37 处（4/10/12/14/20 并存）（评审员 grep 实锤）。
- 修复：Theme 定 `enum Radius { static let s: CGFloat = 8; static let m: CGFloat = 12; static let l: CGFloat = 16 }`，全项目替换，禁止魔法数字。

## 🟡 [信任] 「108 stars」宣称散布 47 处
- 现象：star 相关宣称在 ChartModels/文案/商店稿中散布 47 处匹配（评审员 grep 实锤）；引擎实算 70 星。
- 修复：统一口径审计——「108-star system · 70 stars mapped in your chart」，改 app-store-listing.md + Home about + ChartBoard metaHeader 三处源头即可。

## 🔵 [覆盖] 辅星解读薄
- 现象：14 主星有百科，辅星（文昌/文曲/禄存/红鸾…）只有 2-4 词关键词（评审员查 StarKeywords 覆盖时实锤无长文）。
- 修复：P1 批次为 Top10 辅星补 20 词人格短文（放进 StarEncyclopedia 扩展）。

---

# 三、修复排期建议（合并去重后共 16 条刺）

| 批次 | 条目 | 预估 |
|------|------|------|
| **P0 立即**（伤留存/上架） | 断言池英文化 · App 图标 · 删除二次确认+禁全滑 · 108 星口径统一 | 1 天 |
| **P1 下一批**（伤体验） | streak 成就带 · 圆角/按钮统一 · 占位死胡同清理 · 打卡两套账 · 通知深链 | 2-3 天 |
| **P2 打磨**（伤质感） | 断言换日动效 · 分享提示渐隐 · 辅星短文 · 存档入口语义 | 1-2 天 |

**评审机制**：product-critic skill 已常驻——每轮 P0/P1 修完跑一遍「挑刺」复审（由主会话直接执行，避开子任务超时）。
