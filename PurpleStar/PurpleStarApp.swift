import SwiftUI
import UserNotifications

/// 通知富交互回调：「Mark done」按钮后台直接打卡
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        NotificationManager.shared.registerCategories()
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.actionIdentifier == "MARK_PRACTICE_DONE" {
            if !StreakStore.shared.isCheckedToday {
                StreakStore.shared.toggleToday()
            }
        }
        if response.actionIdentifier == "DRAW_SIGN" {
            UserDefaults.standard.set(true, forKey: "purplestar_route_oracle")
        }
        completionHandler()
    }
}

@main
struct PurpleStarApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
// Theme / AppFont 已迁移至 DesignSystem/Theme.swift
