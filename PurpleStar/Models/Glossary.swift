import Foundation

/// 中英术语对照 —— 海外版 UI 的本地化基座。
/// 术语翻译采用英文紫微斗数圈的通行译法（Purple Star Astrology 标准词汇）。
enum Glossary {

    // MARK: 天干
    static let stems: [String] = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
    static let stemEN: [String: String] = [
        "甲": "Jia", "乙": "Yi", "丙": "Bing", "丁": "Ding", "戊": "Wu",
        "己": "Ji", "庚": "Geng", "辛": "Xin", "壬": "Ren", "癸": "Gui",
    ]

    // MARK: 地支
    static let branches: [String] = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
    static let branchEN: [String: String] = [
        "子": "Zi (Rat)", "丑": "Chou (Ox)", "寅": "Yin (Tiger)", "卯": "Mao (Rabbit)",
        "辰": "Chen (Dragon)", "巳": "Si (Snake)", "午": "Wu (Horse)", "未": "Wei (Goat)",
        "申": "Shen (Monkey)", "酉": "You (Rooster)", "戌": "Xu (Dog)", "亥": "Hai (Pig)",
    ]

    // MARK: 十二宫
    static let palaceEN: [String: String] = [
        "命宫": "Life Palace", "兄弟": "Siblings Palace", "夫妻": "Spouse Palace",
        "子女": "Children Palace", "财帛": "Wealth Palace", "疾厄": "Health Palace",
        "迁移": "Travel Palace", "仆役": "Friends Palace", "交友": "Friends Palace",
        "官禄": "Career Palace", "事业": "Career Palace", "田宅": "Property Palace",
        "福德": "Well-Being Palace", "父母": "Parents Palace",
    ]

    // MARK: 十四主星（通行英译 + 意象短名）
    static let starEN: [String: String] = [
        "紫微": "Zi Wei · Emperor", "天机": "Tian Ji · Heavenly Secret",
        "太阳": "Tai Yang · Sun", "武曲": "Wu Qu · Military Star",
        "天同": "Tian Tong · Heavenly Unity", "廉贞": "Lian Zhen · Integrity",
        "天府": "Tian Fu · Treasury", "太阴": "Tai Yin · Moon",
        "贪狼": "Tan Lang · Greedy Wolf", "巨门": "Ju Men · Giant Gate",
        "天相": "Tian Xiang · Minister", "天梁": "Tian Liang · Heavenly Ridge",
        "七杀": "Qi Sha · Seven Killings", "破军": "Po Jun · Army Breaker",
        // 辅星 / 煞星
        "左辅": "Zuo Fu · Left Assistant", "右弼": "You Bi · Right Assistant",
        "文昌": "Wen Chang · Literary Star", "文曲": "Wen Qu · Art Star",
        "天魁": "Tian Kui · Noble Star", "天钺": "Tian Yue · Noble Star",
        "禄存": "Lu Cun · Prosperity", "天马": "Tian Ma · Travel Star",
        "擎羊": "Qing Yang · Blade", "陀罗": "Tuo Luo · Obstruction",
        "火星": "Huo Xing · Fire", "铃星": "Ling Xing · Bell",
        "地空": "Di Kong · Earth Void", "地劫": "Di Jie · Earth Calamity",
        "天刑": "Tian Xing · Punishment", "天姚": "Tian Yao · Romance",
        "红鸾": "Hong Luan · Red Matchmaker", "天喜": "Tian Xi · Heavenly Joy",
        "化禄": "Hua Lu · Prosperity", "化权": "Hua Quan · Power",
        "化科": "Hua Ke · Fame", "化忌": "Hua Ji · Obstacle",
        "天德": "Tian De · Heavenly Virtue", "月德": "Yue De · Lunar Virtue",
        "龙池": "Long Chi · Dragon Pool", "凤阁": "Feng Ge · Phoenix Pavilion",
        "孤辰": "Gu Chen · Solitude", "寡宿": "Gua Su · Loneliness",
        "旬空": "Xun Kong · Cycle Void", "副旬": "Fu Xun · Deputy Void",
        "天巫": "Tian Wu · Shaman", "天月": "Tian Yue · Lunar Star",
        "蜚廉": "Fei Lian · Slander", "破碎": "Po Sui · Broken",
        "天才": "Tian Cai · Talent", "天寿": "Tian Shou · Longevity",
        "天空": "Tian Kong · Sky Void", "截空": "Jie Kong · Intercept",
        "华盖": "Hua Gai · Canopy", "咸池": "Xian Chi · Charm",
        "将星": "Jiang Xing · General", "攀鞍": "Pan An · Saddle",
    ]

    // MARK: 亮度
    static let brightnessEN: [String: String] = [
        "庙": "Dignified", "旺": "Bright", "得": "Strong", "利": "Favorable",
        "平": "Neutral", "不": "Weak", "闲": "Idle", "陷": "Adverse", "地": "Grounded",
    ]

    // MARK: 四化
    static let sihuaEN: [String: String] = [
        "禄": "Prosperity", "权": "Power", "科": "Fame", "忌": "Obstacle",
    ]

    // MARK: 五行局
    static let juEN: [String: String] = [
        "水二局": "Water 2", "木三局": "Wood 3", "金四局": "Metal 4",
        "土五局": "Earth 5", "火六局": "Fire 6",
    ]

    // MARK: 时辰
    static let hourEN: [String] = [
        "Zi 23:00–01:00", "Chou 01:00–03:00", "Yin 03:00–05:00", "Mao 05:00–07:00",
        "Chen 07:00–09:00", "Si 09:00–11:00", "Wu 11:00–13:00", "Wei 13:00–15:00",
        "Shen 15:00–17:00", "You 17:00–19:00", "Xu 19:00–21:00", "Hai 21:00–23:00",
    ]

    static func palace(_ name: String) -> String {
        guard let en = palaceEN[name] else { return name }
        return "\(name) · \(en)"
    }

    static func star(_ name: String) -> String {
        guard let en = starEN[name] else { return name }
        return en
    }

    static func brightness(_ raw: String?) -> String {
        guard let raw, let en = brightnessEN[raw] else { return raw ?? "" }
        return "\(raw) \(en)"
    }

    static func sihua(_ s: String) -> String {
        guard let en = sihuaEN[s] else { return s }
        return "\(s) \(en)"
    }

    static func stem(_ i: Int) -> String {
        guard stems.indices.contains(i) else { return "?" }
        return stems[i]
    }

    static func branch(_ i: Int) -> String {
        guard branches.indices.contains(i) else { return "?" }
        return branches[i]
    }
}
