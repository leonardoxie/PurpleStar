# PurpleStar 设计素材 · 文生图提示词（批量生成用）

2026-10-29。配合 docs/competitive-strategy.md 的爆点功能与「Imperial Night」设计语言。
所有提示词已按 Midjourney / DALL-E / SDXL 通用语法写好，可直接复制。

---

## 〇、风格总锚（每个 prompt 末尾追加，保证全案一致）

**Style anchor（英文，追加到所有素材 prompt 末尾）：**

```
Imperial Night style, deep cosmic indigo and midnight purple background (#0D0F24 to #1A1440),
antique gold linework (#D9B36A), vermilion red accents (#DB5440), jade green highlights (#5CB89E),
serene mystical premium mood, fine gold hairline details, soft stardust glow,
modern minimal composition with Tang dynasty and Song dynasty aesthetic sensibility,
clean negative space, high-end editorial quality, no text, no watermark, no letters
```

**Negative prompt（通用）：**

```
text, letters, words, watermark, logo, signature, low quality, blurry, oversaturated,
cartoonish, cheap 3D render, plastic, cluttered composition, modern photograph elements,
western zodiac symbols, tarot cards
```

**尺寸速查**：App 图标 1024×1024；iPhone 截图 1290×2796；分享海报 1170×1560(3:4) 或 1080×1920(9:16)；
TikTok 封面 1080×1920；星曜插画 1024×1024；装饰元素 1024×1024 透明底。

---

## 一、App 图标（5 个方案，1024×1024）

**A1 罗盘紫微（主推）**
```
App icon design, centered ancient Chinese luopan compass seen from directly above,
concentric gold rings with subtle bagua trigram marks, a single glowing purple star
(紫微 Polaris) at the compass center radiating soft violet light,
deep indigo background, gold rim light around the icon edge,
minimal, iconic, instantly readable at small size
```

**A2 太极星轨**
```
App icon design, elegant taiji yin-yang symbol rendered in gold and deep purple,
surrounded by a delicate orbit of tiny stars forming a circular star trail,
deep indigo background, minimal and symbolic
```

**A3 帝王印章**
```
App icon design, a vermilion red Chinese imperial seal stamp with a single stylized
purple star character carved inside, slightly rotated, embossed gold border,
deep indigo paper texture background, luxurious and ancient
```

**A4 紫微星**
```
App icon design, one brilliant purple-gold star (North Star / Polaris) glowing intensely
against deep cosmic indigo, faint concentric orbit rings around it,
subtle Chinese cloud motifs (祥云) in the corners, minimal and iconic
```

**A5 十二宫盘**
```
App icon design, a miniature 4x4 Chinese astrology chart grid drawn in fine gold lines
on deep indigo, tiny star dots in each square, center square holds a glowing purple star,
abstract and geometric, reads well at 40pt
```

## 二、启动屏 / 首页 Hero 背景（1290×2796 竖版）

```
Vertical hero background for a premium astrology app launch screen,
a grand ancient Chinese luopan compass floating in a starry cosmic night sky,
viewed slightly from below, gold rings catching light, misty nebula in indigo and violet,
scattered gold stardust, faint Forbidden City roof silhouette at the very bottom,
vast negative space in the upper third for a headline,
cinematic, awe-inspiring, mysterious
```

## 三、分享海报背景（病毒载体，3:4 = 1170×1560）

**S1 主星身份卡背景**
```
Vertical share-card background, deep cosmic indigo silk texture with subtle woven cloud
motifs (祥云), a large faint circular luopan outline centered in gold hairlines,
a single constellation of stars glowing in the upper area shaped like a purple emperor star,
gold particles drifting, elegant vignette edges, generous empty center area for portrait
and typography overlay
```

**S2 Star Twin 卡背景**
```
Vertical share-card background, split composition concept: two glowing constellation
figures facing each other across a gold hairline axis, deep indigo night sky,
imperial gold borders with subtle Chinese fret pattern (回纹), star dust bridge
connecting the two figures, romantic and majestic, empty middle band for text
```

**S3 海报·帝王叙事**
```
Vertical poster background, silhouette of the Forbidden City rooftops under a vast
purple-gold starry sky, the Big Dipper and Polaris prominent and stylized in gold,
thin gold compass rings overlaid like a celestial map, mist at the horizon,
cinematic grandeur, space at top and bottom for typography
```

## 四、十四主星角色插画（1024×1024，一套 14 张，角色概念画）

统一追加风格锚 + `character concept art, centered bust portrait, dark background, gold rim light`。

| 星 | 角色概念 | prompt 补充 |
|---|---|---|
| 紫微 Zi Wei | 帝王 | `a serene emperor in dark dragon robes with gold embroidery, purple star crown, dignified calm gaze` |
| 天机 Tian Ji | 谋士 | `a scholarly strategist in flowing robes holding a glowing astrolabe, clever gentle eyes, floating schematics` |
| 太阳 Tai Yang | 光辉者 | `a radiant figure in gold-white robes with sun rays behind the head, generous warm expression` |
| 武曲 Wu Qu | 将军 | `a disciplined general in dark iron armor with gold trim, holding a sword point-down, resolute expression` |
| 天同 Tian Tong | 和平者 | `a gentle figure in soft cream robes holding a peach of harmony, peaceful smile, floating clouds` |
| 廉贞 Lian Zhen | 判官 | `a charismatic judge in crimson and black robes holding a balance scale, intense magnetic gaze` |
| 天府 Tian Fu | 库藏 | `a stately treasurer in rich brocade robes holding a golden key, warm composed presence, coins and jars behind` |
| 太阴 Tai Yin | 月神 | `an elegant figure in silver-blue robes under a full moon, pearls and moonlight, introspective gaze` |
| 贪狼 Tan Lang | 多情才子 | `a charming adventurer in wine-red robes with a wine cup and a plum blossom, playful alluring smile` |
| 巨门 Ju Men | 辩士 | `an eloquent orator in dark violet robes, hand raised in debate, a subtle veil of shadow behind` |
| 天相 Tian Xiang | 宰相 | `a loyal minister in jade-green court robes holding an official seal, trustworthy calm face` |
| 天梁 Tian Liang | 长者 | `a wise elder in sage grey-gold robes with a staff, kind protective eyes, umbrella motif behind` |
| 七杀 Qi Sha | 将星 | `a fierce warrior in black and silver armor with seven star spears behind, burning determined eyes` |
| 破军 Po Jun | 破军先锋 | `a bold vanguard in dark teal armor with a broken chain motif, explosive dynamic pose, comet behind` |

## 五、十二宫位底纹（1024×1024，卡片底图，低对比度）

统一追加 + `subtle background texture, very low contrast, tileable, no focal subject`。
命宫=紫微星云；兄弟=双竹；夫妻=并蒂莲与月；子女=星火苗裔；财帛=金锭与聚宝盆；
疾厄=灵芝与太极；迁移=山海行舟；交友=群星环绕；官禄=宫殿台阶；田宅=庭院深深；
福德=云端仙岛；父母=古籍书卷。（每个 prompt 用对应意象 + 统一风格锚。）

例（命宫）：
```
Subtle card background texture, a faint purple nebula with one bright star at center,
very low contrast deep indigo, delicate gold dust, tileable, no focal subject
```

## 六、App Store 截图背景（1290×2796 ×6 张系列）

系列叙事顺序（对应截图帧）：
1. 命盘全景：`a grand gold 4x4 destiny chart grid floating in cosmic night, imperial grandeur`
2. Star Twin：`two constellation figures connected by a gold star bridge, S3 同款构图`
3. 罗盘特写：`extreme close-up of luopan compass rings with glowing zodiac-branch characters`
4. 每日运势：`dawn breaking over purple mountains with a single morning star, gold rays`
5. 合盘：`two facing jade pendants forming a circle, gold light between them, star dust`
6. 隐私承诺：`a glowing gold seal stamp protecting a small purple star, shield-like composition`

## 七、TikTok / 营销素材（1080×1920 封面模板 ×3）

**T1 「Your Life Palace Star」系列封面**
```
Vertical TikTok cover, bold dark indigo background with one large glowing gold
constellation forming a palace roof outline, star dust falling, dramatic lighting,
empty bold area in lower third for hook text overlay
```

**T2 「Star Twin: 你和 XX 同盘」系列封面**
```
Vertical TikTok cover, split-screen silhouette concept: modern person silhouette on
left, ancient emperor silhouette on right, both made of stars, gold divider,
deep indigo, mysterious and shareable
```

**T3 「Emperor's Astrology」冷知识系列**
```
Vertical TikTok cover, Forbidden City corner rooftop against giant purple-gold star map,
a beam of starlight connecting roof ridge to Polaris, cinematic, wondrous
```

## 八、装饰元素（透明底 PNG，UI/海报通用）

1. 祥云纹 gold cloud motif, flat ornamental pattern, transparent background
2. 回纹边框 Chinese fret pattern border frame, thin gold lines, transparent center
3. 印章（空白）vermilion seal stamp blank square, rough stone texture edges
4. 星尘散点 gold stardust particle scatter, soft glow, transparent background
5. 罗盘刻度环 luopan compass ring segment with tick marks, thin gold, transparent center
6. 毛笔飞白一笔 gold ink brush stroke, flying white texture, horizontal, transparent background

---

### 使用备注
- 所有 prompt 均已避开文字渲染（no text），文字排版在 App 内叠加，避免生成模型乱码。
- 生成后统一走一遍色板校准（对照 #0D0F24 / #D9B36A / #DB5440 / #5CB89E）。
- 星曜角色 14 张务必同一批次生成 + 同一 seed 策略，保证套装感。
- 名人盘素材（乔布斯/马斯克等）营销用需谨慎肖像权，建议用「星座人形剪影」替代真人脸。
