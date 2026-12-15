import Foundation

// ブロック機能を管理するクラス
class BlockManager: ObservableObject {
    static let shared = BlockManager()
    
    @Published private(set) var blockedUserIds: Set<String> = []
    
    private let userDefaultsKey = "blockedUserIds"
    
    private init() {
        loadBlockedUsers()
    }
    
    // ブロックリストをUserDefaultsから読み込み
    private func loadBlockedUsers() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let blockedUsers = try? JSONDecoder().decode(Set<String>.self, from: data) {
            blockedUserIds = blockedUsers
        }
    }
    
    // ブロックリストをUserDefaultsに保存
    private func saveBlockedUsers() {
        if let data = try? JSONEncoder().encode(blockedUserIds) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
    
    // ユーザーをブロック
    func blockUser(_ userId: String) {
        blockedUserIds.insert(userId)
        saveBlockedUsers()
        objectWillChange.send()
        
        // ブロック後の即座反映のため、通知を送信
        NotificationCenter.default.post(
            name: NSNotification.Name("UserBlocked"),
            object: nil,
            userInfo: ["userId": userId]
        )
    }
    
    // ユーザーのブロックを解除
    func unblockUser(_ userId: String) {
        blockedUserIds.remove(userId)
        saveBlockedUsers()
        objectWillChange.send()
        
        // ブロック解除後の即座反映のため、通知を送信
        NotificationCenter.default.post(
            name: NSNotification.Name("UserUnblocked"),
            object: nil,
            userInfo: ["userId": userId]
        )
    }
    
    // ユーザーがブロックされているかチェック
    func isUserBlocked(_ userId: String) -> Bool {
        return blockedUserIds.contains(userId)
    }
    
    // ブロックされているユーザーIDのリストを取得
    func getBlockedUserIds() -> [String] {
        return Array(blockedUserIds)
    }
    
    // ブロックリストをクリア（デバッグ用）
    func clearAllBlocks() {
        blockedUserIds.removeAll()
        saveBlockedUsers()
        objectWillChange.send()
    }
}
