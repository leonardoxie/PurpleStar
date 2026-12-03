import SwiftUI

/// 分页主壳：排盘 / 存档 / 发现 / 我的
struct MainTabView: View {
    @ObservedObject private var locale = LocaleManager.shared
    @State private var onboarded = UserDefaults.standard.bool(forKey: "purplestar_onboarded_v1")
    @State private var selectedTab = 0

    var body: some View {
        Group {
        if !onboarded {
            OnboardingView()
        } else {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Chart", systemImage: "moon.stars")
                }
                .tag(0)
            ArchiveView()
                .tabItem {
                    Label("Archive", systemImage: "clock.arrow.circlepath")
                }
                .tag(1)
            FeedView()
                .tabItem {
                    Label("Discover", systemImage: "safari")
                }
                .tag(2)
            MeView()
                .tabItem {
                    Label("Me", systemImage: "person.crop.circle")
                }
                .tag(3)
        }
        }
        }
        .tint(Theme.gold)
        .preferredColorScheme(.dark)
        .id(locale.language.rawValue)   // 语言切换后整体重建
        .onReceive(NotificationCenter.default.publisher(for: .purpleStarOnboardingDone)) { _ in
            onboarded = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            NotificationManager.shared.scheduleWeek(birth: FriendsStore.shared.myInput)
            TodaySnapshotStore.write()
            // 通知深链：「Draw a Sign」动作 → 切到发现页并自动进入求签
            if UserDefaults.standard.bool(forKey: "purplestar_route_oracle") {
                UserDefaults.standard.set(false, forKey: "purplestar_route_oracle")
                selectedTab = 2
                NotificationCenter.default.post(name: Notification.Name("purpleStarOpenOracle"), object: nil)
            }
        }
    }
}

/// 我的：出生信息 / 隐私承诺 / 引擎信息（原生 List）
struct MeView: View {
    @ObservedObject private var store = FriendsStore.shared
    @ObservedObject private var locale = LocaleManager.shared
    @State private var showEditBirth = false
    @State private var reminderOn = NotificationManager.shared.isEnabled

    var body: some View {
        NavigationStack {
            List {
                Section("My Birth Info 我的出生信息") {
                    if let mine = store.myInput {
                        LabeledContent("Name 姓名", value: mine.name ?? "—")
                        LabeledContent("Born 出生",
                                       value: String(format: "%04d-%02d-%02d", mine.year, mine.month, mine.day))
                        LabeledContent("Time 时间", value: mine.unknownTime == true
                                       ? "Unknown 时辰未知"
                                       : String(format: "%02d:%02d", mine.clockHour, mine.clockMinute))
                        LabeledContent("Place 出生地", value: mine.city ?? "—")
                    } else {
                        Text("No birth info yet — cast a chart first.")
                            .foregroundStyle(Theme.textSecondary)
                    }
                    Button("Edit 编辑") { showEditBirth = true }
                        .tint(Theme.gold)
                }

                Section("Privacy 隐私") {
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Chart calculation stays on this device")
                                .font(AppFont.body(14))
                            Text("出生地搜索由 Apple 地图提供；命盘在设备上计算。")
                                .font(AppFont.caption(11))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    } icon: {
                        Image(systemName: "lock.shield.fill").foregroundStyle(Theme.jade)
                    }
                }

                Section("Reminders 提醒") {
                    Toggle(isOn: $reminderOn) {
                        Label("Daily Guidance 每日运势提醒", systemImage: "bell.badge")
                    }
                    .tint(Theme.gold)
                    .onChange(of: reminderOn) { _, on in
                        NotificationManager.shared.setEnabled(on, birth: store.myInput)
                    }
                    Text("A quiet nudge at 8:30 AM with your daily theme. 每天 8:30 推送当日主题。")
                        .font(AppFont.caption(11))
                        .foregroundStyle(Theme.textSecondary)
                }

                Section {
                    Text("For reflection and entertainment. Not professional advice. 仅供反思与娱乐，不构成专业建议。")
                        .font(AppFont.caption(10))
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Section("About 关于") {
                    NavigationLink {
                        LanguageView()
                    } label: {
                        LabeledContent("Language 语言", value: locale.language.displayName)
                    }
                    LabeledContent("Engine 引擎",
                                   value: "v\(ZiweiEngine.shared.engineVersion)")
                    LabeledContent("System 体系", value: "Zi Wei Dou Shu 紫微斗数")
                    Text("Imperial astrology, refined for over a thousand years — calculated with true solar time, on your device.")
                        .font(AppFont.caption(11))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom.ignoresSafeArea())
            .navigationTitle("Me")
            .sheet(isPresented: $showEditBirth) {
                FriendEditView(friend: nil, prefill: store.myInput) { saved in
                    store.saveMyInput(saved.input)
                }
            }
        }
    }
}

#Preview {
    MainTabView()
}
