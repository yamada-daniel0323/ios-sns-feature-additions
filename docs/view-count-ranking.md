# 閲覧数カウント機能と閲覧数順ランキング機能の実装

## 概要
XCodeプロジェクトに閲覧数カウント機能と閲覧数順ランキング表示機能を追加しました。

## 実装内容

### 1. iOSアプリ側の変更

#### Postモデルの更新 (`App/Models/Post.swift`)
- `viewCount`フィールドを追加
- `CodingKeys`に`viewCount`を追加
- デコーダーとイニシャライザを更新

#### PostServiceの更新 (`App/Services/PostService.swift`)
- `fetchViewRankedPostsAsync()`: 閲覧数順ランキング取得API
- `incrementViewCount(postId:)`: 閲覧数カウントアップAPI

#### PostCellの更新 (`App/Views/PostCell.swift`)
- 閲覧数ボタンをRTボタンの隣に追加
- `handleView()`メソッドで閲覧数カウント機能を実装
- 閲覧数表示機能を追加

#### TimelineViewの更新 (`App/Views/TimelineView.swift`)
- タブに「閲覧数順」を追加
- `loadPosts()`メソッドで閲覧数順APIを呼び出し

### 2. Lambda関数の作成

#### 閲覧数カウント用Lambda (`lambda_view_count.py`)
- **機能**: 投稿の閲覧数をカウントアップ
- **エンドポイント**: `POST /posts/post/view`
- **処理内容**:
  - DynamoDBの`viewCount`フィールドをインクリメント
  - 存在しない場合は0から開始
  - 更新後の閲覧数を返却

#### 閲覧数順ランキング取得用Lambda (`lambda_view_ranking.py`)
- **機能**: 閲覧数順で投稿を取得
- **エンドポイント**: `GET /posts/sort-by-view`
- **処理内容**:
  - DynamoDB GSI `categoryOrderedByViewCount`を使用
  - 閲覧数降順で50件取得
  - ユーザー情報と投稿情報を結合して返却

### 3. DynamoDBの更新

#### GSI（Global Secondary Index）の追加
- **インデックス名**: `categoryOrderedByViewCount`
- **パーティションキー**: `category`
- **ソートキー**: `viewCount`
- **プロジェクション**: ALL

#### CloudFormationテンプレート (`dynamodb_gsi_update.yaml`)
- 既存のテーブルにGSIを追加
- 既存の`categoryOrderedByLikeCount`GSIも含む

## API仕様

### 閲覧数カウントアップAPI
```
POST /posts/post/view
Content-Type: application/json

Request Body:
{
  "postId": 123
}

Response:
{
  "message": "View count incremented successfully",
  "postId": 123,
  "viewCount": 42
}
```

### 閲覧数順ランキング取得API
```
GET /posts/sort-by-view

Response:
[
  {
    "postId": "POST#123",
    "userId": "USER-UUID",
    "nickname": "ユーザー名",
    "icon": "https://...",
    "type": "text",
    "content": "投稿内容",
    "likeCount": 10,
    "rtCount": 5,
    "replyCount": 2,
    "viewCount": 100,
    "timestamp": "2025-01-01T00:00:00Z",
    "photoUrls": [],
    "movieUrl": null
  }
]
```

## デプロイ手順

### 1. DynamoDB GSIの追加
```bash
aws cloudformation deploy \
  --template-file dynamodb_gsi_update.yaml \
  --stack-name app-dynamodb-gsi-update \
  --capabilities CAPABILITY_IAM
```

### 2. Lambda関数のデプロイ
```bash
# 閲覧数カウント用Lambda
aws lambda create-function \
  --function-name App-IncrementViewCount \
  --runtime python3.9 \
  --handler lambda_view_count.lambda_handler \
  --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \
  --zip-file fileb://lambda_view_count.zip

# 閲覧数順ランキング取得用Lambda
aws lambda create-function \
  --function-name App-GetTopViewedPosts \
  --runtime python3.9 \
  --handler lambda_view_ranking.lambda_handler \
  --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \
  --zip-file fileb://lambda_view_ranking.zip
```

### 3. API Gatewayの設定
- `/posts/post/view` (POST) → `App-IncrementViewCount`
- `/posts/sort-by-view` (GET) → `App-GetTopViewedPosts`

## 使用方法

### iOSアプリ
1. タイムライン画面で「閲覧数順」タブを選択
2. 投稿の閲覧数ボタン（目のアイコン）をタップしてカウントアップ
3. 閲覧数が表示される

### 注意事項
- 閲覧数カウントは重複を防ぐ仕組みは実装していません（必要に応じて追加）
- GSIの作成には時間がかかる場合があります
- 既存の投稿には`viewCount`フィールドが存在しないため、初回アクセス時に0から開始されます

## 今後の改善点
1. 閲覧数カウントの重複防止（同一ユーザーの重複カウントを防ぐ）
2. 閲覧数カウントのバッチ処理
3. 閲覧数統計の詳細表示
4. 閲覧数による通知機能 