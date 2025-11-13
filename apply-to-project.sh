#!/bin/bash

# セキュリティルールを他のプロジェクトに適用するスクリプト（Unix版）

set -e

# 使い方
if [ -z "$1" ]; then
  echo "使い方: $0 <プロジェクトパス>"
  echo ""
  echo "例: $0 /path/to/my-project"
  exit 1
fi

TARGET_PROJECT="$1"

# プロジェクトの存在確認
if [ ! -d "$TARGET_PROJECT" ]; then
  echo "エラー: プロジェクトが見つかりません: $TARGET_PROJECT"
  exit 1
fi

echo ""
echo "=========================================="
echo "セキュリティルールを適用中"
echo "=========================================="
echo ""
echo "対象プロジェクト: $TARGET_PROJECT"
echo ""

# ファイルをコピー
echo "[1/6] セキュリティルール文書をコピー中..."
cp SECURITY_RULES.md "$TARGET_PROJECT/"
echo "✓ SECURITY_RULES.md をコピーしました"

echo "[2/6] Git Hooks をコピー中..."
mkdir -p "$TARGET_PROJECT/.git-hooks"
cp -r .git-hooks/* "$TARGET_PROJECT/.git-hooks/"
echo "✓ Git Hooks をコピーしました"

echo "[3/6] インストーラーをコピー中..."
cp install-security-hooks.bat "$TARGET_PROJECT/"
cp install-security-hooks.sh "$TARGET_PROJECT/"
chmod +x "$TARGET_PROJECT/install-security-hooks.sh"
echo "✓ インストーラーをコピーしました"

echo "[4/6] 設定ファイルをコピー中..."
mkdir -p "$TARGET_PROJECT/.security"
cp config/security-patterns.json "$TARGET_PROJECT/.security/"
echo "✓ 設定ファイルをコピーしました"

echo "[5/6] .gitignore を更新中..."
if [ -f "$TARGET_PROJECT/.gitignore" ]; then
  cat .gitignore.template >> "$TARGET_PROJECT/.gitignore"
  echo "✓ .gitignore に追加しました"
else
  cp .gitignore.template "$TARGET_PROJECT/.gitignore"
  echo "✓ .gitignore を作成しました"
fi

echo "[6/6] CLAUDE.md を更新中..."
if [ -f "$TARGET_PROJECT/CLAUDE.md" ]; then
  cat CLAUDE.md.template >> "$TARGET_PROJECT/CLAUDE.md"
  echo "✓ CLAUDE.md に追加しました"
else
  echo "- CLAUDE.md が存在しません（スキップ）"
fi

echo ""
echo "=========================================="
echo "Git Hooks をインストールしますか？"
echo "=========================================="
echo ""
read -p "インストールする (y/n)? " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
  cd "$TARGET_PROJECT"
  if [ -f "install-security-hooks.sh" ]; then
    chmod +x install-security-hooks.sh
    ./install-security-hooks.sh
  fi
fi

echo ""
echo "=========================================="
echo "適用完了"
echo "=========================================="
echo ""
echo "セキュリティルールが正常に適用されました。"
echo ""
echo "次のステップ:"
echo "1. $TARGET_PROJECT/SECURITY_RULES.md を確認"
echo "2. .security/security-patterns.json をカスタマイズ（必要に応じて）"
echo "3. テストコミットで動作確認"
echo ""
