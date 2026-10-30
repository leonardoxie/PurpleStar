import Foundation

/// 每日运势 —— 基于个人盘的确定性日运内容。
/// 同盘同日永远同结果；不同人不同运。措辞为反思/赋能导向，不做具体事实预言。
struct DailyFortune {
    let theme: String              // 3-6 词主题
    let focusArea: String          // 聚焦宫位
    let guidance: String           // 25-40 词
    let luckyLine: String          // 幸运提示行
    let reflectionQuestion: String
}

enum DailyFortuneEngine {

    // MARK: - 内容池

    private static let themes = [
        "Say the Hard Thing", "Finish, Don't Polish", "Move Before Ready", "Guard Your Morning",
        "Drop the Dead Weight", "One Thing, Fully", "Force Nothing Today", "Trust the Slow Work",
        "Choose Your Fight", "Small Risk, Big Momentum", "Less Day, More Yours", "Body First, Strategy Second",
        "Speak Plainly Today", "Let It End", "Water What You Planted", "The Pause Wins",
    ]

    private static let luckyLines = [
        "Gold and evening light are yours. Wear them.",
        "Green morning. Start early; the day follows your first move.",
        "Indigo night. Do the quiet work after dark.",
        "Vermilion noon. Say it loud, say it at midday.",
        "Amber afternoon. Handle the money talk then.",
        "Silver at dawn. Up early beats up late.",
        "Bronze and dusk. Finish, don't start.",
        "Pearl at twilight. Forgive one thing before sleep.",
    ]

    private static let reflections = [
        "Who are you still waiting to hear from — and why?",
        "What are you calling 'later' that's really calling you?",
        "What deserves your best hours today, not your leftovers?",
        "What did you avoid yesterday that's still waiting today?",
        "Who needs your patience more than your advice right now?",
        "Where are you confusing motion with progress?",
        "What would you attempt if nobody ever found out?",
        "Which boundary, held today, protects your whole week?",
        "What can you repair instead of replace?",
        "Where did your attention go today — did you approve it?",
        "What are you carrying that was never yours?",
        "What are you gripping that needs you to let go?",
        "If today had one theme, what should it be?",
        "What truth are you rehearsing instead of saying?",
        "What small finish would make tomorrow lighter?",
        "Who would you be without that one worry?",
    ]

    private static let guidances = [
        "Your standards are stalling you. Ship the rough version before noon. The world rewards what exists, not what's perfect in your drafts folder. Done is the only proof that counts.",
        "Someone close is waiting for you to speak first. Drop the pride. Say the plain true thing tonight. The silence is costing more than the sentence ever will. 说破无毒.",
        "Stop checking your phone. You know exactly who you're waiting for. Put it face down and do the one task that moves your real life forward.",
        "Your body keeps score before your mind admits it. Sleep before midnight. Walk without headphones. Tonight's rest decides the week's mood — not tomorrow's plan.",
        "You're carrying something that was never yours. Hand it back today. Their reaction is their story. Your job is only to set it down and keep walking.",
        "The friction is feedback, not a wall. The plan is wrong, not you. Cut the step that keeps failing and move around it. Stubbornness is not strategy.",
        "Protect the morning. Your best thinking lives in the first three hours. Spend them on your own work before the world spends you on its.",
        "You'll want to force it today. Don't. It moves tomorrow — only if you stop gripping it. Loosen your hold and let the thing breathe. 顺其自然.",
        "Finish one thing. One. The half-done pile is eating your confidence. Pick the smallest item and close it before dinner. Momentum is built from finished things.",
        "Your influence is bigger than your title. A sentence of yours lands somewhere you'll never see. Choose the words, not the audience. Say less, mean it more.",
        "Someone needs your patience, not your advice. Listen past their first sentence today. The real problem always arrives second. Let them finish before you fix. Silence is the gift.",
        "Today rewards subtraction. Cancel one commitment. Drop one worry. Close one open loop. A smaller day belongs to you; a crowded day belongs to everyone else.",
        "The fast answer is yesterday's answer. Sit with the problem longer than feels comfortable. The real insight hides behind the boring question you keep skipping. Stay with it.",
        "You've been calling it 'later.' It's calling you now. Name the thing you're avoiding. Naming it shrinks it to human size. Then start — badly is fine.",
        "Something you seeded long ago is ready to pay. The habit, the project, the friendship you stopped watering. Return today and pour. Growth remembers who showed up.",
        "An old conversation is still open. Close it today — not with a verdict, but with one true sentence. Kind and blunt beat silent and polite. Say it.",
    ]

    /// 十二宫轮转标签（与 guidance 池配合）
    private static let focusAreas = [
        "Career 官禄宫", "Wealth 财帛宫", "Partnership 夫妻宫", "Health 疾厄宫",
        "Friends 交友宫", "Home 田宅宫", "Travel 迁移宫", "Well-Being 福德宫",
        "Life 命宫", "Siblings 兄弟宫", "Children 子女宫", "Parents 父母宫",
    ]

    // MARK: - 确定性生成

    static func fortune(birth: BirthInput, date: Date) -> DailyFortune {
        let day = dayNumber(date)
        let seed = hashSeed(birth: birth, day: day)
        let idx = { (mod: Int, salt: Int) in
            (seed &+ UInt64(bitPattern: Int64(salt)) &* 2654435761) % UInt64(mod)
        }
        let theme = themes[Int(idx(themes.count, 1))]
        let focus = focusAreas[Int(idx(focusAreas.count, 2))]
        let guidance = guidances[Int(idx(guidances.count, 3))]
        let lucky = luckyLines[Int(idx(luckyLines.count, 4))]
        let reflection = reflections[Int(idx(reflections.count, 5))]
        return DailyFortune(
            theme: theme,
            focusArea: focus,
            guidance: guidance,
            luckyLine: lucky,
            reflectionQuestion: reflection
        )
    }

    // MARK: - Helpers

    private static func dayNumber(_ date: Date) -> Int {
        let cal = Calendar(identifier: .gregorian)
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        return (comps.year ?? 2000) * 10000 + (comps.month ?? 1) * 100 + (comps.day ?? 1)
    }

    private static func hashSeed(birth: BirthInput, day: Int) -> UInt64 {
        var h: UInt64 = 1469598103934665603
        for value in [birth.year, birth.month, birth.day, birth.clockHour, birth.clockMinute,
                      birth.gender == "male" ? 1 : 2, day] {
            h ^= UInt64(bitPattern: Int64(value))
            h = h &* 1099511628211
        }
        return h
    }
}
