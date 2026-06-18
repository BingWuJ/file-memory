[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectRoot,

  [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath($ProjectRoot).TrimEnd('\')
$progressPath = Join-Path $root 'doc\工作进度.md'
$notesPath = Join-Path $root 'doc\notes'

if (-not (Test-Path -LiteralPath $progressPath -PathType Leaf)) {
  $result = [pscustomobject]@{
    Exists = $false
    ProjectRoot = $root
    ProgressPath = $progressPath
    Task = $null
    Status = $null
    LastUpdated = $null
    NoteCount = 0
  }
} else {
  $content = Get-Content -LiteralPath $progressPath -Raw
  $task = if ($content -match '(?m)^-\s*任务：\s*(.+)$') { $Matches[1].Trim() } else { $null }
  $status = if ($content -match '(?m)^-\s*状态：\s*(.+)$') { $Matches[1].Trim() } else { $null }
  $lastUpdated = if ($content -match '(?m)^-\s*最后更新：\s*(.+)$') { $Matches[1].Trim() } else { $null }
  $noteCount = if (Test-Path -LiteralPath $notesPath -PathType Container) {
    @(Get-ChildItem -LiteralPath $notesPath -File -Filter '*.md').Count
  } else {
    0
  }

  $result = [pscustomobject]@{
    Exists = $true
    ProjectRoot = $root
    ProgressPath = $progressPath
    Task = $task
    Status = $status
    LastUpdated = $lastUpdated
    NoteCount = $noteCount
  }
}

if ($AsJson) {
  $result | ConvertTo-Json -Depth 3
} else {
  $result
}
