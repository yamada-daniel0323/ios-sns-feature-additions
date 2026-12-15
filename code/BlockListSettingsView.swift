import SwiftUI

// ブロックリスト管理画面
struct BlockListSettingsView: View {
    @StateObject private var blockManager = BlockManager.shared
    @State private var showUnblockAlert = false
    @State private var userToUnblock: String = ""
    @State private var showSuccessMessage = false
    @State private var successMessage: String = ""
    
    var body: some View {
        NavigationView {
            VStack {
                // ヘッダー
                VStack(spacing: 0) {
                    Text("ブロックリスト")
                        .font(.system(size: 24, weight: .bold))
                        .padding()
                }
                .background(Color(UIColor.systemBackground))
                .modifier(IgnoreMetalWarningsModifier())
                
                // ブロックリスト
                if blockManager.blockedUserIds.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("ブロックしているユーザーはいません")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("ユーザーをブロックすると、そのユーザーの投稿が表示されなくなります")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    Spacer()
                } else {
                    List {
                        ForEach(blockManager.getBlockedUserIds(), id: \.self) { userId in
                            HStack {
                                // ユーザーアイコン（デフォルト）
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Image(systemName: "person")
                                            .foregroundColor(.gray)
                                    )
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("ユーザーID: \(userId)")
                                        .font(.headline)
                                    Text("ブロック中")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                }
                                
                                Spacer()
                                
                                Button("ブロック解除") {
                                    userToUnblock = userId
                                    showUnblockAlert = true
                                }
                                .foregroundColor(.blue)
                                .font(.caption)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
        // ブロック解除確認アラート
        .alert("ブロック解除", isPresented: $showUnblockAlert) {
            Button("キャンセル", role: .cancel) { }
            Button("ブロック解除") {
                blockManager.unblockUser(userToUnblock)
                successMessage = "ユーザーのブロックを解除しました"
                showSuccessMessage = true
            }
        } message: {
            Text("このユーザーのブロックを解除しますか？")
        }
        // 成功メッセージアラート
        .alert("成功", isPresented: $showSuccessMessage) {
            Button("OK") {}
        } message: {
            Text(successMessage)
        }
    }
}

// メタル警告を無視するモディファイア（TimelineViewで定義済み）
