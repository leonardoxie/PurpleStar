import WidgetKit
import SwiftUI
import AppIntents

extension Color {
    init(hex: String) {
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        self.init(red: Double((rgb >> 16) & 0xFF) / 255,
                  green: Double((rgb >> 8) & 0xFF) / 255,
                  blue: Double(rgb & 0xFF) / 255)
    }
}

// MARK: - 共享数据（App Group 快照；可用时优先使用）

struct TodaySnapshot: Codable {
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

enum SnapshotStore {
    static let suite = "group.cn.shineyin.PurpleStar"
    static let key = "purplestar_today_snapshot_v1"

    static func load() -> TodaySnapshot? {
        guard let data = UserDefaults(suiteName: suite)?.data(forKey: key),
              let snap = try? JSONDecoder().decode(TodaySnapshot.self, from: data) else { return nil }
        return snap
    }

    /// 日期键 "yyyy-MM-dd"（与主 App 侧 dateKey 对齐）
    static func todayKey() -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

// MARK: - 自计算内容（App Group 不可用时的降级：与主 App 同算法同文案）

enum MiniContent {

    /// 每日一签 —— 与主 App DailySign 完全一致（同池同公式）
    struct Sign { let rank: String; let line: String; let hint: String }

    static let signPool: [Sign] = [
        Sign(rank: "上上签", line: "Fortune favors the one who is already walking.", hint: "Start before you feel ready."),
        Sign(rank: "上吉签", line: "A small door, opened willingly, leads to a larger room.", hint: "Accept the modest invitation."),
        Sign(rank: "中吉签", line: "What you water grows; what you stare at does not.", hint: "Return to one controllable act."),
        Sign(rank: "中平签", line: "Still waters are not idle — they are gathering.", hint: "A slow day is not a wasted day."),
        Sign(rank: "上上签", line: "The answer is older than the question.", hint: "Your first instinct already knew."),
        Sign(rank: "上吉签", line: "Two stones, placed steadily, outbuild a tower of one.", hint: "Consistency over intensity today."),
        Sign(rank: "中吉签", line: "A name spoken kindly lands like a coin in a jar.", hint: "Reach out to the one you thought of twice."),
        Sign(rank: "中平签", line: "The seed does not negotiate with the soil — it simply stays.", hint: "Stay with the uncomfortable middle."),
        Sign(rank: "下下签", line: "Not every storm is yours to sail into.", hint: "Step back from the fight that isn't yours."),
        Sign(rank: "上吉签", line: "Water finds the low ground and fills it.", hint: "Aim at the neglected corner of the problem."),
        Sign(rank: "中平签", line: "The second arrow is the one you fire at yourself.", hint: "Let the mistake be the mistake."),
        Sign(rank: "上上签", line: "The map is finished; only the walking remains.", hint: "Stop redrawing the plan."),
        Sign(rank: "上吉签", line: "What is done with love is never small.", hint: "Treat today's task as an offering."),
        Sign(rank: "中吉签", line: "The wind changed while you were reviewing the old forecast.", hint: "Update one assumption."),
    ]

    static func sign(for date: Date = Date()) -> Sign {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let seed = (comps.year ?? 2000) * 10000 + (comps.month ?? 1) * 100 + (comps.day ?? 1)
        return signPool[seed % signPool.count]
    }

    /// 月相 —— 与主 App MoonPhase 同算法
    static func moon(for date: Date = Date()) -> (symbol: String, name: String) {
        let synodic = 29.530588853
        let knownNewMoon = Date(timeIntervalSince1970: 946_729_860)
        var age = date.timeIntervalSince(knownNewMoon) / 86400
        age = age.truncatingRemainder(dividingBy: synodic)
        if age < 0 { age += synodic }
        let f = age / synodic
        switch f {
        case ..<0.0286: return ("🌑", "New Moon")
        case ..<0.2143: return ("🌒", "Waxing Crescent")
        case ..<0.2857: return ("🌓", "First Quarter")
        case ..<0.4643: return ("🌔", "Waxing Gibbous")
        case ..<0.5357: return ("🌕", "Full Moon")
        case ..<0.7143: return ("🌖", "Waning Gibbous")
        case ..<0.7857: return ("🌗", "Last Quarter")
        default: return ("🌘", "Waning Crescent")
        }
    }

    static func dateText(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: date)
    }
}

// MARK: - 交互式打卡 Intent

struct CheckInIntent: AppIntent {
    static var title: LocalizedStringResource = "Mark practice done"

    func perform() async throws -> some IntentResult {
        // 与主 App StreakStore 同一套账：双 suite + 新旧两键都写、都合并读，
        // 日期 ID 统一 "yyyy-MM-dd"（App Group 不可用时也能与 App 同步）
        var stores: [UserDefaults] = [.standard]
        if let suite = UserDefaults(suiteName: SnapshotStore.suite) { stores.append(suite) }
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let today = f.string(from: Date())
        for defaults in stores {
            var days = Set(defaults.array(forKey: "purplestar_streak_days") as? [String] ?? [])
            days.formUnion(defaults.array(forKey: "purplestar_streak_days_v1") as? [String] ?? [])
            days.insert(today)
            let arr = Array(days)
            defaults.set(arr, forKey: "purplestar_streak_days")
            defaults.set(arr, forKey: "purplestar_streak_days_v1")
        }
        return .result()
    }
}

// MARK: - Timeline

struct TodayEntry: TimelineEntry {
    let date: Date
    let snapshot: TodaySnapshot?
    let isStale: Bool   // 快照存在但 dateKey 非今日（含旧快照无 dateKey）
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry {
        TodayEntry(date: .now, snapshot: nil, isStale: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let entry = currentEntry()
        completion(Timeline(entries: [entry], policy: .after(.now + 2 * 3600)))
    }

    private func currentEntry() -> TodayEntry {
        let snap = SnapshotStore.load()
        // dateKey 非今日（含 nil）一律按过期处理：视图走 MiniContent 兜底
        let stale = snap.map { $0.dateKey != SnapshotStore.todayKey() } ?? false
        return TodayEntry(date: .now, snapshot: snap, isStale: stale)
    }
}

// MARK: - Widget 视图

struct TodayWidgetView: View {
    @Environment(\.widgetFamily) var family
    var entry: TodayEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemLarge:
            largeView
        case .accessoryRectangular:
            rectView
        case .accessoryCircular:
            circularView
        default:
            mediumView
        }
    }

    private var date: Date { entry.date }
    private var sign: MiniContent.Sign { MiniContent.sign(for: date) }
    private var moon: (symbol: String, name: String) { MiniContent.moon(for: date) }
    /// 过期快照视同无快照：一律走 MiniContent 自算内容
    private var fresh: TodaySnapshot? { entry.isStale ? nil : entry.snapshot }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(moon.symbol)
                Spacer()
                Text(fresh?.signRank ?? sign.rank)
                    .font(.caption2.bold())
                    .foregroundStyle(Color(hex: "E8C87A"))
            }
            Text(fresh?.signLine ?? sign.line)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(3)
            Spacer(minLength: 0)
            if let s = fresh, s.checkedToday {
                Label("Done", systemImage: "checkmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(Color(hex: "7FB8A8"))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(MiniContent.dateText(date))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Text("\(moon.symbol) \(moon.name)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(fresh?.signRank ?? sign.rank)
                    .font(.caption.bold())
                    .foregroundStyle(Color(hex: "E8C87A"))
                Text(fresh?.signLine ?? sign.line)
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }
            Text(fresh?.guidance ?? sign.hint)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.7))
                .lineLimit(2)
            if entry.isStale {
                Text("Open to refresh")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.45))
            }
            Spacer(minLength: 0)
            HStack {
                if let s = fresh, !s.yi.isEmpty {
                    Text("宜 \(s.yi)")
                        .font(.caption2)
                        .foregroundStyle(Color(hex: "7FB8A8"))
                        .lineLimit(1)
                }
                Spacer()
                Button(intent: CheckInIntent()) {
                    Label(fresh?.checkedToday ?? false ? "Done" : "Check in",
                          systemImage: fresh?.checkedToday ?? false ? "checkmark.circle.fill" : "circle")
                        .font(.caption2.bold())
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color(hex: "E8C87A"))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            mediumView
            GoldDivider()
            VStack(alignment: .leading, spacing: 6) {
                if let s = fresh, !s.luckyLine.isEmpty {
                    Text("Today's Lucky Hours 今日吉时")
                        .font(.caption2.bold())
                        .foregroundStyle(Color(hex: "E8C87A"))
                    Text(s.luckyLine)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                } else {
                    // 无快照/过期：MiniContent 组合内容，不用引导占位语
                    // （签 rank/line/hint 与打卡按钮已在上方 mediumView 内）
                    Text("Today's Lucky Prompt 今日提示")
                        .font(.caption2.bold())
                        .foregroundStyle(Color(hex: "E8C87A"))
                    Text("\(moon.symbol) \(moon.name)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Lucky prompt: \(sign.hint)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var rectView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(fresh?.signRank ?? sign.rank)
                .font(.caption2.bold())
                .foregroundStyle(Color(hex: "E8C87A"))
            Text(fresh?.signLine ?? sign.line)
                .font(.caption2)
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            Text(fresh?.moonSymbol ?? moon.symbol)
                .font(.title2)
        }
    }
}

private struct GoldDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color(hex: "E8C87A").opacity(0.25))
            .frame(height: 0.5)
    }
}

// MARK: - Widget 定义

struct PurpleStarToday: Widget {
    let kind = "PurpleStarToday"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
                .containerBackground(Color(hex: "16123A"), for: .widget)
        }
        .configurationDisplayName("Today's Fortune 今日运势")
        .description("Daily sign, moon phase and fortune. 每日签文与月相。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryCircular])
    }
}

@main
struct PurpleStarWidgetBundle: WidgetBundle {
    var body: some Widget {
        PurpleStarToday()
    }
}
