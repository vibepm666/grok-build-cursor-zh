# Grok Build 汉化启动器：校验环境 -> 注入或更新汉化 -> 可选启动 Grok Build。
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$env:PYTHONIOENCODING = 'utf-8'
$env:PYTHONUTF8 = '1'
$env:PYTHONUNBUFFERED = '1'
try { $Host.UI.RawUI.WindowTitle = 'Grok Build 汉化启动器 - VibePM' } catch {}

$C = @{
  reset  = "$([char]27)[0m"
  dim    = "$([char]27)[90m"
  cyan   = "$([char]27)[96m"
  green  = "$([char]27)[32m"
  yellow = "$([char]27)[33m"
  red    = "$([char]27)[31m"
  bold   = "$([char]27)[1m"
}
$BoxInner = 50

function Get-DisplayWidth([string]$Text) {
  $width = 0
  foreach ($ch in $Text.ToCharArray()) {
    if ([int]$ch -gt 255) { $width += 2 } else { $width += 1 }
  }
  return $width
}

function Write-BoxBar {
  Write-Host ("  $($C.cyan)+" + ('-' * ($BoxInner + 2)) + "+$($C.reset)")
}

function Write-BoxRow([string]$Plain, [string]$Colored) {
  $pad = $BoxInner - (Get-DisplayWidth $Plain)
  if ($pad -lt 0) { $pad = 0 }
  Write-Host ("  $($C.cyan)|$($C.reset)  ${Colored}" + (' ' * $pad) + "$($C.cyan)|$($C.reset)")
}

function Write-Header([string]$Title, [string]$Subtitle) {
  $esc = [char]27
  $linkUrl = 'https://www.vibepm.net'
  $linkOpen = "$esc]8;;$linkUrl$esc\"
  $linkClose = "$esc]8;;$esc\"
  Write-Host ''
  Write-BoxBar
  Write-BoxRow $Title "$($C.bold)$Title$($C.reset)"
  Write-BoxRow $Subtitle "$($C.dim)$Subtitle$($C.reset)"
  Write-BoxBar
  Write-BoxRow '本工具由 www.VibePM.net 发布' "本工具由 ${linkOpen}www.VibePM.net${linkClose} 发布"
  Write-BoxBar
  Write-Host ''
}

function Write-Tag([string]$Tag, [string]$Text, [string]$Color = 'cyan') {
  $code = $C[$Color]
  if (-not $code) { $code = $C.reset }
  Write-Host "  $code[$Tag]$($C.reset) $Text"
}

function Write-Plain([string]$Text) {
  Write-Host "  $Text"
}

function Read-Confirm([string]$Prompt) {
  Write-Host "  $Prompt" -NoNewline
  try { $answer = Read-Host } catch { return $false }
  if ($null -eq $answer) { return $false }
  $t = $answer.Trim().ToUpperInvariant()
  return ($t -eq 'Y' -or $t -eq 'YES' -or $t -eq '是')
}

function Wait-Exit([int]$Code) {
  Write-Host ''
  Write-Host "  $($C.dim)按任意键退出...$($C.reset)"
  try {
    if (-not [Console]::IsInputRedirected) { [void][Console]::ReadKey($true) }
  } catch {}
  exit $Code
}

function Find-Python {
  $cmd = Get-Command -Name 'python' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $cmd) { return @{ Ok = $false; Reason = 'missing'; Path = '' } }
  $path = $cmd.Source
  if ($path -match 'Microsoft\\WindowsApps') { return @{ Ok = $false; Reason = 'store'; Path = $path } }
  $global:LASTEXITCODE = 0
  try { $null = & $path --version 2>$null } catch { return @{ Ok = $false; Reason = 'broken'; Path = $path } }
  if ($LASTEXITCODE -ne 0) { return @{ Ok = $false; Reason = 'broken'; Path = $path } }
  return @{ Ok = $true; Reason = ''; Path = $path }
}

function Show-PythonTip {
  Write-Host ''
  Write-Tag '原因' '系统可能只有 Microsoft Store 的应用执行别名，执行 python 时会打开商店或无输出。' 'yellow'
  Write-Tag '排查' '在命令行窗口运行：where python' 'cyan'
  Write-Plain '       若路径包含 Microsoft\WindowsApps，表示尚未安装真正的 Python。'
  Write-Tag '安装' '任选其一：' 'cyan'
  Write-Plain '       1. 官网 https://www.python.org/downloads/ （安装时勾选「Add python.exe to PATH」）'
  Write-Plain '       2. 命令行执行：winget install Python.Python.3.12'
  Write-Tag '可选' '设置 → 应用 → 高级应用设置 → 应用执行别名，关闭 python.exe / python3.exe 商店快捷方式。' 'cyan'
  Write-Tag '验证' '安装后重新打开终端，运行 python --version 应显示 Python 3.x。' 'cyan'
}

function Test-PythonReady([string]$ActionName) {
  $py = Find-Python
  if ($py.Ok) { return $py.Path }
  switch ($py.Reason) {
    'missing' { Write-Tag '错误' "未找到 python 命令，${ActionName}需要 Python 3 环境。" 'red' }
    'store'   {
      Write-Tag '错误' "检测到 Windows Store 的 Python 占位程序，无法运行${ActionName}。" 'red'
      Write-Tag '路径' $py.Path 'cyan'
    }
    default   { Write-Tag '错误' 'python 命令无法正常运行，请安装真正的 Python 3。' 'red' }
  }
  Show-PythonTip
  return $null
}

function Invoke-Tool([string]$PythonPath, [string]$ScriptPath, [string[]]$ExtraArgs = @()) {
  $global:LASTEXITCODE = 0
  try {
    & $PythonPath -u $ScriptPath @ExtraArgs | Out-Host
    return $LASTEXITCODE
  } catch {
    Write-Tag '错误' "无法运行汉化脚本：$($_.Exception.Message)" 'red'
    return 1
  }
}

function ConvertTo-CleanDirInput([string]$Text) {
  if ($null -eq $Text) { return '' }
  $s = $Text.Trim()
  if (-not $s) { return '' }
  if ($s -match '^"([^"]+)"') { $s = $Matches[1] }
  elseif ($s -match "^'([^']+)'") { $s = $Matches[1] }
  else { $s = $s.Trim('"', "'").Trim() }
  $s = [Environment]::ExpandEnvironmentVariables($s.Trim())
  return $s.Trim('"', "'").Trim()
}

function Resolve-CursorInstallDir([string]$Text) {
  $raw = ConvertTo-CleanDirInput $Text
  if (-not $raw) { return @{ Ok = $false; Path = ''; Reason = 'empty' } }
  if (-not (Test-Path -LiteralPath $raw)) { return @{ Ok = $false; Path = $raw; Reason = 'missing' } }
  try {
    $item = Get-Item -LiteralPath $raw -Force
    $dir = if ($item.PSIsContainer) { $item.FullName } else { $item.Directory.FullName }
  } catch {
    return @{ Ok = $false; Path = $raw; Reason = 'invalid' }
  }
  for ($i = 0; $i -lt 8; $i++) {
    $exe = Join-Path $dir 'Cursor.exe'
    $workbench = Join-Path $dir 'resources\app\out\vs\code\electron-sandbox\workbench\workbench.html'
    if ((Test-Path -LiteralPath $exe -PathType Leaf) -and (Test-Path -LiteralPath $workbench -PathType Leaf)) {
      $full = [IO.Path]::GetFullPath($dir)
      if ($full.Length -gt 3) { $full = $full.TrimEnd('\') }
      return @{ Ok = $true; Path = $full; Reason = '' }
    }
    $parent = Split-Path -Parent $dir
    if (-not $parent -or $parent -eq $dir) { break }
    $dir = $parent
  }
  return @{ Ok = $false; Path = $raw; Reason = 'notcursor' }
}

function Read-CursorInstallDir([string]$ReasonText) {
  Write-Host ''
  Write-Tag '提示' $ReasonText 'yellow'
  Write-Tag '输入' '可直接把 Grok Build 安装文件夹拖入本窗口，或粘贴目录路径后按回车。' 'cyan'
  Write-Plain '       例如：C:\Users\用户名\AppData\Local\Programs\Cursor'
  Write-Host ''
  while ($true) {
    Write-Host "  $($C.bold)请输入或拖入 Grok Build 安装目录（直接回车退出）：$($C.reset)" -NoNewline
    $answer = $null
    try { $answer = Read-Host } catch { return $null }
    if ($null -eq $answer) { return $null }
    if ($answer.Trim() -eq '') { return $null }
    $r = Resolve-CursorInstallDir $answer
    if ($r.Ok) {
      Write-Host ''
      Write-Tag '目录' "已选择安装目录：$($r.Path)" 'green'
      return $r.Path
    }
    Write-Host ''
    if ($r.Reason -eq 'missing') {
      Write-Tag '重试' "路径不存在：$($r.Path)" 'red'
    } else {
      Write-Tag '重试' '不是有效的 Grok Build 安装目录（需包含 Cursor.exe 及 resources\app 下的 workbench.html）。' 'red'
    }
    Write-Plain '       请重新拖入或输入目录，直接回车退出。'
    Write-Host ''
  }
}

try {
  $scriptDir = $PSScriptRoot
  if (-not $scriptDir) { $scriptDir = (Get-Location).Path }
  $projectDir = Split-Path -Parent $scriptDir
  $toolDir = Join-Path $projectDir 'core'
  if (-not (Test-Path -LiteralPath $toolDir -PathType Container)) {
    Write-Tag '错误' "未找到工具目录：$toolDir（请保持 core、scripts 与启动脚本在同一项目目录）" 'red'
    Wait-Exit 1
  }
  Set-Location -LiteralPath $toolDir
  $hanhuaScript = Join-Path $toolDir 'Cursor_Localization_Tool.py'
  $markerNew = 'CURSOR_LOCALIZATION_INJECTION'
  $markerOld = 'CURSOR_HANHUA_INJECTION'

  Write-Header 'Grok Build 汉化启动器' '自动注入或更新汉化脚本，可选启动 Grok Build'

  # 定位 Grok Build 安装目录：拖入参数优先，其次环境变量与常见安装路径；均未命中时支持手动输入或拖入目录
  $installDir = $null
  $argText = ''
  $argFile = Join-Path $env:TEMP 'cursor_zh_install_arg.txt'
  if (Test-Path -LiteralPath $argFile -PathType Leaf) {
    try {
      $argBytes = [IO.File]::ReadAllBytes($argFile)
      $argText = [Text.Encoding]::UTF8.GetString($argBytes)
      if (-not (Test-Path -LiteralPath (ConvertTo-CleanDirInput $argText))) { $argText = [Text.Encoding]::Default.GetString($argBytes) }
    } catch {}
    try { Remove-Item -LiteralPath $argFile -Force -ErrorAction SilentlyContinue } catch {}
  } elseif ($env:CURSOR_ZH_INSTALL_ARG) {
    $argText = $env:CURSOR_ZH_INSTALL_ARG
  }
  if ($argText) {
    $argDir = Resolve-CursorInstallDir $argText
    if ($argDir.Ok) { $installDir = $argDir.Path }
    else { Write-Tag '警告' "传入的目录不是有效的 Grok Build 安装目录：$argText" 'yellow' }
  }
  if (-not $installDir) {
    foreach ($envDir in @($env:CURSOR_INSTALL_DIR, $env:CURSOR_ROOT)) {
      if ($envDir -and (Test-Path -LiteralPath (Join-Path $envDir 'Cursor.exe') -PathType Leaf)) { $installDir = $envDir; break }
    }
  }
  if (-not $installDir) {
    $candidates = @()
    if ($env:LOCALAPPDATA) { $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\Cursor') }
    if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'Cursor') }
    $pfx86 = ${env:ProgramFiles(x86)}
    if ($pfx86) { $candidates += (Join-Path $pfx86 'Cursor') }
    foreach ($dir in $candidates) {
      if ((Test-Path -LiteralPath (Join-Path $dir 'Cursor.exe') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $dir 'resources\app') -PathType Container)) { $installDir = $dir; break }
    }
  }
  if (-not $installDir) {
    $installDir = Read-CursorInstallDir '未找到 Grok Build 安装目录。'
    if (-not $installDir) {
      Write-Host ''
      Write-Tag '取消' '未选择安装目录，已退出，未做任何更改。' 'yellow'
      Wait-Exit 1
    }
  }
  $installDir = [IO.Path]::GetFullPath($installDir)
  $env:CURSOR_INSTALL_DIR = $installDir

  $cursorExe = Join-Path $installDir 'Cursor.exe'
  $workbench = Join-Path $installDir 'resources\app\out\vs\code\electron-sandbox\workbench\workbench.html'

  if (-not (Test-Path -LiteralPath $hanhuaScript -PathType Leaf)) {
    Write-Tag '错误' "未找到汉化脚本：$hanhuaScript" 'red'
    Wait-Exit 1
  }
  if (-not (Test-Path -LiteralPath $cursorExe -PathType Leaf)) {
    Write-Tag '错误' "未找到 Cursor.exe：$cursorExe" 'red'
    Wait-Exit 1
  }
  if (-not (Test-Path -LiteralPath $workbench -PathType Leaf)) {
    Write-Tag '错误' "未找到工作台文件 workbench.html：$workbench" 'red'
    Write-Tag '提示' '请确认所选目录为完整的 Grok Build 安装目录。' 'yellow'
    Wait-Exit 1
  }

  $userDir = Join-Path $env:APPDATA 'Cursor'
  if ($env:CURSOR_USER_DATA_DIR) { $userDir = $env:CURSOR_USER_DATA_DIR }
  $userDir = [IO.Path]::GetFullPath($userDir)

  $pythonPath = Test-PythonReady '汉化脚本'
  if (-not $pythonPath) { Wait-Exit 1 }

  Write-Tag '信息' "安装目录：$installDir" 'cyan'
  Write-Tag '信息' "用户数据：$userDir" 'cyan'
  Write-Tag '信息' "工作台文件：$workbench" 'cyan'
  Write-Host ''
  Write-Tag '说明' '即将安装官方简体中文语言包、注入或更新汉化脚本并修改工作台文件。' 'cyan'
  Write-Plain '       完成后可选择是否自动启动 Grok Build。'
  Write-Host ''
  if (-not (Read-Confirm '确认继续？输入 Y 后回车确认，直接回车取消：')) {
    Write-Host ''
    Write-Tag '取消' '已取消操作，未做任何更改。' 'yellow'
    Wait-Exit 0
  }
  Write-Host ''

  $htmlText = ''
  try { $htmlText = [IO.File]::ReadAllText($workbench, [Text.Encoding]::UTF8) } catch {}
  $injected = ($htmlText.Contains($markerNew) -or $htmlText.Contains($markerOld))

  if ($injected) {
    Write-Tag '检查' '已注入，正在更新汉化脚本...' 'cyan'
    $code = Invoke-Tool $pythonPath $hanhuaScript
    Write-Host ''
    if ($code -eq 0) { Write-Tag '完成' '汉化脚本已更新' 'green' }
    else { Write-Tag '警告' '更新过程有报错，请查看上方输出' 'yellow' }
  } else {
    Write-Tag '检查' '未注入，正在执行汉化...' 'cyan'
    $code = Invoke-Tool $pythonPath $hanhuaScript
    Write-Host ''
    if ($code -eq 0) { Write-Tag '完成' '汉化已完成' 'green' }
    else { Write-Tag '警告' '汉化过程有报错，请查看上方输出' 'yellow' }
  }

  Write-Host ''
  if (Read-Confirm '是否自动启动 Grok Build？输入 Y 后回车启动，直接回车跳过：') {
    Write-Host ''
    Write-Tag '启动' '正在启动 Grok Build...' 'cyan'
    try {
      Start-Process -FilePath $cursorExe -ArgumentList ('--user-data-dir="' + $userDir + '"')
      Write-Tag '完成' 'Grok Build 已启动' 'green'
    } catch {
      Write-Tag '错误' "启动 Grok Build 失败：$($_.Exception.Message)" 'red'
      Wait-Exit 1
    }
    Wait-Exit 0
  } else {
    Write-Host ''
    Write-Tag '跳过' '汉化已完成，未启动 Grok Build。' 'dim'
    Wait-Exit 0
  }
} catch {
  Write-Host ''
  Write-Tag '错误' "脚本运行异常：$($_.Exception.Message)" 'red'
  Wait-Exit 1
}