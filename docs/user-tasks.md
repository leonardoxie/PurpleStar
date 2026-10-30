# 你的任务清单（App 上架 · 需要你执行）

> 我方（产品/代码/文案/材料）已全部完成，以下均为需要**你**操作的外部事项。按优先级排列。

## 🔴 本周必办（阻塞项）

- [ ] **1. 同意开发者许可协议（PLA）**
  登录 developer.apple.com → 顶部横幅「Program License Agreement」→ Review & Agree。
  ⚠️ 不办则：Widget 无法启用真实数据、App Group 签名失败。
  ✅ 办完告诉我，我 5 分钟内开启 App Group（文件已备好）。

- [ ] **2. 完成税务/银行业务信息**
  App Store Connect → Agreements, Tax, and Banking → 逐项填写（个人/公司主体、税务表、收款账户）。
  不办则无法上架收费（即便限时免费也需要协议生效）。

## 🟡 素材与决策（11/7-11/10 前）

- [ ] **3. 批量生成图标 + 商店截图素材**
  用文生图模型跑 `docs/design-prompts.md` 里的提示词（App Icon 章节优先，1024×1024）。
  商店截图需要 6.7" ×3 张 + 5.5" ×3 张（背景/装饰素材生成后我负责合成与文案排版）。

- [ ] **4. App 名称拍板（11/10 前）**
  三候选见 `docs/app-store-listing.md` 与 `docs/submission-checklist.md`：
  A. Purple Star: Zi Wei Astrology（推荐）
  B. Zi Wei Astrology: Purple Star
  C. Purple Star Chart 紫微斗数

- [ ] **5. 隐私政策托管地址**
  `docs/privacy-policy.md` 已成稿 → 需要一个公开 URL（GitHub Pages / 任意网页均可）。
  提审时填入 App Store Connect。文末联系邮箱记得补上你的邮箱。

## 🟢 提审时（11/13-11/15）

- [ ] **6. App Store Connect 新建 App，按 `docs/app-store-listing.md` 填写**
  （名称/副标题/关键词/描述/审核备注已写好可直接粘贴）

- [ ] **7. 年龄分级问卷**
  逐题答案已在 `docs/submission-checklist.md`，照抄即可（结论 4+）。

- [ ] **8. 加密出口合规声明**
  选「标准加密豁免」（仅 HTTPS）。

- [ ] **9. 上传构建 + 提交审核**
  我把构建打好了你上传（或我用 altool/Transporter 直传，到时给我 App Store Connect 的 API key）。

## 📋 持续事项

- [ ] **10. 真机走查体验**（装好的最新版重点验证）：
  - 「我的」→ 编辑个人信息（含出生地可编辑 ✅ 刚修复）→ 保存后信息保留
  - 各输入框点击手感（已做防御性修复，如仍有异常告诉我具体页面）
  - Launch Offer 三处标注 / AI 星语披露弹窗 / 价格页

- [ ] **11. TikTok 内容启动**（增长主渠道，上架后立刻）
  星曜人格系列内容脚本我可以写——你说一声就出。

---

**当前状态**：最新版已装机（含出生地编辑修复 + 输入框修复 + 限时免费 + AI 预留）。
倒排目标不变：**11 月 15 日前提审**。
