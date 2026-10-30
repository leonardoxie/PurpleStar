import Foundation
import UserNotifications

/// 每日运势提醒：本地通知（无服务器）。开启后滚动排 7 天，App 前台时补排。
final class NotificationManager {
    static let shared = NotificationManager()

    private let enabledKey = "purplestar_daily_reminder"

    static let dailyCategory = "DAILY_FORTUNE"

    var isEnabled: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    /// 注册富交互通知按钮：「Mark done」后台直接打卡，不用打开 App
    func registerCategories() {
        let markDone = UNNotificationAction(
            identifier: "MARK_PRACTICE_DONE",
            title: "Mark done 打卡",
            options: []
        )
        let drawSign = UNNotificationAction(
            identifier: "DRAW_SIGN",
            title: "Draw a Sign 求签",
            options: [.foreground]
        )
        let category = UNNotificationCategory(
            identifier: Self.dailyCategory,
            actions: [drawSign, markDone],
            intentIdentifiers: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    /// 开关（需要授权时弹系统授权框）
    func setEnabled(_ on: Bool, birth: BirthInput?) {
        UserDefaults.standard.set(on, forKey: enabledKey)
        if on {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                if granted {
                    self.scheduleWeek(birth: birth)
                } else {
                    UserDefaults.standard.set(false, forKey: self.enabledKey)
                }
            }
        } else {
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        }
    }

    /// 滚动排未来 7 天的每日提醒（内容逐日不同，来自 DailyFortune）
    func scheduleWeek(birth: BirthInput?) {
        guard isEnabled else { return }
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let fallback = BirthInput(year: 1990, month: 1, day: 1, clockHour: 12, clockMinute: 0,
                                  gender: "female", unknownTime: true, longitude: nil,
                                  utcOffsetMinutes: 480, leapMonth: nil, name: "Me", province: nil, city: nil)
        let input = birth ?? fallback
        let cal = Calendar.current

        for offset in 1...7 {
            guard let date = cal.date(byAdding: .day, value: offset, to: Date()) else { continue }
            let fortune = DailyFortuneEngine.fortune(birth: input, date: date)

            let content = UNMutableNotificationContent()
            content.title = "✦ \(fortune.theme)"
            content.body = fortune.guidance + "  " + fortune.luckyLine
            content.sound = .default
            content.categoryIdentifier = Self.dailyCategory

            var comps = cal.dateComponents([.year, .month, .day], from: date)
            comps.hour = 8
            comps.minute = 30
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(identifier: "purplestar.daily.\(offset)", content: content, trigger: trigger)
            center.add(request)
        }
    }
}
