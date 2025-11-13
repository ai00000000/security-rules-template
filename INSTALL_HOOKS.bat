@echo off
REM Git Hooks インストールスクリプト（Windows用）

echo.
echo ==========================================
echo Git Hooks インストール
echo ==========================================
echo.

REM .git ディレクトリが存在するか確認
if not exist ".git" (
    echo エラー: .git ディレクトリが見つかりません
    echo このスクリプトはGitリポジトリのルートで実行してください
    pause
    exit /b 1
)

REM .git/hooks ディレクトリを作成
if not exist ".git\hooks" (
    mkdir ".git\hooks"
)

REM pre-commit フックをコピー
echo pre-commit フックをインストール中...
copy /Y ".git-hooks\pre-commit" ".git\hooks\pre-commit" >nul

if %ERRORLEVEL% EQU 0 (
    echo ✓ pre-commit フックをインストールしました
) else (
    echo ✗ pre-commit フックのインストールに失敗しました
    pause
    exit /b 1
)

echo.
echo ==========================================
echo インストール完了
echo ==========================================
echo.
echo Git Hooks が有効になりました。
echo.
echo これにより、コミット前に自動的にセキュリティチェックが実行されます。
echo 機密情報が検出された場合、コミットは拒否されます。
echo.
echo 詳細は SECURITY_RULES.md を参照してください。
echo.

pause
