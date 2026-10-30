import Foundation

/// 今日断言 —— 打开 App 的第一句话：锋利、私人、值得截图。
/// 确定性：同盘同日同句；有命盘时以生辰+日期为种子（更私人），否则以日期为种子。
/// 语言分流：按系统语言取池——中文系统→全中文池，其余→全英文池（不再混池）。
enum DailyAssertion {

    /// 30 句英文断言池（voice：敢下判断、短句、第二人称、允许扎心）
    static let poolEN: [String] = [
        "You're not tired. You're uninterested. Swap the task, not the rest.",
        "The thing you keep checking your phone for — you already know who it is. Stop checking.",
        "You're not behind. You're just comparing your chapter 3 to someone else's chapter 20.",
        "What you water grows. What you keep staring at does not. Water something else today.",
        "The apology you're waiting for is not coming. Forgive them anyway — it's cheaper.",
        "You'll want to force it today. Don't. It moves tomorrow — only if you stop gripping it.",
        "You don't need more time. You need a smaller version of this. Ship the small one.",
        "Someone will flatter you today. Enjoy it for ten seconds, then get back to work.",
        "Your intuition is right. Your logic is lying. Pick the answer that scares you.",
        "You said 'maybe' to be kind. You gave them false hope. Say no faster.",
        "That conversation you're avoiding doubles in cost by Friday. Have it today.",
        "You forgive everyone except yourself. Give yourself the same deal today.",
        "Stop explaining yourself. The people who matter already get it. The rest don't deserve the draft.",
        "You're not busy. You're hiding behind busy. Do the one thing you're avoiding.",
        "Someone is talking about you. Good — it means you're ahead. Don't turn around.",
        "Your phone knows your mood before you do. Charge it in another room tonight.",
        "You keep rehearsing an argument you'll never have. Cancel the show. Sleep instead.",
        "A door is closing today. Don't hold it. Look at the one next to it.",
        "You overprepared because you're scared. Ship it at 80 percent. Fix it live.",
        "Being right is costing you people today. Decide which one you want to keep.",
        "You want the reward before the work. That's why the work never starts.",
        "Waste today if you must — waste it on something that makes you feel alive.",
        "Your standards are high for others and cruel for yourself. Even them out today.",
        "One honest sentence today beats three nice ones. Say the honest one first.",
        "You don't have a motivation problem. You have a starting problem. Start ugly.",
        "The boundary you're afraid to set is the one they need most. Set it before lunch.",
        "You're waiting to feel ready. Ready is a rumor. Go before you believe it.",
        "Not everything that hurts you is a lesson. Some of it is just a bad bet. Walk away.",
        "You checked again. The answer didn't change. Your thumb isn't the problem — your patience is.",
        "Say the thing you mean in the first sentence today. The second sentence is where you hide.",
    ]

    /// 30 句中文断言池（voice：敢下判断、短句、第二人称、允许扎心）
    static let poolZH: [String] = [
        "今天你会高估一个人的诚意。少给一成，看清楚再给。",
        "你昨天没做完的那件事，今天也做不完——除非你砍掉它一半。",
        "今天别做决定。你现在的判断力，配不上你的野心。",
        "今天你对别人都宽容，唯独对自己用刑。减刑一天。",
        "今天收到的消息里有一句真话，三句客气。找出来。",
        "把今天浪费掉也算数——但要浪费在让你开心的事上，不是让你麻木的事上。",
        "你不是没时间，你是没那么想要。承认它，然后选一个真正想要的。",
        "等别人先迈出那一步，是你今年最贵的消费。今天你先走。",
        "你反复排练的那句解释，没人要听。做出来，别解释。",
        "今天有人会让你失望。提前把期待降一格，你就赢了。",
        "你把休息当奖励，所以永远轮不到它。休息是配额，今天就用。",
        "别再打听那个人的近况。你打听的不是消息，是借口。",
        "今天适合删掉一段草稿、一个联系人、一个念头。删哪个都算数。",
        "你总在深夜做决定，在白天后悔。今天反过来试试。",
        "那件你拖了三天的事，成本已经翻倍。现在做，或者正式放弃。",
        "今天夸你的人未必懂你，敢反驳你的人才值得多看两眼。",
        "你的计划太满了，满到容不下运气。留一格给意外。",
        "别把忙碌当成绩。今天结束时，只数真正完成的那件。",
        "你不是在等机会，你是在等一个不会来的保证。没有那种东西。",
        "今天说话放慢一半。你说得快的时候，都在替自己开脱。",
        "你对别人的判断很准，对自己的判断掺水。今天把前者的办法用在后者身上。",
        "那条你没发出去的消息，其实你已经知道答案。别发了，去做别的。",
        "今天会有一点小小的顺。别贪，顺的时候最容易签错字。",
        "你委屈是因为你没说，不是因为他们坏。今天把话说在前面。",
        "把期待说出口。没说出口的期待，最后都变成怨气。",
        "今天别一心三用。你同时做三件事，是在逃避最难的那件。",
        "你已经够努力了，方向不对而已。今天先改方向，再谈努力。",
        "有人今天会试探你的底线。第一次就挡回去，比第二次省力。",
        "别为三年前的选择今天还债。你还够了，往前走。",
        "今天说一次真话，对自己说也算数。",
    ]

    /// 按系统语言选池：中文（zh*）→中文池，其余→英文池
    private static var pool: [String] {
        let code = Locale.current.language.languageCode?.identifier ?? "en"
        return code.hasPrefix("zh") ? poolZH : poolEN
    }

    /// 取今日断言（确定性）
    static func today(birth: BirthInput?, date: Date = Date()) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        var seed = (comps.year ?? 2000) * 10000 + (comps.month ?? 1) * 100 + (comps.day ?? 1)
        if let b = birth {
            seed = seed &+ b.year &* 31 &+ b.month &* 7 &+ b.day
        }
        return pool[abs(seed) % pool.count]
    }
}
