# 建立 Claude 專用資料夾(元智 / 公司 / 開發),並把 AOI 監測系統複製到「公司\監測」底下。
# 只會新增與複製,不會刪除或移動任何原本的檔案。資料夾不在 OneDrive 裡,畢業後不受影響。
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:USERPROFILE 'Claude'
foreach ($d in @('元智', '公司', '開發')) {
    New-Item -ItemType Directory -Force -Path (Join-Path $root $d) | Out-Null
}

$src = Split-Path -Parent $PSScriptRoot
$dst = Join-Path $root '公司\監測\AOI監測系統'
New-Item -ItemType Directory -Force -Path $dst | Out-Null
robocopy $src $dst /E /XD .git __pycache__ /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "複製失敗(robocopy 代碼 $LASTEXITCODE)" }

# 桌面捷徑:以後雙擊「AOI 監測系統」就能啟動
$desk = [Environment]::GetFolderPath('Desktop')
$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut((Join-Path $desk 'AOI 監測系統.lnk'))
$lnk.TargetPath = Join-Path $dst 'start_windows.bat'
$lnk.WorkingDirectory = $dst
$lnk.Save()

# 桌面放三個資料夾捷徑(本體在 C:\Users\<使用者>\Claude,不在 OneDrive)
# 名稱加上 (Claude),避免跟桌面上原本的同名資料夾搞混
$shell = New-Object -ComObject Shell.Application
foreach ($d in @('元智', '公司', '開發')) {
    $target = Join-Path $root $d
    $s = $ws.CreateShortcut((Join-Path $desk "$d (Claude).lnk"))
    $s.TargetPath = $target
    $s.Save()
    try { $shell.Namespace($target).Self.InvokeVerb('pintohome') } catch { }   # 釘選到檔案總管「常用」
}

$readme = @"
Claude 專用資料夾
==================
元智  : 學校相關
公司  : 公司相關(AOI 監測系統在 公司\監測\AOI監測系統)
開發  : 開發中的 App / 程式

這個資料夾不在 OneDrive 裡,畢業後學校帳號停用也不受影響。
請定期把「公司」資料夾備份到公司的電腦或隨身碟。

Claude 桌面版 → 設定 → Claude Code → Remote Control:
把這三個資料夾加入清單,取代舊的 OneDrive 資料夾。
"@
Set-Content -Encoding UTF8 -Path (Join-Path $root '說明.txt') -Value $readme

Write-Host ''
Write-Host '完成!' -ForegroundColor Green
Write-Host "Claude 資料夾:$root"
Write-Host "AOI 監測系統:$dst"
Write-Host '桌面已建立捷徑:AOI 監測系統、元智 (Claude)、公司 (Claude)、開發 (Claude)。'
Start-Process explorer.exe $root
