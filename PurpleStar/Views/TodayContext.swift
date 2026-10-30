import Foundation
import WidgetKit

// MARK: - 每日一签（轻量确定性签文，与问事区分：不需要提问，打开即有）

enum DailySign {

    struct Sign {
        let rank: String    // 上上签/上吉签/中吉签/中平签/下下签
        let line: String    // 签诗
        let hint: String    // 一句提示
    }

    static let pool: [Sign] = [
        Sign(rank: "上上签", line: "Fortune finds you already walking. Keep moving.", hint: "Start before you feel ready."),
        Sign(rank: "上吉签", line: "A small yes opens the big door.", hint: "Take the modest invitation."),
        Sign(rank: "中吉签", line: "You water one thing. It grows. Everything else waits.", hint: "Return to one controllable act."),
        Sign(rank: "中平签", line: "Stillness is not idleness. You're gathering force.", hint: "Slow days build the loud ones."),
        Sign(rank: "上上签", line: "You knew the answer before asking. Trust it.", hint: "Your first instinct was right."),
        Sign(rank: "上吉签", line: "Two steady stones beat one grand tower.", hint: "Consistency outruns intensity. Show up again."),
        Sign(rank: "中吉签", line: "Say their name kindly. It lands deep.", hint: "Message the one you remembered twice."),
        Sign(rank: "中平签", line: "The seed doesn't argue with the soil. It stays.", hint: "Stay through the ugly middle."),
        Sign(rank: "下下签", line: "Not every fight is yours. This one isn't.", hint: "Walk away from that war."),
        Sign(rank: "上吉签", line: "Water finds the low ground. Fix the neglected corner.", hint: "Aim where no one's looking."),
        Sign(rank: "中平签", line: "The second arrow is yours. Stop firing it.", hint: "Let the mistake just be it."),
        Sign(rank: "上上签", line: "The plan is done. Only walking remains.", hint: "Stop redrawing the map."),
        Sign(rank: "上吉签", line: "Done with love is never small.", hint: "Treat today's task as an offering."),
        Sign(rank: "中吉签", line: "The wind changed. Your forecast didn't.", hint: "Update one assumption today."),
    ]

    /// 确定性：同日同签
    static func today(_ date: Date = Date()) -> Sign {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let seed = (comps.year ?? 2000) * 10000 + (comps.month ?? 1) * 100 + (comps.day ?? 1)
        return pool[seed % pool.count]
    }
}

// MARK: - 修炼打卡 Streak（App Group 就绪，Widget 后续共享同一份数据）

final class StreakStore: ObservableObject {
    static let shared = StreakStore()

    /// 未来 Widget Extension 通过同一 suite 读取
    static let appGroupSuite = "group.cn.shineyin.PurpleStar"

    @Published private(set) var checkedDays: Set<String> = []

    /// 双账同步（与 Widget CheckInIntent 同逻辑）：.standard 与 App Group 双写，
    /// 新旧两键都读写合并 —— App Group 未通也能两边看到同一天的打卡状态
    private static let legacyKey = "purplestar_streak_days"
    private let key = "purplestar_streak_days_v1"

    private static var allDefaults: [UserDefaults] {
        var list: [UserDefaults] = [.standard]
        if let suite = UserDefaults(suiteName: appGroupSuite) { list.append(suite) }
        return list
    }

    private init() {
        var merged: Set<String> = []
        for defaults in Self.allDefaults {
            for k in [key, Self.legacyKey] {
                if let saved = defaults.array(forKey: k) as? [String] {
                    merged.formUnion(saved.map(Self.normalize))
                }
            }
        }
        checkedDays = merged
    }

    var isCheckedToday: Bool { checkedDays.contains(Self.dayID(Date())) }

    /// 连续打卡天数（从今天或昨天往前数）
    var currentStreak: Int {
        let cal = Calendar.current
        var count = 0
        var day = Date()
        if !checkedDays.contains(Self.dayID(day)) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        while checkedDays.contains(Self.dayID(day)) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }

    func toggleToday() {
        let id = Self.dayID(Date())
        if checkedDays.contains(id) {
            checkedDays.remove(id)
        } else {
            checkedDays.insert(id)
        }
        let arr = Array(checkedDays)
        for defaults in Self.allDefaults {
            defaults.set(arr, forKey: key)
            defaults.set(arr, forKey: Self.legacyKey)
        }
        TodaySnapshotStore.write()
    }

    /// 日期 ID 归一化为 "yyyy-MM-dd"（兼容旧版 "yyyy-M-d" 格式）
    private static func normalize(_ raw: String) -> String {
        let parts = raw.split(separator: "-")
        guard parts.count == 3 else { return raw }
        return String(format: "%04d-%02d-%02d",
                      Int(parts[0]) ?? 0, Int(parts[1]) ?? 0, Int(parts[2]) ?? 0)
    }

    private static func dayID(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

// MARK: - 今日上下文（时辰/幸运色 —— 零引擎的日常信息层）

// MARK: - Widget 快照写入（主 App 写 / Widget 读，App Group 共享）

struct WidgetTodaySnapshot: Codable {
    let theme: String
    let guidance: String
    let luckyLine: String
    let luckyColor: String
    let signRank: String
    let signLine: String
    let streak: Int
    let checkedToday: Bool
    let yi: String
    let ji: String
    let moonSymbol: String
    let moonName: String
    let hourBranch: String
    let dateKey: String?   // "yyyy-MM-dd"，可选以兼容旧快照（缺 key 解码为 nil）
}

enum TodaySnapshotStore {
    static let suite = "group.cn.shineyin.PurpleStar"
    static let key = "purplestar_today_snapshot_v1"

    static func write() {
        // 引擎 almanac 走 queue.sync：整体丢到后台，主线程（didBecomeActive/打卡）零阻塞
        DispatchQueue.global(qos: .utility).async {
            let fallback = BirthInput(year: 1990, month: 1, day: 1, clockHour: 12, clockMinute: 0,
                                      gender: "female", unknownTime: true, longitude: nil,
                                      utcOffsetMinutes: 480, leapMonth: nil, name: "Me", province: nil, city: nil)
            let input = FriendsStore.shared.myInput ?? fallback
            let fortune = DailyFortuneEngine.fortune(birth: input, date: Date())
            let sign = DailySign.today()
            let moon = MoonPhase.today()
            let branch = TodayContext.currentHourBranch()
            let color = TodayContext.luckyColor()
            let now = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            let almanac = ZiweiEngine.shared.almanac(year: now.year ?? 2026, month: now.month ?? 1, day: now.day ?? 1)

            let snap = WidgetTodaySnapshot(
                theme: fortune.theme,
                guidance: fortune.guidance,
                luckyLine: fortune.luckyLine,
                luckyColor: color.name,
                signRank: sign.rank,
                signLine: sign.line,
                streak: StreakStore.shared.currentStreak,
                checkedToday: StreakStore.shared.isCheckedToday,
                yi: (almanac?.yi ?? []).prefix(3).joined(separator: " "),
                ji: (almanac?.ji ?? []).prefix(3).joined(separator: " "),
                moonSymbol: moon.symbol,
                moonName: moon.name,
                hourBranch: branch.zh,
                dateKey: dayKey()
            )
            let defaults = UserDefaults(suiteName: suite) ?? .standard
            if let data = try? JSONEncoder().encode(snap) {
                defaults.set(data, forKey: key)
            }
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    /// 日期键 "yyyy-MM-dd"（与 Widget 侧 dateKey 对齐）
    static func dayKey(_ date: Date = Date()) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

enum TodayContext {

    /// 当前时辰（地支名 + 英文）：23-1 子，1-3 丑…
    static func currentHourBranch(_ now: Date = Date()) -> (zh: String, en: String) {
        let hour = Calendar.current.component(.hour, from: now)
        let idx = ((hour + 1) / 2) % 12
        let zh = Glossary.branches[idx]
        let en = Glossary.branchEN[zh] ?? ""
        return (zh, en)
    }

    /// 今日幸运色（确定性）：五行色轮
    static func luckyColor(_ date: Date = Date()) -> (name: String, hex: String) {
        let colors = [
            ("Gold 金 · White", "E8C87E"),
            ("Water 水 · Indigo", "5B6BB5"),
            ("Wood 木 · Jade", "5FB89E"),
            ("Fire 火 · Vermilion", "DB5B4A"),
            ("Earth 土 · Amber", "C99A5B"),
        ]
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let seed = (c.year ?? 2000) * 10000 + (c.month ?? 1) * 100 + (c.day ?? 1)
        return colors[seed % colors.count]
    }
}
