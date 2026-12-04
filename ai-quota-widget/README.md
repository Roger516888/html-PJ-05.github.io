# 工作列 AI 額度小工具（AGY／Codex／Claude）

在 Windows 工作列「天氣」右邊，常駐顯示 **Google Antigravity（AGY）、OpenAI Codex、Claude Code** 的用量額度：5 小時視窗、7 天視窗的使用百分比與重置倒數。

不自己寫程式，採用審查過原始碼的開源（open source）工具 **[Claude Code Usage Monitor](https://github.com/CodeZeno/Claude-Code-Usage-Monitor)**。

---

## 一、為什麼選這套

2026-12-04 比較了 5 套開源工具，審查結果：

| 工具 | 三家都支援 | 可放在天氣右邊 | 授權 | 安裝 | 備註 |
| --- | --- | --- | --- | --- | --- |
| **CodeZeno／Claude Code Usage Monitor**（推薦） | ✅ | ✅ 可拖曳到工作列任何空白處 | MIT | winget 一行指令 | 有繁體中文介面、維護很勤（v2.27.0，2026-11-30）、宣告無遙測 |
| jakmot12／claude-limit-tray（備案） | ✅ | ❌ 固定在右下角系統匣旁 | MIT | 需裝 Python | 程式碼只有約 800 行，最容易自己看懂 |
| rozsazoltan／quota-usage-monitor | ✅ | ✅ | AGPL-3.0 | 可攜版 | 啟用太多項目時會太寬 |
| midev-id／AI-Usage-Monitor | ✅ | ✅ | MIT | repo 內直接放 exe | 較少更新（2026-09） |
| p-freitas／AI-Usage-Monitor | 只有 Claude、Codex 確定支援 | ✅ | GPL-3.0 | 安裝檔 | — |

**推薦工具的安全審查重點**（看過原始碼）：

- 憑證只送往各家官方網址：Claude → `api.anthropic.com`、Codex → `chatgpt.com`、AGY → `cloudcode-pa.googleapis.com`／`oauth2.googleapis.com`。
- 檢查更新只連 GitHub（`api.github.com`、`github.com` 的 Release 下載）。
- 沒有自己的伺服器、沒有分析或遙測程式碼，只讀取憑證、不會改寫各家的登入檔。

> ⚠️ 三家都**沒有官方公開的額度 API（應用程式介面）**，工具走的是各家 App 自己內部用的介面。各家改版時可能暫時讀不到，等工具更新即可。

---

## 二、先確認三家的登入狀態

小工具要讀取的登入資料：

| 服務 | 小工具讀取的位置 | 怎麼登入 |
| --- | --- | --- |
| Claude Code | `%USERPROFILE%\.claude\.credentials.json`（也支援 Claude 桌面版、WSL） | 終端機執行 `claude`，輸入 `/login`，用 **Pro／Max 訂閱帳號**登入 |
| Codex | `%USERPROFILE%\.codex\auth.json` | 終端機執行 `codex login`，選 **Sign in with ChatGPT（用 ChatGPT 帳號登入）** |
| Antigravity | Windows 認證管理員的 `gemini:antigravity` 項目 | 開啟 Antigravity，用 Google 帳號登入 |

不確定的話，執行本資料夾的檢查腳本（**唯讀**，只看檔案是否存在，不讀取憑證內容）：

1. 下載 [`check-logins.ps1`](check-logins.ps1)，放到任一資料夾。
2. 在該資料夾空白處按右鍵 →「在終端機中開啟」，執行：

```powershell
powershell -ExecutionPolicy Bypass -File .\check-logins.ps1
```

綠色 `[OK]` 代表可讀，黃色 `[缺少]` 會告訴您下一步怎麼做。

---

## 三、安裝與設定

### 1. 安裝

開啟 PowerShell，執行：

```powershell
winget install CodeZeno.ClaudeCodeUsageMonitor
```

不想用 winget：到 [GitHub Releases（版本發佈頁）](https://github.com/CodeZeno/Claude-Code-Usage-Monitor/releases) 下載 `claude-code-usage-monitor.exe`。若跳出 SmartScreen「Windows 已保護您的電腦」，確認發行來源是上述 GitHub 頁面後，按「其他資訊」→「仍要執行」。

### 2. 開啟設定面板

```powershell
claude-code-usage-monitor --dashboard
```

在設定面板：

- **語言（Language）**：改成繁體中文。
- **Providers（服務提供者）**：勾選 **Claude Code、Codex、Google Antigravity**，其他取消。
- **Usage direction（用量方向）**：預設顯示「已用多少」；想像電池一樣看「還剩多少」就改成 Remaining（剩餘）。
- **Refresh interval（更新間隔）**：維持預設即可，太頻繁可能被各家限流。
- **Startup（開機啟動）**：打開。

### 3. 放到天氣右邊

用滑鼠**拖曳小工具**到工作列左側、天氣圖示的右邊空白處放開即可，位置會被記住。

> 提示：天氣右邊的空間要夠放下小工具，三家都開時會比較寬。放不下時可在設定面板減少顯示項目，或先放到其他空白處。

---

## 四、疑難排解

| 狀況 | 處理 |
| --- | --- |
| 某一家顯示錯誤或空白 | 滑鼠移到系統匣圖示上看錯誤原因；登入過期就照「二」重新登入，再按重新整理 |
| Claude 只有桌面版、讀不到 | 安裝 Claude Code CLI 並 `/login` |
| Codex 沒數字 | 先用 Codex 跑過一次對話，再確認 `codex login` 用的是 ChatGPT 帳號（不是 API 金鑰） |
| AGY 讀不到 | 在 Antigravity 登出再登入；再跑一次 `check-logins.ps1` 確認 `gemini:antigravity` 存在 |
| 需要詳細記錄 | 執行 `claude-code-usage-monitor --diagnose`，記錄檔在 `%TEMP%\claude-code-usage-monitor.log`（分享前請先遮掉帳號資訊） |

設定檔位置：`%APPDATA%\ClaudeCodeUsageMonitor\settings.json`

## 五、移除

```powershell
winget uninstall CodeZeno.ClaudeCodeUsageMonitor
```

再刪除 `%APPDATA%\ClaudeCodeUsageMonitor` 資料夾即可。各家的登入資料不受影響。

---

## 備案：claude-limit-tray

若推薦工具不合用，可改用 [jakmot12/claude-limit-tray](https://github.com/jakmot12/claude-limit-tray)。它需要先安裝 Python 3.10+ 與 Git，三家各是一個小視窗，**固定排在右下角系統匣旁**，無法放到天氣右邊。安裝方式見該專案 README。
