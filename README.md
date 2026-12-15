# iOS SNS アプリへの機能追加（SwiftUI + AWS）

運用中の iOS SNS アプリ（SwiftUI、バックエンドは AWS Lambda + DynamoDB）に、機能を追加した仕事の記録です。
アプリ本体はお客さまのものなので、ここには **自分が書いたコードと設計の説明だけ** を置いています。アプリ名、API の URL、広告 ID は外しました。

## 担当した機能

### 1. ブロック機能（App Store 審査への対応）
- 投稿のメニューから、ユーザーをブロックしたり解除したりできる
- タイムライン、検索、投稿詳細、プロフィールから、ブロックした相手を自動で外す
- ブロックリストの管理画面
- **設計**：バックエンドを変えずに、アプリ側だけで完結させた
  - `BlockManager`（シングルトン + `ObservableObject`）がブロック状態を持ち、UserDefaults に保存する
  - 変更は `@Published` と NotificationCenter で各画面に伝わり、すぐに反映される
  - 各 ViewModel は、取得した投稿を `isUserBlocked` で絞り込む
- → [docs/block-feature.md](docs/block-feature.md)、[code/BlockManager.swift](code/BlockManager.swift)、[code/BlockListSettingsView.swift](code/BlockListSettingsView.swift)

### 2. 閲覧数のカウントと閲覧数ランキング（アプリ + サーバー）
- 投稿モデルに `viewCount` を追加し、タイムラインに「閲覧数順」のタブを追加
- Lambda（Python）を2つ追加
  - 閲覧数を増やす `POST /posts/post/view`（DynamoDB の `viewCount` を加算）
  - ランキングを返す `GET /posts/sort-by-view`
- DynamoDB に GSI（`category` × `viewCount`）を追加し、CloudFormation で反映。全件を読まずに、上位50件を取り出せる
- → [docs/view-count-ranking.md](docs/view-count-ranking.md)

### 3. 利用規約への同意画面
- 初めて起動したときに規約を表示し、同意したバージョンと日時を `@AppStorage` に保存
- → [code/TermsAgreementView.swift](code/TermsAgreementView.swift)

### 4. 広告（AdMob）
- アプリを開いたときの広告と、リワード広告を組み込み、本番用の ID に切り替えた
- 読み込んだ広告は4時間以内なら使い回し、期限を過ぎたら読み直す
- → [code/AppOpenAdManager.swift](code/AppOpenAdManager.swift)、[code/RewardAdManager.swift](code/RewardAdManager.swift)（広告 ID は Google 公式のテスト用 ID です）

## 技術

Swift / SwiftUI / Combine（ObservableObject）/ UserDefaults・AppStorage / Google Mobile Ads SDK / AWS Lambda（Python）/ DynamoDB（GSI）/ API Gateway / CloudFormation
