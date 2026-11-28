<#
.SYNOPSIS
    Install/update the mission-loop coding loop globally from its GitHub source.
.DESCRIPTION
    Clones bloomstick/opencode-mission-loop (or pulls if present), then copies
    commands/*.md -> global commands, agents/*.md -> global agents,
    skills/* -> global skills, plus standing-orders.md -> global config
    (first install only, never overwrites). Re-run to update. No symlinks,
    no plugins, no background state. Restart OpenCode after install/update.
.PARAMETER RepoUrl
    Source repo URL. Default: https://github.com/bloomstick/opencode-mission-loop.git
.PARAMETER SourceDir
    Local git clone path. Default: ~/.config/opencode/mission-loop
.EXAMPLE
    .\Install-MissionLoop.ps1
    .\Install-MissionLoop.ps1 -RepoUrl https://github.com/bloomstick/opencode-mission-loop.git
#>
param(
  [string]$RepoUrl = "https://github.com/bloomstick/opencode-mission-loop.git",
  [string]$SourceDir = (Join-Path $env:USERPROFILE ".config/opencode/mission-loop")
)
$ErrorActionPreference = "Stop"

$CmdDir = (Join-Path $env:USERPROFILE ".config/opencode/commands")
$AgentDir = (Join-Path $env:USERPROFILE ".config/opencode/agents")
$SkillDir = (Join-Path $env:USERPROFILE ".config/opencode/skills")

if (-not (Test-Path $SourceDir -PathType Container)) {
  Write-Output ("CLONE: {0} -> {1}" -f $RepoUrl, $SourceDir)
  & git clone $RepoUrl $SourceDir
  if ($LASTEXITCODE -ne 0) { throw "git clone failed" }
} else {
  Write-Output ("PULL: {0}" -f $SourceDir)
  & git -C $SourceDir pull --ff-only
  if ($LASTEXITCODE -ne 0) { throw "git pull failed (resolve in $SourceDir, then re-run)" }
}

foreach ($D in @($CmdDir, $AgentDir, $SkillDir)) {
  New-Item -ItemType Directory -Force $D | Out-Null
}

# Remove pre-rename copies so only /mission remains (never ship both loops).
Remove-Item (Join-Path $CmdDir "goal.md") -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $CmdDir "goal-custom.md") -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $AgentDir "goal-orch.md") -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $AgentDir "goal-worker.md") -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $SkillDir "goal-loop") -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item (Join-Path $SourceDir "commands/*.md") $CmdDir -Force
Copy-Item (Join-Path $SourceDir "agents/*.md") $AgentDir -Force
foreach ($S in (Get-ChildItem (Join-Path $SourceDir "skills") -Directory)) {
  $Dst = (Join-Path $SkillDir $S.Name)
  New-Item -ItemType Directory -Force $Dst | Out-Null
  Copy-Item (Join-Path $S.FullName "*") $Dst -Recurse -Force
}

$OrdersSrc = (Join-Path $SourceDir "standing-orders.md")
$OrdersDst = (Join-Path $env:USERPROFILE ".config/opencode/standing-orders.md")
if (Test-Path $OrdersSrc -PathType Leaf) {
  if (-not (Test-Path $OrdersDst -PathType Leaf)) {
    Copy-Item $OrdersSrc $OrdersDst
    Write-Output ("ORDERS: installed template -> {0}" -f $OrdersDst)
  } else {
    Write-Output ("ORDERS: kept existing user copy at {0}" -f $OrdersDst)
  }
}

Write-Output "DONE: mission-loop installed globally. Restart OpenCode, then run /mission <task>."
