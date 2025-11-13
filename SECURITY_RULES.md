# セキュリティルール（必須）

**このプロジェクトで絶対に守るべきセキュリティルール**

---

## 🔴 絶対ルール（違反は致命的）

### ルール1: クライアントサイドに機密情報ゼロ

**定義**: 以下の情報は絶対にクライアントサイド（HTML, CSS, JavaScript）に含めてはいけない

#### ❌ 禁止事項

```javascript
// ❌ 絶対NG - シークレットキー
const STRIPE_SECRET_KEY = 'sk_live_xxxxx';
const STRIPE_SECRET_KEY = 'sk_test_xxxxx';

// ❌ 絶対NG - Webhook署名シークレット
const WEBHOOK_SECRET = 'whsec_xxxxx';

// ❌ 絶対NG - データベース接続情報
const DB_PASSWORD = 'password123';
const DB_CONNECTION_STRING = 'mongodb://user:pass@host';

// ❌ 絶対NG - APIシークレット
const API_SECRET = 'secret_key_xxxxx';

// ❌ 絶対NG - 暗号化キー
const ENCRYPTION_KEY = 'encryption_key_xxxxx';

// ❌ 絶対NG - プライベートキー
const PRIVATE_KEY = '-----BEGIN PRIVATE KEY-----';

// ❌ 絶対NG - アクセストークン
const ACCESS_TOKEN = 'ghp_xxxxxxxxxxxxx';
```

#### ✅ 許可事項

```javascript
// ✅ OK - 公開可能キー（名前に"public"や"publishable"が含まれる）
const STRIPE_PUBLIC_KEY = 'pk_live_xxxxx';
const STRIPE_PUBLISHABLE_KEY = 'pk_test_xxxxx';

// ✅ OK - 公開されているAPI（読み取り専用、レート制限あり）
const GOOGLE_MAPS_API_KEY = 'AIzaXXXXXXXX';  // 公開用、制限付き

// ✅ OK - 公開情報
const COMPANY_NAME = 'Example Corp';
const SUPPORT_EMAIL = 'support@example.com';
```

---

### ルール2: 環境変数で管理

**すべての機密情報は環境変数で管理する**

#### ✅ 正しい実装

**サーバーサイド（api/create-checkout-session.js）:**
```javascript
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);

const priceId = process.env.PRICE_ID_PERSONAL;
```

**.env ファイル:**
```env
STRIPE_SECRET_KEY=sk_live_xxxxx
PRICE_ID_PERSONAL=price_xxxxx
```

**.gitignore:**
```
.env
.env.local
.env.production
```

#### ❌ 間違った実装

```javascript
// ❌ ハードコーディング
const stripe = require('stripe')('sk_live_xxxxx');

// ❌ ファイルに直接記述
const config = {
  stripeKey: 'sk_live_xxxxx'
};
```

---

### ルール3: .envファイルをGitにコミットしない

#### ✅ 必須設定

**.gitignore に必ず含める:**
```
# 環境変数ファイル（絶対にコミットしない）
.env
.env.local
.env.development
.env.production
.env.*.local

# バックアップファイル
.env.backup
.env.old
```

#### ✅ 代わりに使用するもの

```
.env.example  # ✅ テンプレート（値は含めない）
```

**.env.example の例:**
```env
# Stripe APIキー
STRIPE_SECRET_KEY=sk_test_YOUR_KEY_HERE
STRIPE_PUBLIC_KEY=pk_test_YOUR_KEY_HERE

# 価格ID
PRICE_ID_PERSONAL=price_YOUR_ID_HERE
```

---

### ルール4: シークレットキーの識別

**以下のパターンを含むキーは機密情報として扱う**

| プレフィックス | 種類 | 機密性 |
|--------------|------|--------|
| `sk_` | シークレットキー | 🔴 機密 |
| `pk_` | 公開可能キー | 🟢 公開可 |
| `whsec_` | Webhook署名 | 🔴 機密 |
| `rk_` | 制限付きキー | 🟡 注意 |
| `password` | パスワード | 🔴 機密 |
| `secret` | シークレット | 🔴 機密 |
| `private` | プライベート | 🔴 機密 |
| `token` | トークン | 🔴 機密 |
| `api_key` | APIキー | 🟡 注意 |

---

## 🟡 重要ルール（推奨）

### ルール5: 価格情報の保護

#### ⚠️ 問題のある実装

```javascript
// ⚠️ クライアントサイドで価格IDを露出
const PRICE_IDS = {
  personal: 'price_xxxxx',    // 改ざん可能
  professional: 'price_xxxxx'
};
```

**リスク**: 悪意のあるユーザーが価格IDを改ざんして安い価格で購入

#### ✅ 安全な実装

```javascript
// ✅ サーバーサイドで価格IDを管理
// api/create-checkout-session.js
const priceMap = {
  personal: process.env.PRICE_ID_PERSONAL,
  professional: process.env.PRICE_ID_PROFESSIONAL
};
```

---

### ルール6: ログに機密情報を含めない

#### ❌ 危険なログ

```javascript
console.log('API Key:', process.env.STRIPE_SECRET_KEY);  // ❌
console.log('User password:', password);  // ❌
console.log('Credit card:', cardNumber);  // ❌
```

#### ✅ 安全なログ

```javascript
console.log('API Key:', '***masked***');  // ✅
console.log('User email:', email);  // ✅
console.log('Transaction ID:', transactionId);  // ✅
```

---

## 🔍 自動チェック

### pre-commitフック（Git）

**.git/hooks/pre-commit** に設定:

```bash
#!/bin/bash

# 機密情報パターンの検出
PATTERNS=(
  "sk_live_"
  "sk_test_"
  "whsec_"
  "password\s*=\s*['\"]"
  "api_key\s*=\s*['\"]"
  "secret\s*=\s*['\"]"
)

echo "🔍 セキュリティチェック実行中..."

for pattern in "${PATTERNS[@]}"; do
  if git diff --cached | grep -E "$pattern"; then
    echo "❌ エラー: 機密情報が検出されました"
    echo "パターン: $pattern"
    echo "コミットを中止します"
    exit 1
  fi
done

# .envファイルのチェック
if git diff --cached --name-only | grep -E "^\.env$"; then
  echo "❌ エラー: .envファイルをコミットしようとしています"
  echo ".envファイルは機密情報を含むため、コミットできません"
  exit 1
fi

echo "✅ セキュリティチェック完了"
exit 0
```

### 設定方法

```bash
# Windowsの場合
cd C:\projects\ai0w\desktop-2d-organizer\HP
cd .git/hooks
# pre-commit ファイルを作成して上記スクリプトをコピー

# 実行権限を付与
chmod +x pre-commit
```

---

## 📋 コードレビューチェックリスト

### プルリクエスト前に確認

- [ ] クライアントサイドに `sk_` で始まるキーが含まれていない
- [ ] クライアントサイドに `whsec_` で始まるキーが含まれていない
- [ ] クライアントサイドに `password` が含まれていない
- [ ] `.env` ファイルがコミットされていない
- [ ] `.gitignore` に `.env` が含まれている
- [ ] 環境変数が `process.env.XXX` で参照されている
- [ ] ログに機密情報が含まれていない
- [ ] ハードコーディングされた機密情報がない

### レビュワーが確認すべき項目

- [ ] 新しい環境変数が `.env.example` に追加されている
- [ ] 機密情報がコメントにも含まれていない
- [ ] エラーメッセージに機密情報が含まれていない
- [ ] デバッグコードが削除されている

---

## 🚨 違反時の対処法

### 機密情報をコミットしてしまった場合

#### ステップ1: 即座にキーを無効化

1. Stripeダッシュボードにログイン
2. 開発者 → APIキー
3. 漏洩したキーを削除
4. 新しいキーを生成

#### ステップ2: Gitの履歴から削除

```bash
# BFG Repo-Cleanerを使用（推奨）
brew install bfg  # macOS
# または https://rtyley.github.io/bfg-repo-cleaner/

# 機密情報を含むファイルを削除
bfg --delete-files .env
bfg --replace-text passwords.txt  # 置換リスト

# 履歴を書き換え
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# 強制プッシュ（注意！）
git push --force
```

#### ステップ3: チームに通知

漏洩した機密情報をすべてのチームメンバーに通知

#### ステップ4: 監視

- Stripeダッシュボードで不正な取引を監視
- ログを確認して不審なアクセスがないか確認

---

## 🛡️ 追加のセキュリティ対策

### 1. Stripeダッシュボード設定

- [ ] 2要素認証を有効化
- [ ] チーム権限を最小限に
- [ ] Webhookエンドポイントを検証
- [ ] テストモードと本番モードを明確に区別

### 2. Vercel/Netlify設定

- [ ] 環境変数を環境別に分離（Production/Preview/Development）
- [ ] デプロイフックURLを秘密にする
- [ ] ビルドログで機密情報をマスク

### 3. 定期的な監査

- [ ] 月1回、環境変数を見直す
- [ ] 使用していないAPIキーを削除
- [ ] アクセスログを確認
- [ ] 依存パッケージの脆弱性スキャン

---

## 📚 教育資料

### 新メンバー向けオリエンテーション

1. このSECURITY_RULES.mdを必読
2. .envファイルの作り方を学習
3. pre-commitフックの設定
4. テスト環境で練習

### 定期トレーニング

- 四半期ごとにセキュリティ研修
- 新しい脅威の共有
- ベストプラクティスの更新

---

## 🔗 参考リンク

- [Stripe セキュリティベストプラクティス](https://stripe.com/docs/security)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [GitHub Secret Scanning](https://docs.github.com/en/code-security/secret-scanning)
- [Vercel Environment Variables](https://vercel.com/docs/concepts/projects/environment-variables)

---

## ✅ 承認

このセキュリティルールは **すべての開発者が遵守する必須ルール** です。

違反した場合は：
1. コミットが拒否される
2. プルリクエストが却下される
3. 本番環境へのデプロイが停止される

---

**作成日**: 2025年1月
**最終更新**: 2025年1月
**バージョン**: 1.0
**ステータス**: 🔴 必須
