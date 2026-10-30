import Foundation

/// 存档的一张命盘（我的排盘历史）
struct ArchivedChart: Identifiable, Codable {
    let id: UUID
    var name: String
    var input: BirthInput
    var createdAt: Date

    init(id: UUID = UUID(), name: String, input: BirthInput, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.input = input
        self.createdAt = createdAt
    }
}

/// 排盘存档仓库：每次排盘自动存档（本地，不上传）
final class ChartStore: ObservableObject {
    static let shared = ChartStore()

    @Published var mine: [ArchivedChart] = []

    private let key = "purplestar_chart_archive_v1"

    private init() { load() }

    /// 排盘成功后调用；同一天同参数不重复存
    func archive(name: String, input: BirthInput) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let dup = mine.first(where: { $0.input == input }) {
            var updated = dup
            updated.name = trimmed.isEmpty ? updated.name : trimmed
            mine.removeAll { $0.id == dup.id }
            mine.insert(updated, at: 0)
        } else {
            mine.insert(ArchivedChart(name: trimmed.isEmpty ? "Unnamed 无名" : trimmed, input: input), at: 0)
        }
        save()
    }

    func delete(at offsets: IndexSet) {
        mine.remove(atOffsets: offsets)
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(mine) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let list = try? JSONDecoder().decode([ArchivedChart].self, from: data) {
            mine = list
        }
    }
}
