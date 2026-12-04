<#
  AI 額度小工具：登入狀態檢查（唯讀）
  -----------------------------------
  只檢查「檔案／認證項目／程式是否存在」，
  不讀取、不顯示、不上傳任何憑證內容，也不修改任何設定。

  用法（在 PowerShell 執行）：
    powershell -ExecutionPolicy Bypass -File .\check-logins.ps1
#>

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# 只呼叫 CredRead 確認認證項目存在，拿到後立刻釋放，不讀取內容
Add-Type -Namespace AiQuota -Name Cred -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("advapi32.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode, SetLastError = true)]
public static extern bool CredReadW(string target, int type, int flags, out System.IntPtr credential);
[System.Runtime.InteropServices.DllImport("advapi32.dll")]
public static extern void CredFree(System.IntPtr buffer);
public static bool Exists(string target) {
    System.IntPtr p;
    if (!CredReadW(target, 1, 0, out p)) { return false; }
    CredFree(p);
    return true;
}
'@

function Show-Result([string]$name, [bool]$ok, [string]$okText, [string]$fixText) {
    if ($ok) {
        Write-Host ("[OK]   {0}：{1}" -f $name, $okText) -ForegroundColor Green
    } else {
        Write-Host ("[缺少] {0}：{1}" -f $name, $fixText) -ForegroundColor Yellow
    }
}

$home_ = $env:USERPROFILE
Write-Host ""
Write-Host "=== AI 額度小工具：登入狀態檢查（唯讀）===" -ForegroundColor Cyan
Write-Host ""

# ---------- Claude Code ----------
$claudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $home_ ".claude" }
$claudeCred = Test-Path (Join-Path $claudeDir ".credentials.json")
$claudeDesktop = Test-Path (Join-Path $env:APPDATA "Claude")
$claudeCli = [bool](Get-Command claude -ErrorAction SilentlyContinue)
Show-Result "Claude Code" ($claudeCred -or $claudeDesktop) `
    ($(if ($claudeCred) { "找到 Claude Code CLI 登入資料" } else { "找到 Claude 桌面版資料（若小工具讀不到，請改用 CLI 登入）" })) `
    ($(if ($claudeCli) { "已安裝 claude 但沒登入：執行 claude，輸入 /login 用 Pro/Max 帳號登入" } else { "沒找到 Claude Code：先安裝 Claude Code，再執行 claude 並 /login" }))

# ---------- Codex ----------
$codexDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $home_ ".codex" }
$codexAuth = Test-Path (Join-Path $codexDir "auth.json")
$codexCli = [bool](Get-Command codex -ErrorAction SilentlyContinue)
Show-Result "Codex" $codexAuth "找到 Codex 登入資料" `
    ($(if ($codexCli) { "已安裝 codex 但沒登入：執行 codex login，選 Sign in with ChatGPT" } else { "沒找到 Codex CLI：先安裝 Codex CLI，再執行 codex login" }))

# ---------- Antigravity (AGY) ----------
$agyCred = [AiQuota.Cred]::Exists("gemini:antigravity")
$agyPaths = @(
    (Join-Path $env:LOCALAPPDATA "Programs\Antigravity"),
    (Join-Path $env:LOCALAPPDATA "Programs\Antigravity IDE"),
    (Join-Path $home_ ".gemini\bin")
)
if ($env:ProgramFiles) { $agyPaths += (Join-Path $env:ProgramFiles "Antigravity") }
$agyInstalled = [bool]($agyPaths | Where-Object { Test-Path $_ } | Select-Object -First 1)
Show-Result "Antigravity" $agyCred "Windows 認證管理員裡有 Antigravity 登入項目" `
    ($(if ($agyInstalled) { "已安裝但認證管理員沒有登入項目：開啟 Antigravity 重新登入 Google 帳號（必要時登出再登入）" } else { "沒找到 Antigravity：先安裝並登入 Google 帳號" }))

# ---------- 額度小工具本身 ----------
Write-Host ""
$monitor = [bool](Get-Command claude-code-usage-monitor -ErrorAction SilentlyContinue)
Show-Result "額度小工具" $monitor "已安裝 Claude Code Usage Monitor" `
    "尚未安裝：執行 winget install CodeZeno.ClaudeCodeUsageMonitor"

Write-Host ""
Write-Host "說明：本腳本只檢查是否存在，沒有讀取或傳送任何憑證內容。" -ForegroundColor DarkGray
Write-Host ""
