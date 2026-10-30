import Foundation

/// 好友（用于合盘对比 / 悬念邀约）。出生信息本地存储，不上传。
struct Friend: Identifiable, Codable, Hashable {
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

/// 好友仓库：UserDefaults JSON 持久化（数据量小）。含「我」的出生信息。
final class FriendsStore: ObservableObject {
    static let shared = FriendsStore()

    @Published var friends: [Friend] = []
    @Published var myInput: BirthInput?
    private let friendsKey = "purplestar_friends_v1"
    private let myInputKey = "purplestar_my_input_v1"
    private init() {
        load()
    }

    // MARK: - 好友 CRUD

    func add(_ friend: Friend) {
        friends.append(friend)
        save()
    }

    func update(_ friend: Friend) {
        guard let idx = friends.firstIndex(where: { $0.id == friend.id }) else { return }
        friends[idx] = friend
        save()
    }

    func delete(at offsets: IndexSet) {
        friends.remove(atOffsets: offsets)
        save()
    }

    func delete(id: UUID) {
        friends.removeAll { $0.id == id }
        save()
    }

    // MARK: - 我的出生信息（排盘时自动保存，合盘用）

    func saveMyInput(_ input: BirthInput) {
        myInput = input
        if let data = try? JSONEncoder().encode(input) {
            UserDefaults.standard.set(data, forKey: myInputKey)
        }
    }

    // MARK: - 持久化

    private func save() {
        if let data = try? JSONEncoder().encode(friends) {
            UserDefaults.standard.set(data, forKey: friendsKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: friendsKey),
           let list = try? JSONDecoder().decode([Friend].self, from: data) {
            friends = list
        }
        if let data = UserDefaults.standard.data(forKey: myInputKey),
           let mine = try? JSONDecoder().decode(BirthInput.self, from: data) {
            myInput = mine
        }
    }
}