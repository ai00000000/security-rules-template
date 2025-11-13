#!/bin/bash

# Git Hooks インストールスクリプト（macOS/Linux用）

echo ""
echo "=========================================="
echo "Git Hooks インストール"
echo "=========================================="
echo ""

# .git ディレクトリが存在するか確認
if [ ! -d ".git" ]; then
    echo "エラー: .git ディレクトリが見つかりません"
    echo "このスクリプトはGitリポジトリのルートで実行してください"
    exit 1
fi

# .git/hooks ディレクトリを作成
mkdir -p .git/hooks

# pre-commit フックをコピー
echo "pre-commit フックをインストール中..."
cp .git-hooks/pre-commit .git/hooks/pre-commit

if [ $? -eq 0 ]; then
    echo "✓ pre-commit フックをインストールしました"
else
    echo "✗ pre-commit フックのインストールに失敗しました"
    exit 1
fi

# 実行権限を付与
chmod +x .git/hooks/pre-commit
echo "✓ 実行権限を付与しました"

echo ""
echo "=========================================="
echo "インストール完了"
echo "=========================================="
echo ""
echo "Git Hooks が有効になりました。"
echo ""
echo "これにより、コミット前に自動的にセキュリティチェックが実行されます。"
echo "機密情報が検出された場合、コミットは拒否されます。"
echo ""
echo "詳細は SECURITY_RULES.md を参照してください。"
echo ""
