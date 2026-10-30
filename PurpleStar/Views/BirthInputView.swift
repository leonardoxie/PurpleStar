import SwiftUI

/// 出生信息录入 · Native iOS form：
/// insetGrouped List 分节（命主 / 生辰 / 出生地 / 真太阳时实时预览）+ MapKit 选点 + 金色排盘主按钮。
/// 数据流与 v0.1 完全一致：BirthInput 构造 → ZiweiEngine.shared.generate(input)。
struct BirthInputView: View {

    // MARK: - State

    @State private var name = ""
    @State private var isMale = true
    @State private var birthDate = Calendar.current.date(from: DateComponents(year: 1990, month: 1, day: 1)) ?? Date()
    @State private var birthTime = Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @State private var unknownTime = false

    /// MapKit 选点结果（替代旧版手动经度/时区输入）
    @State private var place: BirthPlace?
    @State private var showPlaceSearch = false

    /// 真太阳时实时预览（后台计算 + 300ms 防抖）
    @State private var previewMeta: ChartMeta?
    @State private var previewing = false
    @State private var previewWork: DispatchWorkItem?

    @State private var isCasting = false
    @State private var errorMessage: String?
    @State private var result: ChartResult?

    private static let branchNames = [
        "Zi 子", "Chou 丑", "Yin 寅", "Mao 卯", "Chen 辰", "Si 巳",
        "Wu 午", "Wei 未", "Shen 申", "You 酉", "Xu 戌", "Hai 亥"
    ]

    // MARK: - Body

    var body: some View {
        List {
            headerSection
            detailsSection
            momentSection
            placeSection
            previewSection
            castSection
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bgBottom.ignoresSafeArea())
        .tint(Theme.gold)
        .preferredColorScheme(.dark)
        .navigationTitle("New Chart")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: schedulePreview)
        .onChange(of: birthDate) { _, _ in schedulePreview() }
        .onChange(of: birthTime) { _, _ in schedulePreview() }
        .onChange(of: unknownTime) { _, _ in schedulePreview() }
        .onChange(of: isMale) { _, _ in schedulePreview() }
        .onChange(of: place) { _, _ in schedulePreview() }
        .sheet(isPresented: $showPlaceSearch) {
            PlaceSearchView(referenceDate: birthDate) { picked in
                place = picked
            }
        }
        .alert("Cannot cast chart", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .navigationDestination(isPresented: Binding(
            get: { result != nil },
            set: { if !$0 { result = nil } }
        )) {
            if let result {
                ChartBoardView(result: result)
            }
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Tell the stars when you arrived")
                    .font(AppFont.display(24))
                    .foregroundStyle(Theme.goldBright)
                Text("出生信息 · Birth Particulars")
                    .font(AppFont.cjk(13))
                    .foregroundStyle(Theme.gold.opacity(0.8))
                GoldHairline()
                    .frame(width: 64)
                Text("The more precise your birth moment, the finer the chart. If the hour is uncertain, mark it unknown and we will read the palaces only.")
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 6)
            .listRowBackground(Color.clear)
        }
    }

    /// 命主 · Your Details
    private var detailsSection: some View {
        Section {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle")
                    .foregroundStyle(Theme.gold)
                    .frame(width: 22)
                TextField("Name (optional)", text: $name)
                    .font(AppFont.body(15))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            HStack(spacing: 12) {
                Image(systemName: "figure.stand")
                    .foregroundStyle(Theme.gold)
                    .frame(width: 22)
                Picker("Gender", selection: $isMale) {
                    Text("Male 男").tag(true)
                    Text("Female 女").tag(false)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
        } header: {
            sectionHeader(english: "Your Details", chinese: "命主")
        }
    }

    /// 生辰 · Birth Moment
    private var momentSection: some View {
        Section {
            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .foregroundStyle(Theme.gold)
                    .frame(width: 22)
                DatePicker("Birth date", selection: $birthDate, displayedComponents: .date)
                    .font(AppFont.body(15))
                    .labelsHidden()
            }
            HStack(spacing: 12) {
                Image(systemName: "clock.badge.questionmark")
                    .foregroundStyle(Theme.gold)
                    .frame(width: 22)
                Toggle(isOn: $unknownTime) {
                    HStack(spacing: 6) {
                        Text("Birth time unknown")
                            .font(AppFont.body(15))
                        Text("时辰未知")
                            .font(AppFont.cjk(11))
                            .foregroundStyle(Theme.gold.opacity(0.75))
                    }
                }
            }
            if !unknownTime {
                HStack(spacing: 12) {
                    Image(systemName: "clock")
                        .foregroundStyle(Theme.gold)
                        .frame(width: 22)
                    DatePicker("Birth time", selection: $birthTime, displayedComponents: .hourAndMinute)
                        .font(AppFont.body(15))
                        .labelsHidden()
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        } header: {
            sectionHeader(english: "Birth Moment", chinese: "生辰")
        } footer: {
            Text("A chart born in the late Zi hour (23:00–23:59) is cast on the next day — the classic rule. 晚子时按次日。\n\nFor reflection and entertainment. Not professional advice. 仅供反思与娱乐，不构成专业建议。")
                .font(AppFont.caption(11))
                .foregroundStyle(Theme.textSecondary)
        }
        .animation(.easeInOut(duration: 0.2), value: unknownTime)
    }

    /// 出生地 · Birthplace（MapKit 选点，不再手动输入经度/时区）
    private var placeSection: some View {
        Section {
            Button {
                showPlaceSearch = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundStyle(Theme.gold)
                        .frame(width: 22)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(place?.name ?? "Search city or address…")
                            .font(AppFont.body(15))
                            .foregroundStyle(place == nil ? Theme.textSecondary : Theme.textPrimary)
                        if let place {
                            Text(String(format: "Longitude %.2f° · UTC%+d:%02d",
                                       place.longitude,
                                       place.utcOffsetMinutes / 60,
                                       abs(place.utcOffsetMinutes) % 60))
                                .font(AppFont.mono(11))
                                .foregroundStyle(Theme.gold.opacity(0.85))
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } header: {
            sectionHeader(english: "Birthplace", chinese: "出生地")
        } footer: {
            Text("Search any city or address — longitude and the timezone offset for your birth date are resolved automatically.")
                .font(AppFont.caption(11))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    /// 实时校正 · Live Preview（真实引擎，300ms 防抖）
    private var previewSection: some View {
        Section {
            if previewing && previewMeta == nil {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Consulting the engine…")
                        .font(AppFont.body(13))
                        .foregroundStyle(Theme.textSecondary)
                }
            } else if let meta = previewMeta {
                if let solar = meta.solar {
                    metaRow(icon: "sun.max",
                            label: "True solar time",
                            cjk: "真太阳时",
                            value: solar.trueSolarClock,
                            note: String(format: "Δ %+.0f min", solar.totalCorrectionMinutes))
                }
                metaRow(icon: "moon.stars",
                        label: "Hour branch",
                        cjk: "时辰",
                        value: unknownTime
                            ? "Zi 子 (default)"
                            : Self.branchNames[meta.hourBranch % 12],
                        note: nil)
                if meta.dayOffset != 0 {
                    Label {
                        Text("Late Zi hour — charts on next day 晚子时按次日")
                            .font(AppFont.caption(11))
                    } icon: {
                        Image(systemName: "arrow.turn.down.right")
                    }
                    .foregroundStyle(Theme.gold)
                }
            } else {
                Text("Fill in the birth moment to see the true-solar-time correction.")
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)
            }
        } header: {
            sectionHeader(english: "Live Preview", chinese: "实时校正")
        } footer: {
            Text("We correct your clock time for longitude and the Equation of Time, then map it onto the twelve traditional double-hours (时辰) — the rhythm this system has kept for a thousand years.")
                .font(AppFont.caption(11))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    /// 排盘主按钮
    private var castSection: some View {
        Section {
            PrimaryGoldButton(title: "Cast Chart", chinese: "排盘", isLoading: isCasting, action: cast)
                .disabled(isCasting)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 12, trailing: 16))
                .listRowBackground(Color.clear)
        }
    }

    private func metaRow(icon: String, label: String, cjk: String, value: String, note: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.gold)
                .frame(width: 22)
            HStack(spacing: 6) {
                Text(label)
                    .font(AppFont.body(15))
                Text(cjk)
                    .font(AppFont.cjk(11))
                    .foregroundStyle(Theme.gold.opacity(0.75))
            }
            Spacer()
            Text(value)
                .font(AppFont.mono(14))
                .foregroundStyle(Theme.textPrimary)
            if let note {
                Text(note)
                    .font(AppFont.mono(11))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    private func sectionHeader(english: String, chinese: String) -> some View {
        HStack(spacing: 6) {
            Text(english.uppercased())
                .font(AppFont.caption(11, weight: .semibold))
                .foregroundStyle(Theme.gold)
            Text(chinese)
                .font(AppFont.cjk(11))
                .foregroundStyle(Theme.gold.opacity(0.6))
        }
        .textCase(nil)
    }

    // MARK: - Input 构造（与 v0.1 一致，勿改动字段）

    private func makeInput() -> BirthInput {
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: birthDate)
        let timeComponents = Calendar.current.dateComponents([.hour, .minute], from: birthTime)
        return BirthInput(
            year: dateComponents.year ?? 1990,
            month: dateComponents.month ?? 1,
            day: dateComponents.day ?? 1,
            clockHour: timeComponents.hour ?? 12,
            clockMinute: timeComponents.minute ?? 0,
            gender: isMale ? "male" : "female",
            unknownTime: unknownTime ? true : nil,
            longitude: place?.longitude,
            utcOffsetMinutes: place?.utcOffsetMinutes ?? 480,
            leapMonth: nil,
            name: name.isEmpty ? nil : name,
            province: nil,
            city: place?.name
        )
    }

    // MARK: - Live Preview（防抖 300ms，后台跑真实引擎）

    private func schedulePreview() {
        previewWork?.cancel()
        previewing = true
        let input = makeInput()
        let work = DispatchWorkItem {
            let meta = try? ZiweiEngine.shared.generate(input).meta
            DispatchQueue.main.async {
                previewMeta = meta
                previewing = false
            }
        }
        previewWork = work
        DispatchQueue.global(qos: .userInitiated)
            .asyncAfter(deadline: .now() + 0.3, execute: work)
    }

    // MARK: - Actions

    private func cast() {
        isCasting = true
        let input = makeInput()

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let chartResult = try ZiweiEngine.shared.generate(input)
                DispatchQueue.main.async {
                    self.result = chartResult
                    self.isCasting = false
                    FriendsStore.shared.saveMyInput(input)                       // 合盘对比用
                    ChartStore.shared.archive(name: input.name ?? "", input: input) // 历史归档
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isCasting = false
                }
            }
        }
    }
}

#Preview {
    NavigationStack { BirthInputView() }
        .preferredColorScheme(.dark)
}
