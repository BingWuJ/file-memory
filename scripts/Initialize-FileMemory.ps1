[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectRoot,

  [Parameter(Mandatory = $true)]
  [string]$Task
)

$ErrorActionPreference = 'Stop'
$skillRoot = Split-Path -Parent $PSScriptRoot
$templatePath = Join-Path $skillRoot 'assets\工作进度.template.md'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Resolve-ProjectRoot {
  param([string]$Path)

  $resolved = [System.IO.Path]::GetFullPath($Path)
  if (-not (Test-Path -LiteralPath $resolved -PathType Container)) {
    throw "项目根目录不存在：$resolved"
  }
  return $resolved.TrimEnd('\')
}

$root = Resolve-ProjectRoot -Path $ProjectRoot
$docPath = Join-Path $root 'doc'
$notesPath = Join-Path $docPath 'notes'
$progressPath = Join-Path $docPath '工作进度.md'

New-Item -ItemType Directory -Path $notesPath -Force | Out-Null

$created = $false
if (-not (Test-Path -LiteralPath $progressPath -PathType Leaf)) {
  if (-not (Test-Path -LiteralPath $templatePath -PathType Leaf)) {
    throw "模板不存在：$templatePath"
  }

  $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
  $content = Get-Content -LiteralPath $templatePath -Raw
  $content = $content.Replace('{{TASK}}', $Task.Trim())
  $content = $content.Replace('{{TIMESTAMP}}', $timestamp)
  [System.IO.File]::WriteAllText($progressPath, $content.TrimEnd() + "`r`n", $utf8NoBom)
  $created = $true
}

[pscustomobject]@{
  ProjectRoot = $root
  ProgressPath = $progressPath
  NotesPath = $notesPath
  Created = $created
}
