import Foundation

// MARK: - 引擎输入

/// 对应 Engine/src/entry.ts 的 NativeChartInput
struct BirthInput: Codable, Hashable {
    var year: Int
    var month: Int
    var day: Int
    var clockHour: Int
    var clockMinute: Int
    var gender: String            // "male" / "female"
    var unknownTime: Bool?
    var longitude: Double?
    var utcOffsetMinutes: Int?
    var leapMonth: String?        // "split" / "next-month" / "prev-month" / "origin-month"
    var name: String?
    var province: String?
    var city: String?
    var birthplaceTimeZoneID: String? = nil
}

// MARK: - 引擎输出

struct ChartResult: Codable {
    let chart: ZiweiChart
    let meta: ChartMeta
}

struct ChartMeta: Codable {
    let chartDate: SimpleDate
    let dayOffset: Int
    let hourBranch: Int
    let solar: SolarMeta?
}

struct SimpleDate: Codable {
    let year: Int
    let month: Int
    let day: Int
}

struct SolarMeta: Codable {
    let corrected: Bool
    let longitudeCorrectionMinutes: Double
    let equationOfTimeMinutes: Double
    let totalCorrectionMinutes: Double
    let trueSolarClock: String
}

struct ZiweiChart: Codable {
    let birthInfo: BirthInfo?
    let lunarInfo: LunarInfo?
    let mingGongBranch: Int
    let shenGongBranch: Int
    let wuxingJu: Int
    let wuxingJuName: String
    let ziweiPos: Int
    let palaces: [Palace]
    let daXians: [DaXian]
    let currentAge: Int
    let currentDaXianIndex: Int
    let mingZhu: String?
    let shenZhu: String?
    let yinYangGender: String?

    func palace(atBranch branch: Int) -> Palace? {
        palaces.first { $0.branch == branch }
    }
}

struct BirthInfo: Codable {
    let year: Int
    let month: Int
    let day: Int
    let hour: Int
    let gender: String
    let name: String?
    let province: String?
    let city: String?
    let longitude: Double?
    let origInput: OrigInput?

    struct OrigInput: Codable {
        let year: Int
        let month: Int
        let day: Int
        let clockHour: Int
        let clockMinute: Int
    }
}

struct LunarInfo: Codable {
    let lunarYear: Int
    let lunarMonth: Int          // 正数=正常月，负数=闰月
    let lunarDay: Int
    let yearStem: Int            // 0-9
    let yearBranch: Int          // 0-11
    let isLeapMonth: Bool
    let fourPillars: [String]?
    let fourPillarsLunar: [String]?
}

struct Palace: Codable {
    let branch: Int              // 0-11
    let stem: Int                // 0-9
    let name: String
    let stars: [Star]
    let daXianAge: [Int]?
    let isCurrentDaXian: Bool?
    let isMingGong: Bool?
    let isShenGong: Bool?
    let selfSihua: [SelfSihuaMark]?
    let oppositeBranch: Int?
    let isEmpty: Bool?
    let borrowedFromBranch: Int?
    let borrowedFromName: String?
    let borrowedStars: [String]?

    var majorStars: [Star] { stars.filter { $0.type == "major" } }
    var minorStars: [Star] { stars.filter { $0.type == "minor" || $0.type == "lucky" } }
    var shaStars: [Star] { stars.filter { $0.type == "sha" } }
}

struct Star: Codable {
    let name: String
    let type: String             // "major" / "minor" / "lucky" / "sha"
    let siHua: String?           // "禄"/"权"/"科"/"忌"，可能为空串
    let brightness: String?      // "bright"/"normal"/"dim"
    let brightnessRaw: String?   // "庙"/"旺"/"得"/"利"/"平"/"不"/"闲"/"陷"/"地"

    var siHuaMark: String? {
        guard let s = siHua, !s.isEmpty else { return nil }
        return s
    }
}

struct SelfSihuaMark: Codable {
    let siHua: String
    let starName: String
}

struct DaXian: Codable {
    let startAge: Int
    let endAge: Int
    let palaceBranch: Int
    let palaceName: String
    let stemIndex: Int?
    let stemName: String?
    let siHua: DaXianSiHua?
}

struct DaXianSiHua: Codable {
    let stemIndex: Int
    let stemName: String
    let lu: String
    let quan: String
    let ke: String
    let ji: String
}

// MARK: - Star Twin（名人同盘）

struct TwinMatch: Codable {
    let id: String
    let name: String
    let nameEn: String
    let category: String
    let descriptionEn: String
    let notableEn: String
    let score: Int
    let matchedOn: [String]
    let their: TwinChartInfo
}

struct TwinChartInfo: Codable {
    let mingGongMajorStars: [String]
    let wuxingJuName: String
    let mingGongBranch: Int?
}

struct TwinResult: Codable {
    let ok: Bool
    let error: String?
    let matches: [TwinMatch]?
    let user: TwinChartInfo?
}

// MARK: - 格局检测（patterns.ts）

struct ChartPattern: Codable {
    let name: String
    let level: String      // "excellent" / "good" / "neutral" / "caution"
    let description: String
    let palaces: [String]
    let source: String?
}

struct MingGongSummary: Codable {
    let stars: [String]
    let keywords: [String]
    let nature: String
}

struct PatternsResult: Codable {
    let ok: Bool
    let error: String?
    let patterns: [ChartPattern]?
    let mingSummary: MingGongSummary?
}

// MARK: - 合盘对比（compareCharts）

struct CompareDimensions: Codable {
    let identity: Int
    let communication: Int
    let partnership: Int
    let support: Int
}

struct SpouseNote: Codable {
    let person: String      // "a" / "b"
    let star: String
    let summaryZh: String
}

struct CompareResult: Codable {
    let ok: Bool
    let error: String?
    let score: Int?
    let dimensions: CompareDimensions?
    let relBranch: String?
    let elemRel: String?
    let highlights: [String]?
    let warnings: [String]?
    let spouseNotes: [SpouseNote]?
    let aInfo: TwinChartInfo?
    let bInfo: TwinChartInfo?
}

// MARK: - 好友悬念卡（friendTease）

struct HourFortune: Codable {
    let ok: Bool
    let error: String?
    let hours: [HourInfo]?
}

struct HourInfo: Codable, Identifiable {
    var id: String { branch }
    let branch: String
    let range: String
    let tianShen: String
    let luck: String     // 吉 / 平 / 凶
    let yi: [String]?
    let ji: [String]?
}

struct AlmanacInfo: Codable {
    let ok: Bool
    let error: String?
    let lunarDayText: String?
    let yearGanZhi: String?
    let monthGanZhi: String?
    let dayGanZhi: String?
    let zodiac: String?
    let yi: [String]?
    let ji: [String]?
}

struct FriendTeaseResult: Codable {
    let ok: Bool
    let error: String?
    let headline: String?
    let detail: String?
    let starName: String?
    let palaceName: String?
    let mingStars: [String]?
    let wuxingJuName: String?
}
