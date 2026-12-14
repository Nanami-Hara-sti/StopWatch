param(
    # ビルド済み exe (WSL 上の dist など、ネットワークパスでも可)
    [string]$SourcePath = "\\wsl.localhost\Ubuntu-20.04\home\na-hara\TIMER\dist\StopWatch.exe",
    # exe を配置するローカルフォルダ (UNC パスだとセキュリティ警告が出るためローカルに置く)
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "StopWatch"),
    [string]$ShortcutName = "StopWatch.lnk"
)

if (-not (Test-Path $SourcePath)) {
    Write-Error "exe が見つかりません: $SourcePath"
    exit 1
}

# 1) ローカルドライブへコピー (\\wsl.localhost\... はネットワークゾーン扱いで警告の原因になる)
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$localExe = Join-Path $InstallDir (Split-Path $SourcePath -Leaf)
Copy-Item -Path $SourcePath -Destination $localExe -Force

# 2) Mark of the Web (ダウンロード/ネットワーク由来のブロック属性) を解除
Unblock-File -Path $localExe

# 3) スタートアップにローカル exe へのショートカットを作成
$startup = [Environment]::GetFolderPath('Startup')
$w = New-Object -ComObject WScript.Shell
$sc = $w.CreateShortcut((Join-Path $startup $ShortcutName))
$sc.TargetPath = $localExe
$sc.WorkingDirectory = $InstallDir
$sc.Save()

Write-Host "Installed exe : $localExe"
Write-Host "Shortcut      : $(Join-Path $startup $ShortcutName)"
