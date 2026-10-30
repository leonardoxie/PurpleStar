// 引擎冒烟测试：node smoke-test.js
// 加载 bundle，排一个已知盘，校验 JSON 结构完整性。
require('../PurpleStar/Resources/ziwei-engine.js');

const assert = require('assert');
const native = globalThis.ZiweiNative;
assert(native, 'ZiweiNative global missing');

// 1) 正常排盘：1990-05-09 23:55（晚子时 → 应按 5/10 排盘），男，北京经度 116.4
const r1 = JSON.parse(native.generateChartFromInput(JSON.stringify({
  year: 1990, month: 5, day: 9,
  clockHour: 23, clockMinute: 55,
  gender: 'male',
  longitude: 116.4,
})));
assert.strictEqual(r1.ok, true, 'r1.ok: ' + JSON.stringify(r1).slice(0, 200));
assert.strictEqual(r1.meta.dayOffset, 1, 'late zishi should shift to next day');
assert.strictEqual(r1.meta.chartDate.day, 10);
assert.strictEqual(r1.chart.palaces.length, 12);
assert(r1.chart.wuxingJuName, 'wuxingJuName missing');
const named = r1.chart.palaces.filter(p => p.name);
assert.strictEqual(named.length, 12, 'palace names missing');
const starCount = r1.chart.palaces.reduce((n, p) => n + p.stars.length, 0);
assert(starCount > 50, 'too few stars: ' + starCount);
assert(r1.chart.daXians.length > 0, 'daxians missing');
assert(r1.meta.solar && r1.meta.solar.corrected === true, 'solar meta missing');

// 2) 时辰未知
const r2 = JSON.parse(native.generateChartFromInput(JSON.stringify({
  year: 2000, month: 1, day: 1,
  clockHour: 12, clockMinute: 0,
  gender: 'female',
  unknownTime: true,
})));
assert.strictEqual(r2.ok, true);
assert.strictEqual(r2.meta.hourBranch, 0);

// 3) 非法日期应报错
const r3 = JSON.parse(native.generateChartFromInput(JSON.stringify({
  year: 2023, month: 2, day: 30,
  clockHour: 10, clockMinute: 0,
  gender: 'male',
})));
assert.strictEqual(r3.ok, false, 'invalid date should fail');

// 4) 辅助 API
assert.strictEqual(native.lunarMonthDayCount(2024, 1, false) >= 29, true);
assert(native.lunarToSolar(2024, 1, 1, false), 'lunarToSolar null');

// 5) Star Twin 名人同盘
const r5 = JSON.parse(native.matchFamousTwinFromBirth(JSON.stringify({
  year: 1990, month: 5, day: 10, hour: 0, gender: 'male',
})));
assert.strictEqual(r5.ok, true, 'twin: ' + JSON.stringify(r5).slice(0, 200));
assert(Array.isArray(r5.matches) && r5.matches.length > 0, 'no twin matches');
assert(r5.matches[0].nameEn && r5.matches[0].descriptionEn, 'twin fields missing');
assert(typeof r5.matches[0].score === 'number');
assert(r5.user && Array.isArray(r5.user.mingGongMajorStars));
console.log('  twin top3:', r5.matches.slice(0, 3).map(m => `${m.nameEn}(${m.score})`).join(', '));

// 6) 格局检测
const r6 = JSON.parse(native.patternsFromBirth(JSON.stringify({
  year: 1990, month: 5, day: 10, hour: 0, gender: 'male',
})));
assert.strictEqual(r6.ok, true);
assert(Array.isArray(r6.patterns), 'patterns missing');
assert(r6.mingSummary && typeof r6.mingSummary.nature === 'string', 'mingSummary missing');
console.log('  patterns:', r6.patterns.length, 'hit(s), ming =', r6.mingSummary.nature, r6.mingSummary.keywords.join('/'));

// 7) 合盘对比
const r7 = JSON.parse(native.compareCharts(JSON.stringify({
  a: { year: 1990, month: 5, day: 10, hour: 0, gender: 'male' },
  b: { year: 1992, month: 3, day: 15, hour: 6, gender: 'female' },
})));
assert.strictEqual(r7.ok, true, 'compare: ' + JSON.stringify(r7).slice(0, 200));
assert(typeof r7.score === 'number' && r7.score >= 0 && r7.score <= 100, 'score range');
assert(r7.dimensions && typeof r7.dimensions.partnership === 'number', 'dimensions missing');
assert(Array.isArray(r7.highlights) && Array.isArray(r7.warnings), 'verdict lines missing');
assert(r7.aInfo && r7.bInfo && typeof r7.relBranch === 'string', 'compare info missing');
console.log('  compare:', r7.score, '| branch rel:', r7.relBranch, '| elem rel:', r7.elemRel,
  '| dims:', JSON.stringify(r7.dimensions));

// 8) 好友悬念卡（裂变钩子）
const r8 = JSON.parse(native.friendTease(JSON.stringify({
  year: 1995, month: 7, day: 20, hour: 4, gender: 'female',
})));
assert.strictEqual(r8.ok, true, 'tease: ' + JSON.stringify(r8).slice(0, 200));
assert(r8.headline && r8.detail && Array.isArray(r8.mingStars), 'tease fields missing');
assert(r8.palaceName, 'tease palace missing');
console.log('  tease:', r8.headline, '|', r8.detail.slice(0, 60) + '…');

// 9) 今日黄历
const r9 = JSON.parse(native.almanac(JSON.stringify({ year: 2026, month: 10, day: 29 })));
assert.strictEqual(r9.ok, true, 'almanac: ' + JSON.stringify(r9).slice(0, 200));
assert(r9.dayGanZhi && r9.dayGanZhi.length >= 2, 'dayGanZhi missing');
assert(Array.isArray(r9.yi) && Array.isArray(r9.ji), 'yi/ji missing');
assert(r9.lunarDayText, 'lunar day missing');
console.log('  almanac:', r9.dayGanZhi, r9.zodiac, '| 宜:', r9.yi.slice(0, 3).join(','), '| 忌:', r9.ji.slice(0, 3).join(','));

console.log('SMOKE OK');
console.log('  r1:', r1.meta.chartDate, 'branch', r1.meta.hourBranch,
  'ju', r1.chart.wuxingJuName, 'mingGong branch', r1.chart.mingGongBranch,
  'stars', starCount, 'daxians', r1.chart.daXians.length);
console.log('  solar meta:', JSON.stringify(r1.meta.solar));
console.log('  r1 sample palace:', JSON.stringify(r1.chart.palaces.find(p => p.isMingGong)).slice(0, 300));
