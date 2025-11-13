@echo off
REM セキュリティルールを他のプロジェクトに適用するスクリプト（Windows版）

setlocal enabledelayedexpansion

if "%~1"=="" (
    echo 使い方: %~nx0 ^<プロジェクトパス^>
    echo.
    echo 例: %~nx0 C:\projects\my-project
    exit /b 1
)

set TARGET_PROJECT=%~1

if not exist "%TARGET_PROJECT%" (
    echo エラー: プロジェクトが見つかりません: %TARGET_PROJECT%
    exit /b 1
)

echo.
echo ==========================================
echo セキュリティルールを適用中
echo ==========================================
echo.
echo 対象プロジェクト: %TARGET_PROJECT%
echo.

REM ファイルをコピー
echo [1/6] セキュリティルール文書をコピー中...
copy /Y SECURITY_RULES.md "%TARGET_PROJECT%\" >nul
if %ERRORLEVEL% EQU 0 (
    echo ✓ SECURITY_RULES.md をコピーしました
) else (
    echo ✗ コピーに失敗しました
    exit /b 1
)

REM Git Hooksをコピー
echo [2/6] Git Hooks をコピー中...
if not exist "%TARGET_PROJECT%\.git-hooks" mkdir "%TARGET_PROJECT%\.git-hooks"
copy /Y .git-hooks\pre-commit "%TARGET_PROJECT%\.git-hooks\" >nul
echo ✓ Git Hooks をコピーしました

REM インストーラーをコピー
echo [3/6] インストーラーをコピー中...
copy /Y install-security-hooks.bat "%TARGET_PROJECT%\" >nul
copy /Y install-security-hooks.sh "%TARGET_PROJECT%\" >nul
echo ✓ インストーラーをコピーしました

REM 設定ファイルをコピー
echo [4/6] 設定ファイルをコピー中...
if not exist "%TARGET_PROJECT%\.security" mkdir "%TARGET_PROJECT%\.security"
copy /Y config\security-patterns.json "%TARGET_PROJECT%\.security\" >nul
echo ✓ 設定ファイルをコピーしました

REM .gitignoreに追加
echo [5/6] .gitignore を更新中...
if exist "%TARGET_PROJECT%\.gitignore" (
    type .gitignore.template >> "%TARGET_PROJECT%\.gitignore"
    echo ✓ .gitignore に追加しました
) else (
    copy /Y .gitignore.template "%TARGET_PROJECT%\.gitignore" >nul
    echo ✓ .gitignore を作成しました
)

REM CLAUDE.mdに追加
echo [6/6] CLAUDE.md を更新中...
if exist "%TARGET_PROJECT%\CLAUDE.md" (
    type CLAUDE.md.template >> "%TARGET_PROJECT%\CLAUDE.md"
    echo ✓ CLAUDE.md に追加しました
) else (
    echo - CLAUDE.md が存在しません（スキップ）
)

echo.
echo ==========================================
echo Git Hooks をインストールしますか？
echo ==========================================
echo.
set /p INSTALL_HOOKS="インストールする (Y/N)? "

if /i "%INSTALL_HOOKS%"=="Y" (
    cd /d "%TARGET_PROJECT%"
    if exist "install-security-hooks.bat" (
        call install-security-hooks.bat
    )
)

echo.
echo ==========================================
echo 適用完了
echo ==========================================
echo.
echo セキュリティルールが正常に適用されました。
echo.
echo 次のステップ:
echo 1. %TARGET_PROJECT%\SECURITY_RULES.md を確認
echo 2. .security\security-patterns.json をカスタマイズ（必要に応じて）
echo 3. テストコミットで動作確認
echo.

pause
