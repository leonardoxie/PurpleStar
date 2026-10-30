import SwiftUI

/// 新用户引导流（4 步）：欢迎 → 排盘原理 → 功能导览 → 引导出盘。
/// 完成后写入 UserDefaults 标记，直接带着命盘进入主界面。
struct OnboardingView: View {
    @State private var page = 0

    // 第 4 步表单
    @State private var name = ""
    @State private var gender = 0   // 0 male 1 female
    @State private var birthDate = Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 15)) ?? Date()
    @State private var birthTime = Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @State private var unknownTime = false
    @State private var place: BirthPlace?
    @State private var showPlaceSearch = false
    @State private var isCasting = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            CosmicBackground()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    welcomePage.tag(0)
                    howItWorksPage.tag(1)
                    featuresPage.tag(2)
                    birthFormPage.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                bottomBar
            }
        }
        .sheet(isPresented: $showPlaceSearch) {
            PlaceSearchView(referenceDate: birthDate) { picked in
                place = picked
            }
        }
        .alert("Something went wrong", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    // MARK: - 第 1 步：欢迎

    private var welcomePage: some View {
        VStack(spacing: 24) {
            Spacer()
            LuopanView(size: 220, animated: true)
            VStack(spacing: 12) {
                Text("Purple Star Astrology")
                    .font(AppFont.display(30))
                    .foregroundStyle(Theme.goldBright)
                Text("紫微斗数 · The astrology Chinese emperors kept for themselves")
                    .font(AppFont.cjk(13))
                    .foregroundStyle(Theme.gold.opacity(0.85))
                    .multilineTextAlignment(.center)
                Text("A thousand-year imperial system — your Life Palace, your stars, your timing. Calculated with true solar time, entirely on your device.")
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Spacer()
        }
    }

    // MARK: - 第 2 步：排盘原理

    private var howItWorksPage: some View {
        VStack(alignment: .leading, spacing: 28) {
            Spacer()
            Text("How your chart is born")
                .font(AppFont.display(26))
                .foregroundStyle(Theme.goldBright)
                .frame(maxWidth: .infinity, alignment: .leading)

            stepRow(1, "clock", "Your birth moment",
                    "The exact time and place you arrived — to the minute if you can.")
            stepRow(2, "sun.max", "True Solar Time",
                    "We correct your clock for longitude and the Equation of Time — the way masters of this system have always done it.")
            stepRow(3, "square.grid.3x3.middle.filled", "Your Star Map",
                    "70+ stars settle into 12 palaces. That map is you — personality, love, work, wealth, timing.")
            Spacer()
        }
        .padding(28)
    }

    private func stepRow(_ n: Int, _ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Theme.gold.opacity(0.5), lineWidth: 1)
                    .frame(width: 40, height: 40)
                Text("\(n)")
                    .font(AppFont.display(17))
                    .foregroundStyle(Theme.goldBright)
            }
            VStack(alignment: .leading, spacing: 4) {
                Label(title, systemImage: icon)
                    .font(AppFont.title(16))
                    .foregroundStyle(Theme.textPrimary)
                Text(subtitle)
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - 第 3 步：功能导览

    private var featuresPage: some View {
        VStack(alignment: .leading, spacing: 22) {
            Spacer()
            Text("What waits inside")
                .font(AppFont.display(26))
                .foregroundStyle(Theme.goldBright)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                featureTile("book.pages.fill", "Full Reading", "个人全盘解读")
                featureTile("sun.min.fill", "Daily Fortune", "每日运势")
                featureTile("person.crop.circle.badge.checkmark", "Star Twin", "名人同盘")
                featureTile("person.2.fill", "Synastry", "好友合盘")
                featureTile("scroll.fill", "Almanac", "今日黄历")
                featureTile("moon.stars.fill", "Ask the Oracle", "问事求签")
            }
            Spacer()
        }
        .padding(28)
    }

    private func featureTile(_ icon: String, _ title: String, _ zh: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(AppFont.title(20))
                .foregroundStyle(Theme.gold)
            Text(title)
                .font(AppFont.body(13, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Text(zh)
                .font(AppFont.cjk(10))
                .foregroundStyle(Theme.gold.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(Theme.cardSolid.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - 第 4 步：引导出盘

    private var birthFormPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Let's cast your chart")
                    .font(AppFont.display(24))
                    .foregroundStyle(Theme.goldBright)
                Text("Tell the stars when you arrived. 先排一张自己的盘。")
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)

                GlassCard(padding: 14) {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Name")
                                .font(AppFont.body(13))
                                .foregroundStyle(Theme.textSecondary)
                            TextField("Your name", text: $name)
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(Theme.textPrimary)
                                .frame(maxWidth: .infinity)
                                .contentShape(Rectangle())
                        }
                        Divider().overlay(Theme.gold.opacity(0.2))
                        Picker("Gender", selection: $gender) {
                            Text("Male 男").tag(0)
                            Text("Female 女").tag(1)
                        }
                        .pickerStyle(.segmented)
                        Divider().overlay(Theme.gold.opacity(0.2))
                        DatePicker("Birth date", selection: $birthDate, displayedComponents: .date)
                            .foregroundStyle(Theme.textPrimary)
                        Toggle("Birth time unknown 时辰未知", isOn: $unknownTime)
                            .tint(Theme.gold)
                            .foregroundStyle(Theme.textPrimary)
                        if !unknownTime {
                            DatePicker("Birth time", selection: $birthTime, displayedComponents: .hourAndMinute)
                                .foregroundStyle(Theme.textPrimary)
                        }
                        Divider().overlay(Theme.gold.opacity(0.2))
                        Button {
                            showPlaceSearch = true
                        } label: {
                            HStack {
                                Image(systemName: "mappin.and.ellipse")
                                    .foregroundStyle(Theme.gold)
                                Text(place?.name ?? "Birthplace 出生地")
                                    .foregroundStyle(place == nil ? Theme.textSecondary : Theme.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(AppFont.caption(10))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                        }
                    }
                }
            }
            .padding(24)
        }
    }

    // MARK: - 底部按钮

    private var bottomBar: some View {
        VStack(spacing: 10) {
            if page < 3 {
                Button {
                    withAnimation { page += 1 }
                } label: {
                    Text(page == 0 ? "Begin 开始" : "Continue 继续")
                        .font(AppFont.title(16))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Theme.goldGradient)
                        .foregroundStyle(Theme.bgTop)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 28)

                Button("Skip for now 先跳过") {
                    complete(skipped: true)
                }
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textTertiary)
            } else {
                Button(action: cast) {
                    HStack {
                        if isCasting { ProgressView().tint(Theme.bgTop) }
                        Text("Cast My Chart 排我的命盘")
                            .font(AppFont.title(16))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.goldGradient)
                    .foregroundStyle(Theme.bgTop)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(isCasting)
                .padding(.horizontal, 28)

                Button("Skip for now 先跳过") {
                    complete(skipped: true)
                }
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.bottom, 18)
    }

    // MARK: - 出盘

    private func cast() {
        isCasting = true
        let cal = Calendar.current
        let d = cal.dateComponents([.year, .month, .day], from: birthDate)
        let t = cal.dateComponents([.hour, .minute], from: birthTime)
        let input = BirthInput(
            year: d.year ?? 1995, month: d.month ?? 1, day: d.day ?? 1,
            clockHour: unknownTime ? 0 : (t.hour ?? 12),
            clockMinute: unknownTime ? 0 : (t.minute ?? 0),
            gender: gender == 0 ? "male" : "female",
            unknownTime: unknownTime,
            longitude: place?.longitude,
            utcOffsetMinutes: place?.utcOffsetMinutes ?? 480,
            leapMonth: nil, name: name.isEmpty ? "Me" : name, province: nil, city: place?.name
        )
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let result = try ZiweiEngine.shared.generate(input)
                DispatchQueue.main.async {
                    FriendsStore.shared.saveMyInput(input)
                    ChartStore.shared.archive(name: input.name ?? "Me", input: input)
                    _ = result
                    self.isCasting = false
                    self.complete(skipped: false)
                }
            } catch {
                DispatchQueue.main.async {
                    self.isCasting = false
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func complete(skipped: Bool) {
        UserDefaults.standard.set(true, forKey: "purplestar_onboarded_v1")
        NotificationCenter.default.post(name: .purpleStarOnboardingDone, object: nil)
    }
}

extension Notification.Name {
    static let purpleStarOnboardingDone = Notification.Name("purplestar_onboarding_done")
}

#Preview {
    OnboardingView()
        .preferredColorScheme(.dark)
}
