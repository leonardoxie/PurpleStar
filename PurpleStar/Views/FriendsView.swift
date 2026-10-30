import SwiftUI

/// 好友星盘：好友列表 + 替朋友排盘 + 合盘入口 + 悬念邀约卡（裂变钩子）。
/// 数据全部本地（FriendsStore），不上传。
struct FriendsView: View {
    @ObservedObject private var store = FriendsStore.shared

    @State private var editingFriend: Friend?
    @State private var showEditor = false
    @State private var inviteFriend: Friend?
    @State private var compareTarget: CompareTarget?
    @State private var chartResult: ChartResult?
    @State private var alertMessage: String?
    @State private var pendingDeleteFriend: Friend?

    struct CompareTarget: Identifiable, Hashable {
        let id = UUID()
        let aName: String
        let aInput: BirthInput
        let bName: String
        let bInput: BirthInput
    }

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(spacing: 14) {
                    header

                    if store.friends.isEmpty {
                        emptyState
                    } else {
                        ForEach(store.friends) { friend in
                            friendRow(friend)
                        }
                    }

                    addButton

                    Text("Friend charts live on this device only — privacy first.")
                        .font(AppFont.caption(9))
                        .foregroundColor(Theme.textTertiary)
                        .padding(.bottom, 30)
                }
                .padding(16)
            }
        }
        .navigationTitle("Friends 好友")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditor) {
            FriendEditView(friend: editingFriend) { saved in
                if let existing = editingFriend, store.friends.contains(where: { $0.id == existing.id }) {
                    store.update(saved)
                } else {
                    store.add(saved)
                }
                editingFriend = nil
            }
        }
        .sheet(item: $inviteFriend) { friend in
            InviteTeaseView(friend: friend)
        }
        .navigationDestination(item: $compareTarget) { target in
            CompareView(aName: target.aName, aInput: target.aInput,
                        bName: target.bName, bInput: target.bInput)
        }
        .navigationDestination(isPresented: Binding(
            get: { chartResult != nil },
            set: { if !$0 { chartResult = nil } }
        )) {
            if let chartResult {
                ChartBoardView(result: chartResult)
            }
        }
        .alert("Friends", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
        .confirmationDialog("Delete? 删除后不可恢复",
                            isPresented: Binding(get: { pendingDeleteFriend != nil },
                                                 set: { if !$0 { pendingDeleteFriend = nil } }),
                            titleVisibility: .visible) {
            Button("Delete 删除", role: .destructive) {
                if let friend = pendingDeleteFriend {
                    store.delete(id: friend.id)
                }
                pendingDeleteFriend = nil
            }
            Button("Cancel 取消", role: .cancel) { pendingDeleteFriend = nil }
        }
    }

    // MARK: - 行 / 附件

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Cast the charts of people you know")
                .font(AppFont.title(19))
                .foregroundColor(Theme.textPrimary)
            Text("排好友的盘 · 合盘对比 · 悬念邀约")
                .font(AppFont.cjk(11))
                .foregroundColor(Theme.gold.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var emptyState: some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("No friends yet")
                    .font(AppFont.title(15))
                    .foregroundColor(Theme.textPrimary)
                Text("Add a friend's birth details to cast their chart, compare it with yours, or send them a tease card — they'll need the app to see the rest.")
                    .font(AppFont.body(12))
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }

    private func friendRow(_ friend: Friend) -> some View {
        GlassCard(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(friend.name)
                            .font(AppFont.title(15))
                            .foregroundColor(Theme.textPrimary)
                        Text(birthLabel(friend.input))
                            .font(AppFont.mono(9))
                            .foregroundColor(Theme.textSecondary)
                    }
                    Spacer()
                    SealStamp(text: "友", size: 26, rotation: -4)
                }

                GoldHairline().opacity(0.5)

                HStack(spacing: 8) {
                    actionChip("View Chart", "看盘") { cast(friend) }
                    actionChip("Compare", "合盘") { compareWithMe(friend) }
                    actionChip("Invite", "邀约") { inviteFriend = friend }
                    Spacer()
                    Menu {
                        Button("Compare with another friend…") {
                            compareWithFriend(friend)
                        }
                        Button("Edit") {
                            editingFriend = friend
                            showEditor = true
                        }
                        Button("Delete", role: .destructive) {
                            pendingDeleteFriend = friend
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(AppFont.caption(13))
                            .foregroundColor(Theme.textTertiary)
                            .frame(width: 30, height: 24)
                    }
                }
            }
        }
    }

    private func actionChip(_ en: String, _ zh: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(en).font(AppFont.caption(10, weight: .semibold))
                Text(zh).font(AppFont.cjk(8))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Theme.gold.opacity(0.14))
            .foregroundColor(Theme.goldBright)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var addButton: some View {
        Button {
            editingFriend = nil
            showEditor = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                Text("Add Friend 添加好友")
            }
            .font(AppFont.body(14, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(Theme.gold.opacity(0.16))
            .foregroundColor(Theme.goldBright)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 动作

    private func cast(_ friend: Friend) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let r = try ZiweiEngine.shared.generate(friend.input)
                DispatchQueue.main.async { self.chartResult = r }
            } catch {
                DispatchQueue.main.async { self.alertMessage = error.localizedDescription }
            }
        }
    }

    private func compareWithMe(_ friend: Friend) {
        guard let mine = store.myInput else {
            alertMessage = "Cast your own chart first (Home → Cast My Chart) — then we can compare."
            return
        }
        compareTarget = CompareTarget(
            aName: "Me", aInput: mine,
            bName: friend.name, bInput: friend.input
        )
    }

    private func compareWithFriend(_ friend: Friend) {
        guard let other = store.friends.first(where: { $0.id != friend.id }) else {
            alertMessage = "Add at least one more friend to compare two friends."
            return
        }
        compareTarget = CompareTarget(
            aName: friend.name, aInput: friend.input,
            bName: other.name, bInput: other.input
        )
    }

    private func birthLabel(_ input: BirthInput) -> String {
        let time = input.unknownTime == true ? "time unknown" : String(format: "%02d:%02d", input.clockHour, input.clockMinute)
        return "\(input.year)-\(String(format: "%02d", input.month))-\(String(format: "%02d", input.day)) · \(time) · \(input.gender == "male" ? "Male" : "Female")"
    }
}

// MARK: - 好友编辑

struct FriendEditView: View {
    let friend: Friend?
    var prefill: BirthInput? = nil
    let onSave: (Friend) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var isMale = true
    @State private var birthDate = Calendar.current.date(from: DateComponents(year: 1995, month: 1, day: 1)) ?? Date()
    @State private var birthTime = Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @State private var unknownTime = false
    @State private var place: BirthPlace?
    @State private var showPlaceSearch = false

    private var source: BirthInput? { friend?.input ?? prefill }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name 姓名") {
                    TextField("Your name", text: $name)
                        .frame(maxWidth: .infinity)
                        .onChange(of: name) { _, v in
                            if v.count > 24 { name = String(v.prefix(24)) }
                        }
                }

                Section("Gender 性别") {
                    Picker("Gender", selection: $isMale) {
                        Text("Male 男").tag(true)
                        Text("Female 女").tag(false)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Birth moment 生辰") {
                    DatePicker("Birth date 出生日期", selection: $birthDate, displayedComponents: .date)
                    Toggle("Birth time unknown 时辰未知", isOn: $unknownTime)
                    if !unknownTime {
                        DatePicker("Birth time 出生时间", selection: $birthTime, displayedComponents: .hourAndMinute)
                    }
                }

                Section {
                    Button {
                        showPlaceSearch = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Birthplace 出生地")
                                    .foregroundStyle(Theme.textPrimary)
                                if let place {
                                    Text(place.name)
                                        .font(AppFont.caption(11))
                                        .foregroundStyle(Theme.gold)
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }
                } header: {
                    Text("Birthplace 出生地")
                } footer: {
                    Text("Search any city — longitude and timezone are resolved automatically.")
                        .font(AppFont.caption(11))
                        .foregroundStyle(Theme.textSecondary)
                }

                Section {
                    Button(action: save) {
                        Text(friend == nil ? "Save Friend 保存" : "Save Changes 保存修改")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom)
            .navigationTitle(friend == nil && prefill == nil ? "Add Friend 添加好友" : "Edit Birth Info 编辑信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel 取消") { dismiss() }
                        .tint(Theme.gold)
                }
            }
            .sheet(isPresented: $showPlaceSearch) {
                PlaceSearchView(referenceDate: birthDate) { picked in
                    place = picked
                }
            }
            .onAppear(perform: preload)
        }
        .preferredColorScheme(.dark)
    }

    private func preload() {
        guard let input = source else { return }
        name = friend?.name ?? input.name ?? ""
        isMale = input.gender == "male"
        unknownTime = input.unknownTime == true
        if let d = Calendar.current.date(from: DateComponents(year: input.year, month: input.month, day: input.day)) {
            birthDate = d
        }
        if let t = Calendar.current.date(from: DateComponents(hour: input.clockHour, minute: input.clockMinute)) {
            birthTime = t
        }
        if input.longitude != nil || input.city != nil {
            place = BirthPlace(name: input.city ?? "Birthplace",
                               longitude: input.longitude ?? 0,
                               utcOffsetMinutes: input.utcOffsetMinutes ?? 480,
                               timeZoneId: nil)
        }
    }

    private func save() {
        name = name.components(separatedBy: .controlCharacters).joined()
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let dc = Calendar.current.dateComponents([.year, .month, .day], from: birthDate)
        let tc = Calendar.current.dateComponents([.hour, .minute], from: birthTime)
        let input = BirthInput(
            year: dc.year ?? 1995, month: dc.month ?? 1, day: dc.day ?? 1,
            clockHour: tc.hour ?? 12, clockMinute: tc.minute ?? 0,
            gender: isMale ? "male" : "female",
            unknownTime: unknownTime ? true : nil,
            longitude: place?.longitude ?? source?.longitude,
            utcOffsetMinutes: place?.utcOffsetMinutes ?? source?.utcOffsetMinutes,
            leapMonth: source?.leapMonth,
            name: name,
            province: source?.province,
            city: place?.name ?? source?.city
        )
        onSave(Friend(id: friend?.id ?? UUID(), name: name, input: input, createdAt: friend?.createdAt ?? Date()))
        dismiss()
    }
}

// MARK: - 悬念邀约卡（裂变核心：TA 必须装 App 看全盘）

struct InviteTeaseView: View {
    let friend: Friend

    @Environment(\.dismiss) private var dismiss

    @State private var tease: FriendTeaseResult?
    @State private var posterImage: UIImage?
    @State private var shareItem: PosterShareItem?

    var body: some View {
        NavigationStack {
            ZStack {
                CosmicBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        if let tease {
                            teaseCard(tease)
                            if let shareItem {
                                ShareLink(
                                    item: shareItem,
                                    preview: SharePreview(
                                        "I cast your chart — Purple Star Astrology",
                                        image: Image(uiImage: posterImage ?? UIImage())
                                    )
                                ) {
                                    PrimaryGoldButton(title: "Send the Tease", chinese: "发给 TA") {}
                                }
                            }
                            Text("They'll need Purple Star to see the full chart. That's the point. 😉")
                                .font(AppFont.caption(10))
                                .foregroundColor(Theme.textTertiary)
                        } else {
                            ProgressView().tint(Theme.gold).padding(.top, 60)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Invite \(friend.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }.tint(Theme.gold)
                }
            }
        }
        .preferredColorScheme(.dark)
        .task { load() }
    }

    private func load() {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let chart = try ZiweiEngine.shared.generate(friend.input)
                guard let birth = chart.chart.birthInfo else { return }
                let t = try ZiweiEngine.shared.friendTease(birth: birth)
                DispatchQueue.main.async {
                    self.tease = t
                    self.renderPoster(t)
                }
            } catch {
                DispatchQueue.main.async {
                    self.tease = FriendTeaseResult(ok: true, error: nil,
                        headline: "I cast your chart.",
                        detail: "There is a story written in your stars. Install Purple Star to read it.",
                        starName: nil, palaceName: nil, mingStars: nil, wuxingJuName: nil)
                }
            }
        }
    }

    private func teaseCard(_ t: FriendTeaseResult) -> some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text(t.headline ?? "I cast your chart.")
                    .font(AppFont.display(24))
                    .foregroundColor(Theme.goldBright)
                    .fixedSize(horizontal: false, vertical: true)

                Text(t.detail ?? "")
                    .font(AppFont.body(14))
                    .foregroundColor(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                GoldHairline()

                HStack(spacing: 8) {
                    if let palace = t.palaceName {
                        ChipBadge(text: "\(palace) · \(Glossary.palaceEN[palace] ?? "")", highlighted: true)
                    }
                    if let star = t.starName, !star.isEmpty {
                        ChipBadge(text: "\(star) · \(Glossary.starEN[star] ?? "")")
                    }
                }
            }
        }
    }

    private func renderPoster(_ t: FriendTeaseResult) {
        let poster = TeasePosterView(friendName: friend.name, tease: t)
        let renderer = ImageRenderer(content: poster.frame(width: 360, height: 480))
        renderer.scale = 3
        if let ui = renderer.uiImage, let data = ui.pngData() {
            self.posterImage = ui
            self.shareItem = PosterShareItem(data: data)
        }
    }
}

struct TeasePosterView: View {
    let friendName: String
    let tease: FriendTeaseResult

    var body: some View {
        ZStack {
            Theme.heroGradient

            VStack(spacing: 16) {
                LuopanView(size: 140, highlightBranch: nil, animated: false)
                    .padding(.top, 26)

                Text("FOR \(friendName.uppercased())")
                    .font(AppFont.caption(11, weight: .bold))
                    .foregroundColor(Theme.gold)
                    .tracking(3)

                Text(tease.headline ?? "I cast your chart.")
                    .font(AppFont.display(26))
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 26)
                    .fixedSize(horizontal: false, vertical: true)

                Text(tease.detail ?? "")
                    .font(AppFont.body(13))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                VStack(spacing: 4) {
                    Text("The rest of your chart is waiting.")
                        .font(AppFont.title(14))
                        .foregroundColor(Theme.goldBright)
                    Text("✦ Purple Star Astrology · 紫微斗数 ✦")
                        .font(AppFont.caption(9))
                        .foregroundColor(Theme.textTertiary)
                }
                .padding(.bottom, 22)
            }
            .padding(.horizontal, 14)
        }
    }
}
