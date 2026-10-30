/**
 * PurpleStar iOS 原生引擎入口
 *
 * 把 web 版的排盘管线（formToBirthInfo + /api/generate 的真太阳时口径）
 * 封装成一个纯 JSON 进出的全局对象 `ZiweiNative`，供 iOS JavaScriptCore 调用。
 *
 * 引擎核心 lib/ziwei/ 来自开源项目 ziwei-doushu（Renhuai123/ziwei-doushu），
 * 口径：真太阳时 = 钟表时间 + 经度差 + 均时差（true-solar-time.ts），
 * 晚子时（23:00–23:59）按次日排盘（倪海厦体系/三合派标准）。
 */
import { generateChart } from '../lib/ziwei/algorithm';
import type { LunarMonthPolicy } from '../lib/ziwei/algorithm';
import type { BirthInfo, ZiweiChart } from '../lib/ziwei/types';
import {
  calculateTrueSolarTime,
  resolveZiweiDayOffset,
  shiftGregorianDate,
} from '../lib/ziwei/true-solar-time';
import {
  lunarMonthDayCount,
  lunarToSolar,
  leapMonthOfLunarYear,
  isValidLunarDate,
  LUNAR_YEAR_MIN,
  LUNAR_YEAR_MAX,
} from '../lib/ziwei/lunar-solar';
import { FAMOUS_PERSONS } from '../lib/ziwei/famous';
import type { ZiweiChart as ZWChart } from '../lib/ziwei/types';
import { detectPatterns, getMingGongSummary } from '../lib/ziwei/patterns';
import { STAR_IN_FUQI_GU } from '../lib/ziwei/heming-knowledge';

export interface NativeChartInput {
  /** 公历出生日期（钟表读数所在日） */
  year: number;
  month: number;
  day: number;
  /** 钟表小时 0-23 */
  clockHour: number;
  /** 钟表分钟 0-59 */
  clockMinute: number;
  gender: 'male' | 'female';
  /** 时辰未知：按子时(0)排，不做子时换日/真太阳时修正 */
  unknownTime?: boolean;
  /** 出生地经度（东正西负）；不传则不做经度校正 */
  longitude?: number | null;
  /** 钟表时间所在时区标准偏移（分钟，东正西负）；不传 = 北京时间 480 */
  utcOffsetMinutes?: number;
  /** 闰月流派：split(默认)/next-month/prev-month/origin-month */
  leapMonth?: LunarMonthPolicy;
  name?: string;
  province?: string;
  city?: string;
}

export interface NativeChartResult {
  ok: true;
  chart: ZiweiChart;
  meta: {
    /** 实际用于排盘的公历日（已过真太阳时 + 晚子时修正） */
    chartDate: { year: number; month: number; day: number };
    /** 排盘日相对输入日的偏移（0/±1） */
    dayOffset: number;
    /** 实际使用的时辰支 0-11 */
    hourBranch: number;
    /** 真太阳时校正摘要 */
    solar: {
      corrected: boolean;
      longitudeCorrectionMinutes: number;
      equationOfTimeMinutes: number;
      totalCorrectionMinutes: number;
      trueSolarClock: string;
    } | null;
  };
}

function fail(error: unknown): string {
  const message = error instanceof Error ? error.message : String(error);
  return JSON.stringify({ ok: false, error: message });
}

function generateChartFromInput(inputJson: string): string {
  try {
    const input = JSON.parse(inputJson) as NativeChartInput;
    const { year, month, day, clockHour, clockMinute, gender } = input;

    if (!Number.isInteger(year) || !Number.isInteger(month) || !Number.isInteger(day)) {
      throw new RangeError(`invalid date: ${year}-${month}-${day}`);
    }
    if (year < LUNAR_YEAR_MIN || year > LUNAR_YEAR_MAX) {
      throw new RangeError(`year out of range ${LUNAR_YEAR_MIN}-${LUNAR_YEAR_MAX}: ${year}`);
    }
    if (gender !== 'male' && gender !== 'female') {
      throw new RangeError(`gender must be 'male' or 'female': ${gender}`);
    }

    let chartDate = { year, month, day };
    let hourBranch = 0;
    let dayOffset = 0;
    let solarMeta: NativeChartResult['meta']['solar'] = null;

    if (!input.unknownTime) {
      if (!Number.isInteger(clockHour) || clockHour < 0 || clockHour > 23) {
        throw new RangeError(`clockHour must be 0-23: ${clockHour}`);
      }
      if (!Number.isInteger(clockMinute) || clockMinute < 0 || clockMinute > 59) {
        throw new RangeError(`clockMinute must be 0-59: ${clockMinute}`);
      }

      // 真太阳时（经度差 + 均时差）→ 时辰支 + 跨日偏移
      const solar = calculateTrueSolarTime({
        year, month, day,
        clockHour, clockMinute,
        longitude: input.longitude ?? undefined,
        utcOffsetMinutes: input.utcOffsetMinutes ?? 480,
      });
      if (!solar.dateValid) {
        throw new RangeError(`solar date does not exist: ${year}-${month}-${day}`);
      }
      hourBranch = solar.branch;
      // 晚子时（23:00–23:59）按次日排盘（'next-day' 规则）
      dayOffset = resolveZiweiDayOffset(solar, 'next-day');
      chartDate = shiftGregorianDate({ year, month, day }, dayOffset);

      const pad = (n: number) => String(n).padStart(2, '0');
      solarMeta = {
        corrected: solar.corrected,
        longitudeCorrectionMinutes: Math.round(solar.longitudeCorrectionMinutes * 10) / 10,
        equationOfTimeMinutes: Math.round(solar.equationOfTimeMinutes * 10) / 10,
        totalCorrectionMinutes: Math.round(solar.totalCorrectionMinutes * 10) / 10,
        trueSolarClock: `${pad(solar.hour)}:${pad(solar.minute)}`,
      };
    }

    const birthInfo: BirthInfo = {
      year: chartDate.year,
      month: chartDate.month,
      day: chartDate.day,
      hour: hourBranch,
      gender,
      name: input.name || undefined,
      province: input.province || undefined,
      city: input.city || undefined,
      longitude: input.longitude ?? undefined,
      origInput: {
        year, month, day,
        clockHour, clockMinute,
      },
    };

    const chart = generateChart(birthInfo, { leapMonth: input.leapMonth });

    const result: NativeChartResult = {
      ok: true,
      chart,
      meta: { chartDate, dayOffset, hourBranch, solar: solarMeta },
    };
    return JSON.stringify(result);
  } catch (e) {
    return fail(e);
  }
}

/** 命宫主星列表（共享给同盘匹配） */
function mingMajorStars(chart: ZWChart): string[] {
  const ming = chart.palaces.find((p) => p.branch === chart.mingGongBranch);
  return (ming?.stars ?? []).filter((s) => s.type === 'major').map((s) => s.name);
}

/** Star Twin：与名人盘多维匹配（命宫主星/命宫支/五行局/身宫/命主） */
function matchFamousTwinFromBirth(birthJson: string): string {
  try {
    const b = JSON.parse(birthJson) as { year: number; month: number; day: number; hour: number; gender: 'male' | 'female' };
    const chart = generateChart({ year: b.year, month: b.month, day: b.day, hour: b.hour, gender: b.gender });
    const userStars = mingMajorStars(chart);

    const matches = FAMOUS_PERSONS.map((fp) => {
      const fpChart = generateChart({
        year: fp.year, month: fp.month, day: fp.day, hour: fp.hour, gender: fp.gender,
      });
      const fpStars = mingMajorStars(fpChart);
      let score = 0;
      const matchedOn: string[] = [];
      const shared = userStars.filter((n) => fpStars.includes(n));
      if (shared.length > 0) {
        score += shared.length * 40;
        matchedOn.push(`Life Palace star: ${shared.join(' & ')}`);
      }
      if (fpChart.mingGongBranch === chart.mingGongBranch) {
        score += 20; matchedOn.push('Same Life Palace branch');
      }
      if (fpChart.wuxingJu === chart.wuxingJu) {
        score += 15; matchedOn.push('Same Five-Element bureau');
      }
      if (fpChart.shenGongBranch === chart.shenGongBranch) {
        score += 10; matchedOn.push('Same Body Palace');
      }
      if (fpChart.mingZhu === chart.mingZhu) {
        score += 10; matchedOn.push('Same Destiny Master');
      }
      return {
        id: fp.id,
        name: fp.name,
        nameEn: fp.nameEn,
        category: fp.category,
        descriptionEn: fp.descriptionEn,
        notableEn: fp.notableEn,
        score: Math.min(100, score),
        matchedOn,
        their: { mingGongMajorStars: fpStars, wuxingJuName: fpChart.wuxingJuName },
      };
    })
      .sort((a, c) => c.score - a.score)
      .slice(0, 5);

    return JSON.stringify({
      ok: true,
      matches,
      user: { mingGongMajorStars: userStars, wuxingJuName: chart.wuxingJuName, mingGongBranch: chart.mingGongBranch },
    });
  } catch (e) {
    return fail(e);
  }
}

/** 格局检测（patterns.ts 1119 行格局库）+ 命宫摘要 */
function patternsFromBirth(birthJson: string): string {
  try {
    const b = JSON.parse(birthJson) as { year: number; month: number; day: number; hour: number; gender: 'male' | 'female' };
    const chart = generateChart({ year: b.year, month: b.month, day: b.day, hour: b.hour, gender: b.gender });
    return JSON.stringify({
      ok: true,
      patterns: detectPatterns(chart),
      mingSummary: getMingGongSummary(chart),
    });
  } catch (e) {
    return fail(e);
  }
}

(globalThis as any).ZiweiNative = {
  generateChartFromInput,
  lunarMonthDayCount: (year: number, month: number, isLeapMonth: boolean) =>
    lunarMonthDayCount(year, month, isLeapMonth),
  lunarToSolar: (year: number, month: number, day: number, isLeapMonth: boolean) =>
    lunarToSolar(year, month, day, isLeapMonth),
  leapMonthOfLunarYear: (year: number) => leapMonthOfLunarYear(year),
  isValidLunarDate: (year: number, month: number, day: number, isLeapMonth: boolean) =>
    isValidLunarDate(year, month, day, isLeapMonth),
  matchFamousTwinFromBirth,
  patternsFromBirth,
  compareCharts,
  friendTease,
  almanac,
  hourFortune,
  version: '1.0.0',
};
// ─── 合盘 / 好友裂变 ─────────────────────────────────────

const HE_MING_BRANCH_PAIRS: Array<[number, number]> = [[0, 1], [2, 11], [3, 10], [4, 9], [5, 8], [6, 7]];
const SAN_HE_GROUPS: number[][] = [[8, 0, 4], [11, 3, 7], [2, 6, 10], [5, 9, 1]];
const SHA_STARS = ['擎羊', '陀罗', '火星', '铃星', '地空', '地劫'];
const GOOD_SPOUSE_STARS = ['天府', '天同', '天相', '天梁', '太阴', '红鸾', '天喜'];
const ROMANCE_STARS = ['红鸾', '天喜', '太阴', '贪狼', '天姚', '咸池', '廉贞'];

function branchRelation(x: number, y: number): 'same' | 'liuhe' | 'sanhe' | 'clash' | 'neutral' {
  if (x === y) return 'same';
  if (HE_MING_BRANCH_PAIRS.some(([a, b]) => (a === x && b === y) || (a === y && b === x))) return 'liuhe';
  if (SAN_HE_GROUPS.some((g) => g.includes(x) && g.includes(y))) return 'sanhe';
  if ((x + 6) % 12 === y) return 'clash';
  return 'neutral';
}

function palaceByBranch(chart: ZWChart, branch: number) {
  return chart.palaces.find((p) => p.branch === branch);
}

function palaceByName(chart: ZWChart, name: string) {
  return chart.palaces.find((p) => p.name === name);
}

type Elem = 'water' | 'wood' | 'fire' | 'earth' | 'metal';
const JU_ELEMENT: Record<number, Elem> = { 2: 'water', 3: 'wood', 4: 'metal', 5: 'earth', 6: 'fire' };
const SHENG: Record<Elem, Elem> = { water: 'wood', wood: 'fire', fire: 'earth', earth: 'metal', metal: 'water' };
const KE: Record<Elem, Elem> = { water: 'fire', fire: 'metal', metal: 'wood', wood: 'earth', earth: 'water' };

function elemRelation(a: Elem, b: Elem): 'sheng' | 'ke' | 'same' | 'neutral' {
  if (a === b) return 'same';
  if (SHENG[a] === b || SHENG[b] === a) return 'sheng';
  if (KE[a] === b || KE[b] === a) return 'ke';
  return 'neutral';
}

/** 星盘对比（合盘）：四维评分 + 英文解读行 + 夫妻宫中文摘要 */
function compareCharts(json: string): string {
  try {
    const { a, b } = JSON.parse(json) as { a: BirthInfo; b: BirthInfo };
    const chartA = generateChart({ year: a.year, month: a.month, day: a.day, hour: a.hour, gender: a.gender });
    const chartB = generateChart({ year: b.year, month: b.month, day: b.day, hour: b.hour, gender: b.gender });

    const mingA = palaceByBranch(chartA, chartA.mingGongBranch);
    const mingB = palaceByBranch(chartB, chartB.mingGongBranch);
    const majorsA = (mingA?.stars ?? []).filter((s) => s.type === 'major').map((s) => s.name);
    const majorsB = (mingB?.stars ?? []).filter((s) => s.type === 'major').map((s) => s.name);

    // identity：命宫主星共鸣
    const shared = majorsA.filter((n) => majorsB.includes(n));
    let identity = Math.min(100, 30 + shared.length * 35 +
      (chartA.mingGongBranch === chartB.mingGongBranch ? 20 : 0) +
      (chartA.mingZhu === chartB.mingZhu ? 10 : 0));

    // communication：命宫地支关系（六合/三合/冲）
    const rel = branchRelation(chartA.mingGongBranch, chartB.mingGongBranch);
    const commBonus = { same: 25, liuhe: 35, sanhe: 25, clash: -15, neutral: 0 }[rel];
    const communication = Math.max(5, Math.min(100, 45 + commBonus));

    // partnership：双方夫妻宫星曜
    const spouseA = palaceByName(chartA, '夫妻');
    const spouseB = palaceByName(chartB, '夫妻');
    const spouseStarsA = (spouseA?.stars ?? []).map((s) => s.name);
    const spouseStarsB = (spouseB?.stars ?? []).map((s) => s.name);
    const goodCount = [...spouseStarsA, ...spouseStarsB].filter((n) => GOOD_SPOUSE_STARS.includes(n)).length;
    const shaCount = [...spouseStarsA, ...spouseStarsB].filter((n) => SHA_STARS.includes(n)).length;
    const sharedRomance = ROMANCE_STARS.filter((n) => spouseStarsA.includes(n) && spouseStarsB.includes(n)).length;
    const partnership = Math.max(5, Math.min(100, 35 + goodCount * 11 + sharedRomance * 12 - shaCount * 8));

    // support：五行局生克
    const elA = JU_ELEMENT[chartA.wuxingJu] ?? 'earth';
    const elB = JU_ELEMENT[chartB.wuxingJu] ?? 'earth';
    const eRel = elemRelation(elA, elB);
    const support = Math.max(5, Math.min(100, 50 + { sheng: 35, same: 25, ke: 5, neutral: 15 }[eRel]));

    const score = Math.round(identity * 0.3 + communication * 0.2 + partnership * 0.3 + support * 0.2);

    const highlights: string[] = [];
    const warnings: string[] = [];
    if (shared.length > 0) highlights.push(`You share the Life Palace star ${shared.map(en).join(' & ')} — instant mutual recognition.`);
    if (rel === 'liuhe') highlights.push('Your Life Palaces form a Six-Harmony pair (六合) — effortless rapport.');
    if (rel === 'sanhe') highlights.push('Your Life Palaces sit in a Trinity frame (三合) — natural allies.');
    if (goodCount >= 2) highlights.push('Both Partnership Palaces hold benevolent stars — warmth comes easily.');
    if (sharedRomance > 0) highlights.push('Shared romance stars in both Partnership Palaces — strong attraction signal.');
    if (eRel === 'sheng') highlights.push('Your Five-Element bureaus feed each other (相生) — growing together.');
    if (rel === 'clash') warnings.push('Your Life Palaces sit opposite each other (相冲) — sparks and friction both run high.');
    if (shaCount >= 3) warnings.push('Several Sha stars across both Partnership Palaces — patience required in intimacy.');
    if (eRel === 'ke') warnings.push('Your Five-Element bureaus control each other (相克) — power dynamics need care.');

    const spouseNotes = [...spouseStarsA.map((star) => ({ person: 'a', star })),
      ...spouseStarsB.map((star) => ({ person: 'b', star }))]
      .filter((n) => STAR_IN_FUQI_GU[n.star] !== undefined)
      .map((n) => ({ person: n.person, star: n.star, summaryZh: STAR_IN_FUQI_GU[n.star].summary }));

    return JSON.stringify({
      ok: true,
      score,
      dimensions: { identity, communication, partnership, support },
      relBranch: rel,
      elemRel: eRel,
      highlights,
      warnings,
      spouseNotes,
      aInfo: { mingGongMajorStars: majorsA, wuxingJuName: chartA.wuxingJuName, mingGongBranch: chartA.mingGongBranch },
      bInfo: { mingGongMajorStars: majorsB, wuxingJuName: chartB.wuxingJuName, mingGongBranch: chartB.mingGongBranch },
    });
  } catch (e) {
    return fail(e);
  }
}

/** 好友邀约悬念卡：替朋友排盘，只给一句悬念 —— TA 必须装 App 看全盘 */
function friendTease(birthJson: string): string {
  try {
    const b = JSON.parse(birthJson) as { year: number; month: number; day: number; hour: number; gender: 'male' | 'female' };
    const chart = generateChart({ year: b.year, month: b.month, day: b.day, hour: b.hour, gender: b.gender });
    const ming = palaceByBranch(chart, chart.mingGongBranch);
    const majors = (ming?.stars ?? []).filter((s) => s.type === 'major').map((s) => s.name);
    const nature = getMingGongSummary(chart).nature;

    const romance = palaceByName(chart, '夫妻');
    const wealth = palaceByName(chart, '财帛');
    const career = palaceByName(chart, '官禄');
    const firstStar = (p?: { stars: { name: string; type: string }[] }, pool?: string[]) =>
      (p?.stars ?? []).find((s) => s.type === 'major' && (!pool || pool.includes(s.name)))?.name
      ?? (p?.stars ?? []).find((s) => pool?.includes(s.name))?.name;

    let headline = 'I cast your chart.';
    let detail = `Your Life Palace is ruled by ${majors[0] ? en(majors[0]) : 'an empty sky'}${nature ? ` — the ${nature}` : ''}. There is a story written in your stars.`;
    let palaceName = '命宫';
    let starName = majors[0] ?? '';

    const romantic = firstStar(romance, ROMANCE_STARS);
    const rich = firstStar(wealth, ['武曲', '天府', '太阴', '禄存']);
    const mighty = firstStar(career, ['紫微', '七杀', '破军', '太阳']);
    if (romantic) {
      starName = romantic; palaceName = '夫妻';
      headline = 'I found something in your Partnership Palace.';
      detail = `Your Partnership Palace holds ${en(romantic)}. I am not telling you what it means — not here.`;
    } else if (rich) {
      starName = rich; palaceName = '财帛';
      headline = 'Your Wealth Palace caught my eye.';
      detail = `There is ${en(rich)} sitting in your Wealth Palace. The full chart explains what it does with your money.`;
    } else if (mighty) {
      starName = mighty; palaceName = '官禄';
      headline = 'Your Career Palace is not subtle.';
      detail = `${en(mighty)} in the Career Palace — the kind of placement emperors and troublemakers share.`;
    }

    return JSON.stringify({
      ok: true, headline, detail, starName, palaceName,
      mingStars: majors, wuxingJuName: chart.wuxingJuName,
    });
  } catch (e) {
    return fail(e);
  }
}

/** 英文解读行里的星曜名 → 英译（西人可读），未知保留中文 */
const STAR_EN: Record<string, string> = {
  '紫微': 'Zi Wei', '天机': 'Tian Ji', '太阳': 'Tai Yang', '武曲': 'Wu Qu',
  '天同': 'Tian Tong', '廉贞': 'Lian Zhen', '天府': 'Tian Fu', '太阴': 'Tai Yin',
  '贪狼': 'Tan Lang', '巨门': 'Ju Men', '天相': 'Tian Xiang', '天梁': 'Tian Liang',
  '七杀': 'Qi Sha', '破军': 'Po Jun', '左辅': 'Zuo Fu', '右弼': 'You Bi',
  '文昌': 'Wen Chang', '文曲': 'Wen Qu', '天魁': 'Tian Kui', '天钺': 'Tian Yue',
  '禄存': 'Lu Cun', '天马': 'Tian Ma', '擎羊': 'Qing Yang', '陀罗': 'Tuo Luo',
  '火星': 'Huo Xing', '铃星': 'Ling Xing', '地空': 'Di Kong', '地劫': 'Di Jie',
  '红鸾': 'Hong Luan', '天喜': 'Tian Xi', '天姚': 'Tian Yao', '咸池': 'Xian Chi',
};
const en = (n: string): string => STAR_EN[n] ?? n;
import { Lunar } from 'lunar-javascript';
/** 今日黄历：农历 + 干支 + 宜忌（lunar-javascript 原生数据） */
/** 十二值神 → 黄黑道吉凶 */
const TIAN_SHEN_LUCK: Record<string, '吉' | '凶'> = {
  '青龙': '吉', '明堂': '吉', '金匮': '吉', '宝光': '吉', '天德': '吉', '玉堂': '吉', '司命': '吉',
  '天刑': '凶', '朱雀': '凶', '白虎': '凶', '天牢': '凶', '玄武': '凶', '勾陈': '凶',
};

/** 吉时：12 时辰值神 + 黄黑道 + 时辰宜忌 */
function hourFortune(dateJson: string): string {
  try {
    const d = JSON.parse(dateJson) as { year: number; month: number; day: number };
    const branches = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
    const ranges = ['23:00–01:00', '01:00–03:00', '03:00–05:00', '05:00–07:00',
                    '07:00–09:00', '09:00–11:00', '11:00–13:00', '13:00–15:00',
                    '15:00–17:00', '17:00–19:00', '19:00–21:00', '21:00–23:00'];
    const repHours = [0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22];
    const pick = (v: unknown): string[] => (Array.isArray(v) ? v.slice(0, 3).map(String) : []);
    const hours = branches.map((b, i) => {
      const lunar = Lunar.fromDate(new Date(d.year, d.month - 1, d.day, repHours[i]));
      const shen = String((lunar as any).getTimeTianShen?.() ?? '');
      return {
        branch: b,
        range: ranges[i],
        tianShen: shen,
        luck: TIAN_SHEN_LUCK[shen] ?? '平',
        yi: pick((lunar as any).getTimeYi?.()),
        ji: pick((lunar as any).getTimeJi?.()),
      };
    });
    return JSON.stringify({ ok: true, hours });
  } catch (e) {
    return fail(e);
  }
}

function almanac(dateJson: string): string {
  try {
    const d = JSON.parse(dateJson) as { year: number; month: number; day: number };
    const lunar = Lunar.fromDate(new Date(d.year, d.month - 1, d.day));
    const pick = (v: unknown): string[] => (Array.isArray(v) ? v.slice(0, 6).map(String) : []);
    return JSON.stringify({
      ok: true,
      lunarDayText: `${(lunar as any).getMonthInChinese?.() ?? ''}月${(lunar as any).getDayInChinese?.() ?? ''}`,
      yearGanZhi: (lunar as any).getYearInGanZhi?.() ?? '',
      monthGanZhi: (lunar as any).getMonthInGanZhi?.() ?? '',
      dayGanZhi: (lunar as any).getDayInGanZhi?.() ?? '',
      zodiac: (lunar as any).getYearShengXiao?.() ?? '',
      yi: pick((lunar as any).getDayYi?.()),
      ji: pick((lunar as any).getDayJi?.()),
    });
  } catch (e) {
    return fail(e);
  }
}

