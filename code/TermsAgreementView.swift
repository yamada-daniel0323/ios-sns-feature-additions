
import SwiftUI

struct TermsAgreementView: View {
    // 状態管理用の変数
    @AppStorage("hasAgreedToTerms") private var hasAgreedToTerms = false
    @AppStorage("agreedTermsVersion") private var agreedTermsVersion = ""
    @AppStorage("agreedTermsDate") private var agreedTermsDate = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    // 利用規約のサンプルテキスト
    private let termsText = """
    （ここに利用規約の本文が入ります。公開用に省略）
    """
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // ヘッダー
                VStack(spacing: 12) {
                    Text("利用規約への同意")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("サービスをご利用いただくには、以下の規約への同意が必要です")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)
                .padding(.top)
                
                // 利用規約テキスト
                ScrollView {
                    Text(termsText)
                        .font(.system(size: 14))
                        .lineSpacing(4)
                        .padding()
                }
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding()
                

                Spacer()
                
                // ボタン
                VStack(spacing: 12) {
                    Button(action: {
                        handleAgreeButton()
                    }) {
                        Text("利用規約に同意する")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    
                    Button(action: {
                        handleDeclineButton()
                    }) {
                        Text("同意しない")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray)
                            .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
        .alert("確認", isPresented: $showAlert) {
            Button("OK") {
                // 同意後の場合は何もしない（自動的にメイン画面に遷移）
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    // 同意ボタンの処理
    private func handleAgreeButton() {
        // 同意状態を保存
        hasAgreedToTerms = true
        
        // 同意した時のバージョンと日時を保存
        agreedTermsVersion = "2025/08/12" // 利用規約の最終更新日がバージョンとして使用される
        agreedTermsDate = DateFormatter().string(from: Date()) // ユーザーが同意した日付
    }
    
    // 同意しないボタンの処理
    private func handleDeclineButton() {
        alertMessage = "利用規約に同意いただけない場合、アプリをご利用いただけません。\n\nアプリを使用するには、利用規約への同意が必要です。"
        showAlert = true
    }
}
