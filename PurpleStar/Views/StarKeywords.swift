import Foundation

/// 星曜英文意象关键词 —— 面向西方用户的解读速查。
/// 取自紫微斗数通行释义（十四主星 + 常见辅星/煞星/杂曜），
/// 以 "·" 分隔的 2–4 个名词短语呈现，克制、杂志化，不做占卜式断语。
enum StarKeywords {

    /// 返回星曜的英文意象关键词；未知星曜返回 nil。
    static func keywords(for name: String) -> String? {
        if let k = major[name] { return k }
        return minor[name]
    }

    // MARK: - 十四主星

    private static let major: [String: String] = [
        "紫微": "Emperor · Leadership · Authority · Dignity",
        "天机": "Intellect · Strategy · Wit · Adaptability",
        "太阳": "Radiance · Vitality · Generosity · Influence",
        "武曲": "Discipline · Finance · Resolve · Endurance",
        "天同": "Harmony · Ease · Contentment · Gentleness",
        "廉贞": "Passion · Justice · Charisma · Complexity",
        "天府": "Stewardship · Wealth · Stability · Reserve",
        "太阴": "Intuition · Grace · Reflection · Nurturing",
        "贪狼": "Desire · Charisma · Versatility · Ambition",
        "巨门": "Eloquence · Suspicion · Depth · Discernment",
        "天相": "Service · Diplomacy · Integrity · Refinement",
        "天梁": "Protection · Wisdom · Compassion · Counsel",
        "七杀": "Drive · Courage · Decisiveness · Independence",
        "破军": "Transformation · Breakthrough · Boldness · Renewal",
    ]

    // MARK: - 辅星 / 吉星

    private static let minor: [String: String] = [
        // 辅佐
        "左辅": "Support · Alliance · Cooperation",
        "右弼": "Support · Refinement · Tact",
        "文昌": "Learning · Elegance · Precision",
        "文曲": "Art · Expression · Sensibility",
        "天魁": "Nobility · Aid · Mentorship",
        "天钺": "Nobility · Opportunity · Patronage",
        "禄存": "Prosperity · Security · Reserve",
        "天马": "Movement · Travel · Momentum",
        // 煞星
        "擎羊": "Conflict · Sharpness · Decisive Force",
        "陀罗": "Persistence · Delay · Entanglement",
        "火星": "Impulse · Intensity · Sudden Heat",
        "铃星": "Suddenness · Edge · Latent Tension",
        "地空": "Idealism · Detachment · Immateriality",
        "地劫": "Risk · Upheaval · Volatility",
        // 杂曜
        "天刑": "Discipline · Law · Restraint",
        "天姚": "Romance · Charm · Allure",
        "红鸾": "Romance · Union · Commitment",
        "天喜": "Joy · Celebration · Warmth",
        "旬空": "Void · Release · Letting Go",
        "副旬": "Void · Release · Letting Go",
        "天德": "Virtue · Grace · Benevolence",
        "月德": "Virtue · Grace · Kindness",
        "天才": "Talent · Aptitude · Brilliance",
        "天寿": "Longevity · Steadiness · Vitality",
        "孤辰": "Solitude · Self-Reliance · Reserve",
        "寡宿": "Solitude · Independence · Stillness",
        "华盖": "Spirituality · Contemplation · Solitude",
        "咸池": "Magnetism · Romance · Sensuality",
        "将星": "Leadership · Command · Authority",
        "破碎": "Fracture · Vulnerability · Repair",
        "蜚廉": "Gossip · Friction · Misjudgment",
        "天巫": "Mysticism · Insight · Unseen Forces",
        "天月": "Sensitivity · Empathy · Mood",
        "天空": "Imagination · Reverie · Abstraction",
        "截空": "Interruption · Pause · Reassessment",
        "龙池": "Refinement · Elegance · Culture",
        "凤阁": "Refinement · Grace · Aesthetics",
        "攀鞍": "Advancement · Momentum · Opportunity",
        // 其他常见杂曜
        "天官": "Recognition · Rank · Distinction",
        "天福": "Blessing · Comfort · Good Fortune",
        "天哭": "Sorrow · Empathy · Melancholy",
        "天虚": "Vacancy · Doubt · Introspection",
        "阴煞": "Hidden Influence · Caution · Subtlety",
        "劫煞": "Disruption · Warning · Vigilance",
        "灾煞": "Adversity · Testing · Resilience",
        "天煞": "Friction · Independence · Resolve",
        "指背": "Criticism · Reputation · Patience",
        "白虎": "Force · Courage · Confrontation",
        "吊客": "Loss · Reflection · Letting Go",
        "病符": "Fatigue · Recovery · Self-Care",
    ]
}
