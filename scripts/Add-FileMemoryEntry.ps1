[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectRoot,

  [Parameter(Mandatory = $true)]
  [ValidateSet('步骤', '验证', 'Bug', '技术债', '决策', '待办', '阻塞', '恢复')]
  [string]$Type,

  [Parameter(Mandatory = $true)]
  [string]$Message
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$root = [System.IO.Path]::GetFullPath($ProjectRoot).TrimEnd('\')
$progressPath = Join-Path $root 'doc\工作进度.md'

if (-not (Test-Path -LiteralPath $root -PathType Container)) {
  throw "项目根目录不存在：$root"
}
if (-not (Test-Path -LiteralPath $progressPath -PathType Leaf)) {
  throw "工作进度文件不存在：$progressPath"
}

$content = Get-Content -LiteralPath $progressPath -Raw
$timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
$entry = "- $timestamp [$Type] $($Message.Trim())"

if ($content -notmatch '(?m)^## 更新日志\s*$') {
  $content = $content.TrimEnd() + "`r`n`r`n## 更新日志`r`n"
}

$content = $content.TrimEnd() + "`r`n`r`n$entry`r`n"
[System.IO.File]::WriteAllText($progressPath, $content, $utf8NoBom)

[pscustomobject]@{
  ProgressPath = $progressPath
  Timestamp = $timestamp
  Type = $Type
}
