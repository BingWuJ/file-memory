[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectRoot,

  [switch]$RequireComplete
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath($ProjectRoot).TrimEnd('\')
$progressPath = Join-Path $root 'doc\工作进度.md'
$notesPath = Join-Path $root 'doc\notes'
$issues = [System.Collections.Generic.List[string]]::new()

if (-not (Test-Path -LiteralPath $progressPath -PathType Leaf)) {
  $issues.Add("缺少工作进度文件：$progressPath")
} else {
  $content = Get-Content -LiteralPath $progressPath -Raw
  $requiredHeadings = @(
    '## 当前任务',
    '## 已完成',
    '## 验证结果',
    '## 关键决策',
    '## 待完成',
    '## Bug 与技术债',
    '## 更新日志'
  )

  foreach ($heading in $requiredHeadings) {
    if ($content -notmatch "(?m)^$([regex]::Escape($heading))\s*$") {
      $issues.Add("缺少章节：$heading")
    }
  }

  if ($content -notmatch '(?m)^-\s*最后更新：\s*\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\s*$') {
    $issues.Add('最后更新时间不是 yyyy-MM-dd HH:mm:ss 格式')
  }

  if ($RequireComplete -and $content -notmatch '(?m)^-\s*状态：\s*已完成\s*$') {
    $issues.Add('任务状态不是“已完成”')
  }
}

if (-not (Test-Path -LiteralPath $notesPath -PathType Container)) {
  $issues.Add("缺少笔记目录：$notesPath")
}

$result = [pscustomobject]@{
  Passed = ($issues.Count -eq 0)
  ProjectRoot = $root
  ProgressPath = $progressPath
  Issues = @($issues)
}

$result
if ($issues.Count -gt 0) {
  exit 1
}
exit 0
