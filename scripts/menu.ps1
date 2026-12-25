# Grok Build 深度汉化工具启动菜单（Windows）
# Grok Build 深度汉化工具启动菜单：输入数字选择 scripts 目录中的对应脚本。
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try { $Host.UI.RawUI.WindowTitle = 'Grok Build 汉化工具 - VibePM' } catch {}

$C = @{
  reset  = "$([char]27)[0m"
  dim    = "$([char]27)[90m"
  cyan   = "$([char]27)[96m"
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

$RootDir = Split-Path -Parent $PSScriptRoot
$ScriptsDir = $PSScriptRoot
Set-Location -LiteralPath $RootDir

$Entries = @(
  [pscustomobject]@{ Name = '启动汉化'; Desc = '注入并更新汉化脚本，可选启动 Grok Build'; File = 'localize-win.ps1' },
  [pscustomobject]@{ Name = '取消汉化'; Desc = '恢复工作台文件为原始英文状态'; File = 'restore-win.ps1' },
  [pscustomobject]@{ Name = '修复校验'; Desc = '修复 product.json 校验，解决「安装已损坏」提示'; File = 'repair-win.ps1' }
)

function Get-AvailableEntries {
  $list = @()
  foreach ($e in $Entries) {
    $path = Join-Path $ScriptsDir $e.File
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $list += [pscustomobject]@{ Name = $e.Name; Desc = $e.Desc; Entry = $path }
    }
  }
  return $list
}

function Show-Menu($list) {
  try { Clear-Host } catch {}
  $esc = [char]27
  $linkUrl = 'https://www.vibepm.net'
  $linkOpen = "$esc]8;;$linkUrl$esc\"
  $linkClose = "$esc]8;;$esc\"
  Write-Host ''
  Write-BoxBar
  Write-BoxRow 'Grok Build 汉化工具' "$($C.bold)Grok Build 汉化工具$($C.reset)"
  Write-BoxRow '深度汉化 · 启动菜单' "$($C.dim)深度汉化 · 启动菜单$($C.reset)"
  Write-BoxBar
  Write-BoxRow '请选择要执行的操作' "$($C.yellow)请选择要执行的操作$($C.reset)"
  Write-BoxBar
  Write-BoxRow '本工具由 www.VibePM.net 发布' "本工具由 ${linkOpen}www.VibePM.net${linkClose} 发布"
  Write-BoxBar
  Write-Host ''
  Write-Host "  $($C.cyan)请选择要执行的操作：$($C.reset)"
  if ($list.Count -eq 0) {
    Write-Host "  $($C.yellow)未找到可用脚本（请检查 scripts 目录中的 .ps1 文件）。$($C.reset)"
  } else {
    for ($i = 0; $i -lt $list.Count; $i++) {
      $item = $list[$i]
      Write-Host ("  [{0}] {1}  $($C.dim)-$($C.reset)  {2}" -f ($i + 1), $item.Name, $item.Desc)
    }
  }
  Write-Host '  [Q] 退出'
  Write-Host ''
}

function Invoke-EntryScript([string]$EntryPath) {
  # 直接以 PowerShell 子进程执行脚本，不再经过 cmd 批处理，避免 Ctrl+C 弹出 Terminate batch job 提示。
  try { Remove-Item -LiteralPath (Join-Path $env:TEMP 'cursor_zh_install_arg.txt') -Force -ErrorAction SilentlyContinue } catch {}
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $EntryPath
}

while ($true) {
  $list = @(Get-AvailableEntries)
  Show-Menu $list
  $count = $list.Count
  $numbers = if ($count -gt 0) { (@(1..$count) -join ' / ') + ' / Q' } else { 'Q' }
  while ($true) {
    Write-Host "  请输入 ${numbers}: " -NoNewline
    try {
      $choice = Read-Host
    } catch {
      exit 0
    }
    if ($null -eq $choice) { exit 0 }
    $upper = $choice.Trim().ToUpperInvariant()
    if ($upper -eq 'Q') {
      Write-Host ''
      Write-Host "  $($C.dim)已退出。$($C.reset)"
      Write-Host ''
      exit 0
    }
    if ($upper -match '^[0-9]+$') {
      $index = [int]$upper
      if ($index -ge 1 -and $index -le $count) {
        $selected = $list[$index - 1]
        try {
          Invoke-EntryScript $selected.Entry
        } catch {
          Write-Host "  $($C.red)x 启动失败：$($_.Exception.Message)$($C.reset)"
          Write-Host ''
          Start-Sleep -Milliseconds 1200
        }
        try { $Host.UI.RawUI.WindowTitle = 'Grok Build 汉化工具 - VibePM' } catch {}
        break
      }
    }
    Write-Host "  $($C.yellow)请输入 $numbers。$($C.reset)"
  }
}